<?php

namespace App\Services;

use App\Models\JadwalKhusus;
use App\Models\JadwalReguler;
use App\Models\Ruangan;
use Carbon\Carbon;
use Carbon\CarbonInterface;

class KetersediaanRuanganService
{
    /**
     * Dua rentang waktu [aMulai..aSelesai) dan [bMulai..bSelesai) bertabrakan
     * jika dan hanya jika aMulai < bSelesai DAN aSelesai > bMulai.
     * Jadwal yang selesai tepat saat jadwal lain mulai TIDAK bertabrakan.
     */
    public function isOverlapping(
        string $aMulai,
        string $aSelesai,
        string $bMulai,
        string $bSelesai
    ): bool {
        $aStart = $this->toMinutes($aMulai);
        $aEnd = $this->toMinutes($aSelesai);
        $bStart = $this->toMinutes($bMulai);
        $bEnd = $this->toMinutes($bSelesai);

        return $aStart < $bEnd && $aEnd > $bStart;
    }

    /**
     * Menghitung jadwal efektif di sebuah ruangan pada tanggal tertentu
     * dengan menggabungkan jadwal reguler aktif dan jadwal khusus (pembatalan, perubahan, pengganti).
     *
     * @return array<int, array<string, mixed>>
     */
    public function effectiveSchedulesForRoom(
        int $ruanganId,
        string|CarbonInterface $tanggal,
        ?int $ignoreJadwalKhususId = null,
        ?int $ignoreJadwalRegulerId = null
    ): array {
        $date = $tanggal instanceof CarbonInterface
            ? Carbon::instance($tanggal)->startOfDay()
            : Carbon::parse($tanggal)->startOfDay();
        $dateStr = $date->toDateString();
        $isoDay = $date->dayOfWeekIso; // 1 = Senin .. 7 = Minggu

        $specialQuery = JadwalKhusus::with(['mataKuliah', 'jadwalReguler'])
            ->whereDate('tanggal', $dateStr);

        if ($ignoreJadwalKhususId !== null) {
            $specialQuery->where('id', '!=', $ignoreJadwalKhususId);
        }

        $specials = $specialQuery->get();

        // ID jadwal reguler yang dibatalkan atau diubah pada tanggal ini
        $overriddenRegularIds = $specials
            ->whereIn('jenis', ['pembatalan', 'perubahan'])
            ->pluck('jadwal_reguler_id')
            ->filter()
            ->map(fn ($id) => (int) $id)
            ->values()
            ->all();

        if ($ignoreJadwalRegulerId !== null) {
            $overriddenRegularIds[] = $ignoreJadwalRegulerId;
        }

        $regularQuery = JadwalReguler::with('mataKuliah')
            ->where('ruangan_id', $ruanganId)
            ->where('aktif', true)
            ->where('hari', $isoDay)
            ->whereDate('tanggal_mulai', '<=', $dateStr)
            ->whereDate('tanggal_selesai', '>=', $dateStr);

        if (! empty($overriddenRegularIds)) {
            $regularQuery->whereNotIn('id', $overriddenRegularIds);
        }

        $slots = [];

        foreach ($regularQuery->get() as $jr) {
            $slots[] = [
                'jam_mulai' => $this->formatTime($jr->jam_mulai),
                'jam_selesai' => $this->formatTime($jr->jam_selesai),
                'nama_mk' => $jr->mataKuliah?->nama_mk ?? '',
                'nama_kelas' => $jr->nama_kelas,
                'dosen' => $jr->dosen,
                'jenis_khusus' => null,
            ];
        }

        foreach ($specials as $jk) {
            if ($jk->jenis === 'pembatalan') {
                continue;
            }

            $targetRoomId = $jk->ruangan_id ?? $jk->jadwalReguler?->ruangan_id;
            if ((int) $targetRoomId !== $ruanganId) {
                continue;
            }

            if ($jk->jam_mulai === null || $jk->jam_selesai === null) {
                continue;
            }

            $slots[] = [
                'jam_mulai' => $this->formatTime($jk->jam_mulai),
                'jam_selesai' => $this->formatTime($jk->jam_selesai),
                'nama_mk' => $jk->mataKuliah?->nama_mk ?? '',
                'nama_kelas' => $jk->nama_kelas,
                'dosen' => $jk->dosen,
                'jenis_khusus' => $jk->jenis,
            ];
        }

        usort(
            $slots,
            fn (array $a, array $b) => $this->toMinutes($a['jam_mulai']) <=> $this->toMinutes($b['jam_mulai'])
        );

        return $slots;
    }

    /**
     * Mencari daftar ruangan yang tersedia (tanpa jadwal bertabrakan) pada rentang waktu yang diminta.
     *
     * @return array<int, array<string, mixed>>
     */
    public function searchAvailableRooms(
        string $tanggal,
        string $jamMulai,
        string $jamSelesai,
        ?int $gedungId = null,
        ?int $kapasitasMin = null
    ): array {
        $query = Ruangan::with(['gedung', 'fasilitas'])
            ->orderBy('gedung_id')
            ->orderBy('kode_ruangan');

        if ($gedungId !== null) {
            $query->where('gedung_id', $gedungId);
        }

        if ($kapasitasMin !== null) {
            $query->where('kapasitas', '>=', $kapasitasMin);
        }

        $endMin = $this->toMinutes($jamSelesai);
        $results = [];

        foreach ($query->get() as $ruangan) {
            $slots = $this->effectiveSchedulesForRoom($ruangan->id, $tanggal);

            $hasConflict = false;
            foreach ($slots as $slot) {
                if ($this->isOverlapping($slot['jam_mulai'], $slot['jam_selesai'], $jamMulai, $jamSelesai)) {
                    $hasConflict = true;
                    break;
                }
            }

            if ($hasConflict) {
                continue;
            }

            $nextSlot = null;
            foreach ($slots as $slot) {
                if ($this->toMinutes($slot['jam_mulai']) >= $endMin) {
                    $nextSlot = $slot;
                    break;
                }
            }

            $nearUpcoming = $nextSlot !== null
                && ($this->toMinutes($nextSlot['jam_mulai']) - $endMin <= 60);

            $statusKetersediaan = $nearUpcoming ? 'terjadwal' : 'tersedia';
            $labelStatus = $nearUpcoming
                ? 'Terjadwal '.$this->dotTime($nextSlot['jam_mulai'])
                : 'Tersedia';

            [$catatanKondisi, $perluPerhatian] = $this->summarizeCondition($ruangan);

            $jadwalBerikutnya = $nextSlot !== null
                ? 'Berikutnya '.$this->dotTime($nextSlot['jam_mulai']).' · '.$nextSlot['nama_mk']
                : 'Tidak ada jadwal lagi';

            $results[] = array_merge($this->formatRoomBase($ruangan), [
                'status_ketersediaan' => $statusKetersediaan,
                'label_status' => $labelStatus,
                'catatan_kondisi' => $catatanKondisi,
                'kondisi_perlu_perhatian' => $perluPerhatian,
                'jadwal_berikutnya' => $jadwalBerikutnya,
            ]);
        }

        return $results;
    }

    /**
     * Mengevaluasi detail ruangan beserta status ketersediaan pada titik waktu tertentu.
     *
     * @return array<string, mixed>
     */
    public function evaluateRoomDetail(
        Ruangan $ruangan,
        ?string $tanggal = null,
        ?string $jam = null
    ): array {
        $ruangan->loadMissing(['gedung', 'fasilitas']);
        $now = now();
        $targetDate = $tanggal ?? $now->toDateString();
        $targetTime = $jam ?? $now->format('H:i');
        $refMin = $this->toMinutes($targetTime);

        $slots = $this->effectiveSchedulesForRoom($ruangan->id, $targetDate);

        $ongoing = null;
        $nextSlot = null;

        foreach ($slots as $slot) {
            $sStart = $this->toMinutes($slot['jam_mulai']);
            $sEnd = $this->toMinutes($slot['jam_selesai']);

            if ($sStart <= $refMin && $sEnd > $refMin) {
                $ongoing = $slot;
            } elseif ($sStart > $refMin && $nextSlot === null) {
                $nextSlot = $slot;
            }
        }

        if ($ongoing !== null) {
            $status = 'sedang_digunakan';
            $label = 'Sedang digunakan';
        } elseif ($nextSlot !== null) {
            $status = 'terjadwal';
            $label = 'Terjadwal '.$this->dotTime($nextSlot['jam_mulai']);
        } else {
            $status = 'tersedia';
            $label = 'Tersedia';
        }

        [$catatanKondisi, $perluPerhatian] = $this->summarizeCondition($ruangan);

        $jadwalBerikutnya = $nextSlot !== null
            ? 'Berikutnya '.$this->dotTime($nextSlot['jam_mulai']).' · '.$nextSlot['nama_mk']
            : 'Tidak ada jadwal lagi';

        return array_merge($this->formatRoomBase($ruangan), [
            'status_ketersediaan' => $status,
            'label_status' => $label,
            'catatan_kondisi' => $catatanKondisi,
            'kondisi_perlu_perhatian' => $perluPerhatian,
            'jadwal_berikutnya' => $jadwalBerikutnya,
            'fasilitas' => $ruangan->fasilitas->map(fn ($f) => [
                'id' => $f->id,
                'ruangan_id' => $f->ruangan_id,
                'kode_ruangan' => $ruangan->kode_ruangan,
                'nama_gedung' => $ruangan->gedung?->nama_gedung ?? '',
                'nama_fasilitas' => $f->nama_fasilitas,
                'kondisi' => $f->kondisi,
                'keterangan' => $f->keterangan,
            ])->values()->all(),
            'jadwal' => $slots,
        ]);
    }

    /**
     * Mengecek apakah jadwal reguler baru/edit bertabrakan dengan jadwal reguler aktif lain di ruangan yang sama.
     */
    public function hasRegularConflict(
        int $ruanganId,
        int $hari,
        string $jamMulai,
        string $jamSelesai,
        string $tanggalMulai,
        string $tanggalSelesai,
        ?int $ignoreId = null
    ): bool {
        $query = JadwalReguler::where('ruangan_id', $ruanganId)
            ->where('aktif', true)
            ->where('hari', $hari)
            ->whereDate('tanggal_mulai', '<=', $tanggalSelesai)
            ->whereDate('tanggal_selesai', '>=', $tanggalMulai);

        if ($ignoreId !== null) {
            $query->where('id', '!=', $ignoreId);
        }

        foreach ($query->get() as $other) {
            if ($this->isOverlapping($jamMulai, $jamSelesai, $other->jam_mulai, $other->jam_selesai)) {
                return true;
            }
        }

        return false;
    }

    /**
     * Mengecek apakah jadwal khusus (perubahan/pengganti) bertabrakan dengan jadwal efektif lain di ruangan tersebut pada tanggal itu.
     */
    public function hasSpecialConflict(
        int $ruanganId,
        string $tanggal,
        string $jamMulai,
        string $jamSelesai,
        ?int $ignoreJadwalKhususId = null,
        ?int $overriddenJadwalRegulerId = null
    ): bool {
        $slots = $this->effectiveSchedulesForRoom(
            $ruanganId,
            $tanggal,
            ignoreJadwalKhususId: $ignoreJadwalKhususId,
            ignoreJadwalRegulerId: $overriddenJadwalRegulerId
        );

        foreach ($slots as $slot) {
            if ($this->isOverlapping($jamMulai, $jamSelesai, $slot['jam_mulai'], $slot['jam_selesai'])) {
                return true;
            }
        }

        return false;
    }

    /**
     * @return array<string, mixed>
     */
    public function formatRoomBase(Ruangan $ruangan): array
    {
        return [
            'id' => $ruangan->id,
            'gedung_id' => $ruangan->gedung_id,
            'nama_gedung' => $ruangan->gedung?->nama_gedung ?? '',
            'kode_ruangan' => $ruangan->kode_ruangan,
            'nama_ruangan' => $ruangan->nama_ruangan,
            'kapasitas' => $ruangan->kapasitas,
            'jenis_ruangan' => $ruangan->jenis_ruangan,
            'kondisi' => $ruangan->kondisi,
        ];
    }

    /**
     * @return array{0: string, 1: bool}
     */
    private function summarizeCondition(Ruangan $ruangan): array
    {
        if ($ruangan->kondisi === 'rusak') {
            return ['Ruangan rusak', true];
        }

        $bermasalah = $ruangan->fasilitas->first(fn ($f) => $f->kondisi !== 'baik');
        if ($bermasalah !== null) {
            $suffix = $bermasalah->kondisi === 'perbaikan' ? 'dalam perbaikan' : 'rusak';

            return [$bermasalah->nama_fasilitas.' '.$suffix, true];
        }

        if ($ruangan->kondisi === 'perbaikan') {
            return ['Dalam perbaikan', true];
        }

        return ['Kondisi baik', false];
    }

    private function toMinutes(string $time): int
    {
        $parts = preg_split('/[:.]/', trim($time));
        $h = isset($parts[0]) ? (int) $parts[0] : 0;
        $m = isset($parts[1]) ? (int) $parts[1] : 0;

        return $h * 60 + $m;
    }

    private function formatTime(string $time): string
    {
        $parts = preg_split('/[:.]/', trim($time));
        $h = str_pad((string) ((int) ($parts[0] ?? 0)), 2, '0', STR_PAD_LEFT);
        $m = str_pad((string) ((int) ($parts[1] ?? 0)), 2, '0', STR_PAD_LEFT);

        return "{$h}:{$m}";
    }

    private function dotTime(string $time): string
    {
        return str_replace(':', '.', $this->formatTime($time));
    }
}
