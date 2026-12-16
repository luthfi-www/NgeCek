<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\JadwalKhususRequest;
use App\Http\Requests\Admin\JadwalRegulerRequest;
use App\Models\JadwalKhusus;
use App\Models\JadwalReguler;
use App\Services\KetersediaanRuanganService;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;

class JadwalController extends Controller
{
    public function __construct(
        private readonly KetersediaanRuanganService $ketersediaanService
    ) {}

    // =========================================================================
    // JADWAL REGULER
    // =========================================================================

    public function regulerIndex(): JsonResponse
    {
        $items = JadwalReguler::with(['ruangan', 'mataKuliah'])
            ->orderByDesc('id')
            ->get()
            ->map(fn (JadwalReguler $jr) => $this->formatReguler($jr));

        return response()->json(['data' => $items]);
    }

    public function regulerStore(JadwalRegulerRequest $request): JsonResponse
    {
        $v = $request->validated();
        $aktif = array_key_exists('aktif', $v) ? (bool) $v['aktif'] : true;
        $jamMulai = $this->normalizeTime($v['jam_mulai']);
        $jamSelesai = $this->normalizeTime($v['jam_selesai']);

        if (
            $aktif &&
            $this->ketersediaanService->hasRegularConflict(
                ruanganId: (int) $v['ruangan_id'],
                hari: (int) $v['hari'],
                jamMulai: $jamMulai,
                jamSelesai: $jamSelesai,
                tanggalMulai: $v['tanggal_mulai'],
                tanggalSelesai: $v['tanggal_selesai'],
            )
        ) {
            return response()->json([
                'message' => 'Jadwal bertabrakan dengan jadwal reguler lain di ruangan yang sama.',
                'errors' => [
                    'jam_mulai' => ['Jadwal bertabrakan dengan jadwal reguler lain di ruangan yang sama.'],
                ],
            ], 422);
        }

        $jr = JadwalReguler::create([
            'ruangan_id' => (int) $v['ruangan_id'],
            'mata_kuliah_id' => (int) $v['mata_kuliah_id'],
            'nama_kelas' => trim($v['nama_kelas']),
            'dosen' => trim($v['dosen']),
            'hari' => (int) $v['hari'],
            'jam_mulai' => $jamMulai,
            'jam_selesai' => $jamSelesai,
            'tanggal_mulai' => $v['tanggal_mulai'],
            'tanggal_selesai' => $v['tanggal_selesai'],
            'aktif' => $aktif,
        ])->load(['ruangan', 'mataKuliah']);

        return response()->json([
            'message' => 'Jadwal reguler berhasil disimpan.',
            'data' => $this->formatReguler($jr),
        ], 201);
    }

    public function regulerUpdate(JadwalRegulerRequest $request, int $id): JsonResponse
    {
        $jr = JadwalReguler::find($id);
        if (! $jr) {
            return response()->json(['message' => 'Jadwal reguler tidak ditemukan.'], 404);
        }

        $v = $request->validated();
        $aktif = array_key_exists('aktif', $v) ? (bool) $v['aktif'] : $jr->aktif;
        $jamMulai = $this->normalizeTime($v['jam_mulai']);
        $jamSelesai = $this->normalizeTime($v['jam_selesai']);

        if (
            $aktif &&
            $this->ketersediaanService->hasRegularConflict(
                ruanganId: (int) $v['ruangan_id'],
                hari: (int) $v['hari'],
                jamMulai: $jamMulai,
                jamSelesai: $jamSelesai,
                tanggalMulai: $v['tanggal_mulai'],
                tanggalSelesai: $v['tanggal_selesai'],
                ignoreId: $jr->id,
            )
        ) {
            return response()->json([
                'message' => 'Jadwal bertabrakan dengan jadwal reguler lain di ruangan yang sama.',
                'errors' => [
                    'jam_mulai' => ['Jadwal bertabrakan dengan jadwal reguler lain di ruangan yang sama.'],
                ],
            ], 422);
        }

        $jr->update([
            'ruangan_id' => (int) $v['ruangan_id'],
            'mata_kuliah_id' => (int) $v['mata_kuliah_id'],
            'nama_kelas' => trim($v['nama_kelas']),
            'dosen' => trim($v['dosen']),
            'hari' => (int) $v['hari'],
            'jam_mulai' => $jamMulai,
            'jam_selesai' => $jamSelesai,
            'tanggal_mulai' => $v['tanggal_mulai'],
            'tanggal_selesai' => $v['tanggal_selesai'],
            'aktif' => $aktif,
        ]);

        return response()->json([
            'message' => 'Jadwal reguler berhasil diperbarui.',
            'data' => $this->formatReguler($jr->load(['ruangan', 'mataKuliah'])),
        ]);
    }

    public function regulerDestroy(int $id): JsonResponse
    {
        $jr = JadwalReguler::find($id);
        if (! $jr) {
            return response()->json(['message' => 'Jadwal reguler tidak ditemukan.'], 404);
        }

        if ($jr->jadwalKhusus()->exists()) {
            return response()->json([
                'message' => 'Jadwal reguler tidak bisa dihapus karena dirujuk jadwal khusus.',
            ], 409);
        }

        try {
            $jr->delete();
        } catch (QueryException) {
            return response()->json([
                'message' => 'Jadwal reguler tidak bisa dihapus karena masih digunakan oleh data lain.',
            ], 409);
        }

        return response()->json(['message' => 'Jadwal reguler berhasil dihapus.']);
    }

    // =========================================================================
    // JADWAL KHUSUS
    // =========================================================================

    public function khususIndex(): JsonResponse
    {
        $items = JadwalKhusus::with(['ruangan', 'mataKuliah'])
            ->orderByDesc('tanggal')
            ->orderByDesc('id')
            ->get()
            ->map(fn (JadwalKhusus $jk) => $this->formatKhusus($jk));

        return response()->json(['data' => $items]);
    }

    public function khususStore(JadwalKhususRequest $request): JsonResponse
    {
        return $this->saveKhusus($request->validated(), null);
    }

    public function khususUpdate(JadwalKhususRequest $request, int $id): JsonResponse
    {
        $jk = JadwalKhusus::find($id);
        if (! $jk) {
            return response()->json(['message' => 'Jadwal khusus tidak ditemukan.'], 404);
        }

        return $this->saveKhusus($request->validated(), $jk);
    }

    public function khususDestroy(int $id): JsonResponse
    {
        $jk = JadwalKhusus::find($id);
        if (! $jk) {
            return response()->json(['message' => 'Jadwal khusus tidak ditemukan.'], 404);
        }

        $jk->delete();

        return response()->json(['message' => 'Jadwal khusus berhasil dihapus.']);
    }

    private function saveKhusus(array $v, ?JadwalKhusus $existing): JsonResponse
    {
        $jenis = $v['jenis'];
        $tanggal = $v['tanggal'];

        if ($jenis === 'pembatalan' || $jenis === 'perubahan') {
            $reguler = JadwalReguler::findOrFail((int) $v['jadwal_reguler_id']);
            $jadwalRegulerId = $reguler->id;
            $mataKuliahId = $reguler->mata_kuliah_id;
            $namaKelas = $reguler->nama_kelas;
            $dosen = $reguler->dosen;

            if ($jenis === 'pembatalan') {
                $ruanganId = null;
                $jamMulai = null;
                $jamSelesai = null;
            } else {
                $ruanganId = isset($v['ruangan_id']) ? (int) $v['ruangan_id'] : $reguler->ruangan_id;
                $jamMulai = $this->normalizeTime($v['jam_mulai']);
                $jamSelesai = $this->normalizeTime($v['jam_selesai']);
            }
        } else {
            // pengganti
            $jadwalRegulerId = null;
            $ruanganId = (int) $v['ruangan_id'];
            $mataKuliahId = (int) $v['mata_kuliah_id'];
            $namaKelas = trim($v['nama_kelas']);
            $dosen = trim($v['dosen']);
            $jamMulai = $this->normalizeTime($v['jam_mulai']);
            $jamSelesai = $this->normalizeTime($v['jam_selesai']);
        }

        if ($ruanganId !== null && $jamMulai !== null && $jamSelesai !== null) {
            $conflict = $this->ketersediaanService->hasSpecialConflict(
                ruanganId: $ruanganId,
                tanggal: $tanggal,
                jamMulai: $jamMulai,
                jamSelesai: $jamSelesai,
                ignoreJadwalKhususId: $existing?->id,
                overriddenJadwalRegulerId: $jadwalRegulerId,
            );

            if ($conflict) {
                return response()->json([
                    'message' => 'Jadwal khusus bertabrakan dengan jadwal lain di ruangan tersebut.',
                    'errors' => [
                        'jam_mulai' => ['Jadwal khusus bertabrakan dengan jadwal lain di ruangan tersebut.'],
                    ],
                ], 422);
            }
        }

        $payload = [
            'jadwal_reguler_id' => $jadwalRegulerId,
            'ruangan_id' => $ruanganId,
            'mata_kuliah_id' => $mataKuliahId,
            'nama_kelas' => $namaKelas,
            'dosen' => $dosen,
            'jenis' => $jenis,
            'tanggal' => $tanggal,
            'jam_mulai' => $jamMulai,
            'jam_selesai' => $jamSelesai,
            'keterangan' => isset($v['keterangan']) && trim($v['keterangan']) !== '' ? trim($v['keterangan']) : null,
        ];

        if ($existing === null) {
            $jk = JadwalKhusus::create($payload)->load(['ruangan', 'mataKuliah']);

            return response()->json([
                'message' => 'Jadwal khusus berhasil disimpan.',
                'data' => $this->formatKhusus($jk),
            ], 201);
        }

        $existing->update($payload);

        return response()->json([
            'message' => 'Jadwal khusus berhasil diperbarui.',
            'data' => $this->formatKhusus($existing->load(['ruangan', 'mataKuliah'])),
        ]);
    }

    private function formatReguler(JadwalReguler $jr): array
    {
        return [
            'id' => $jr->id,
            'ruangan_id' => $jr->ruangan_id,
            'kode_ruangan' => $jr->ruangan?->kode_ruangan ?? '',
            'mata_kuliah_id' => $jr->mata_kuliah_id,
            'nama_mk' => $jr->mataKuliah?->nama_mk ?? '',
            'nama_kelas' => $jr->nama_kelas,
            'dosen' => $jr->dosen,
            'hari' => $jr->hari,
            'jam_mulai' => substr($jr->jam_mulai, 0, 5),
            'jam_selesai' => substr($jr->jam_selesai, 0, 5),
            'tanggal_mulai' => $jr->tanggal_mulai?->format('Y-m-d'),
            'tanggal_selesai' => $jr->tanggal_selesai?->format('Y-m-d'),
            'aktif' => $jr->aktif,
        ];
    }

    private function formatKhusus(JadwalKhusus $jk): array
    {
        return [
            'id' => $jk->id,
            'jadwal_reguler_id' => $jk->jadwal_reguler_id,
            'ruangan_id' => $jk->ruangan_id,
            'kode_ruangan' => $jk->ruangan?->kode_ruangan,
            'mata_kuliah_id' => $jk->mata_kuliah_id,
            'nama_mk' => $jk->mataKuliah?->nama_mk ?? '',
            'nama_kelas' => $jk->nama_kelas,
            'dosen' => $jk->dosen,
            'jenis' => $jk->jenis,
            'tanggal' => $jk->tanggal?->format('Y-m-d'),
            'jam_mulai' => $jk->jam_mulai ? substr($jk->jam_mulai, 0, 5) : null,
            'jam_selesai' => $jk->jam_selesai ? substr($jk->jam_selesai, 0, 5) : null,
            'keterangan' => $jk->keterangan,
        ];
    }

    private function normalizeTime(string $time): string
    {
        $parts = preg_split('/[:.]/', trim($time));
        $h = str_pad((string) ((int) ($parts[0] ?? 0)), 2, '0', STR_PAD_LEFT);
        $m = str_pad((string) ((int) ($parts[1] ?? 0)), 2, '0', STR_PAD_LEFT);

        return "{$h}:{$m}:00";
    }
}
