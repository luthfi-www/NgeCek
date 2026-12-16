<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\SearchRuanganRequest;
use App\Models\Fasilitas;
use App\Models\Gedung;
use App\Models\JadwalKhusus;
use App\Models\JadwalReguler;
use App\Models\Ruangan;
use App\Services\KetersediaanRuanganService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RoomController extends Controller
{
    public function __construct(
        private readonly KetersediaanRuanganService $ketersediaanService
    ) {}

    public function gedungList(): JsonResponse
    {
        $items = Gedung::orderBy('nama_gedung')->get()->map(fn (Gedung $g) => [
            'id' => $g->id,
            'nama_gedung' => $g->nama_gedung,
            'lokasi' => $g->lokasi,
        ]);

        return response()->json(['data' => $items]);
    }

    public function ruanganList(Request $request): JsonResponse
    {
        $query = Ruangan::with('gedung')
            ->orderBy('gedung_id')
            ->orderBy('kode_ruangan');

        if ($request->filled('gedung_id')) {
            $query->where('gedung_id', (int) $request->query('gedung_id'));
        }

        $items = $query->get()->map(
            fn (Ruangan $r) => $this->ketersediaanService->formatRoomBase($r)
        );

        return response()->json(['data' => $items]);
    }

    public function search(SearchRuanganRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $results = $this->ketersediaanService->searchAvailableRooms(
            tanggal: $validated['tanggal'],
            jamMulai: $validated['jam_mulai'],
            jamSelesai: $validated['jam_selesai'],
            gedungId: isset($validated['gedung_id']) ? (int) $validated['gedung_id'] : null,
            kapasitasMin: isset($validated['kapasitas_min']) ? (int) $validated['kapasitas_min'] : null,
        );

        return response()->json(['data' => $results]);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $ruangan = Ruangan::with(['gedung', 'fasilitas'])->find($id);
        if (! $ruangan) {
            return response()->json(['message' => 'Ruangan tidak ditemukan.'], 404);
        }

        $tanggal = $request->query('tanggal');
        $jam = $request->query('jam');

        return response()->json([
            'data' => $this->ketersediaanService->evaluateRoomDetail(
                $ruangan,
                is_string($tanggal) && $tanggal !== '' ? $tanggal : null,
                is_string($jam) && $jam !== '' ? $jam : null,
            ),
        ]);
    }

    public function jadwal(Request $request, int $id): JsonResponse
    {
        $ruangan = Ruangan::find($id);
        if (! $ruangan) {
            return response()->json(['message' => 'Ruangan tidak ditemukan.'], 404);
        }

        $tanggal = (string) $request->query('tanggal', now()->toDateString());
        $slots = $this->ketersediaanService->effectiveSchedulesForRoom($ruangan->id, $tanggal);

        return response()->json(['data' => $slots]);
    }

    public function fasilitasList(Request $request): JsonResponse
    {
        $query = Fasilitas::with('ruangan.gedung')->orderBy('ruangan_id')->orderBy('nama_fasilitas');

        if ($request->filled('ruangan_id')) {
            $query->where('ruangan_id', (int) $request->query('ruangan_id'));
        }

        $items = $query->get()->map(fn (Fasilitas $f) => [
            'id' => $f->id,
            'ruangan_id' => $f->ruangan_id,
            'kode_ruangan' => $f->ruangan?->kode_ruangan ?? '',
            'nama_gedung' => $f->ruangan?->gedung?->nama_gedung ?? '',
            'nama_fasilitas' => $f->nama_fasilitas,
            'kondisi' => $f->kondisi,
            'keterangan' => $f->keterangan,
        ]);

        return response()->json(['data' => $items]);
    }

    public function jadwalUmum(Request $request): JsonResponse
    {
        $tipe = $request->query('tipe', 'reguler');

        if ($tipe === 'khusus') {
            $items = JadwalKhusus::with(['ruangan', 'mataKuliah'])
                ->orderByDesc('tanggal')
                ->get()
                ->map(fn (JadwalKhusus $jk) => [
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
                ]);

            return response()->json(['data' => $items]);
        }

        $items = JadwalReguler::with(['ruangan', 'mataKuliah'])
            ->orderBy('hari')
            ->orderBy('jam_mulai')
            ->get()
            ->map(fn (JadwalReguler $jr) => [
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
            ]);

        return response()->json(['data' => $items]);
    }
}
