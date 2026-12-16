<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\FasilitasRequest;
use App\Http\Requests\Admin\GedungRequest;
use App\Http\Requests\Admin\MataKuliahRequest;
use App\Http\Requests\Admin\RuanganRequest;
use App\Models\Fasilitas;
use App\Models\Gedung;
use App\Models\MataKuliah;
use App\Models\Ruangan;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;

class MasterDataController extends Controller
{
    // =========================================================================
    // GEDUNG
    // =========================================================================

    public function gedungIndex(): JsonResponse
    {
        $items = Gedung::orderBy('nama_gedung')->get()->map(fn (Gedung $g) => [
            'id' => $g->id,
            'nama_gedung' => $g->nama_gedung,
            'lokasi' => $g->lokasi,
        ]);

        return response()->json(['data' => $items]);
    }

    public function gedungStore(GedungRequest $request): JsonResponse
    {
        $v = $request->validated();
        $gedung = Gedung::create([
            'nama_gedung' => trim($v['nama_gedung']),
            'lokasi' => isset($v['lokasi']) && trim($v['lokasi']) !== '' ? trim($v['lokasi']) : null,
        ]);

        return response()->json([
            'message' => 'Gedung berhasil ditambahkan.',
            'data' => [
                'id' => $gedung->id,
                'nama_gedung' => $gedung->nama_gedung,
                'lokasi' => $gedung->lokasi,
            ],
        ], 201);
    }

    public function gedungUpdate(GedungRequest $request, int $id): JsonResponse
    {
        $gedung = Gedung::find($id);
        if (! $gedung) {
            return response()->json(['message' => 'Gedung tidak ditemukan.'], 404);
        }

        $v = $request->validated();
        $gedung->update([
            'nama_gedung' => trim($v['nama_gedung']),
            'lokasi' => isset($v['lokasi']) && trim($v['lokasi']) !== '' ? trim($v['lokasi']) : null,
        ]);

        return response()->json([
            'message' => 'Gedung berhasil diperbarui.',
            'data' => [
                'id' => $gedung->id,
                'nama_gedung' => $gedung->nama_gedung,
                'lokasi' => $gedung->lokasi,
            ],
        ]);
    }

    public function gedungDestroy(int $id): JsonResponse
    {
        $gedung = Gedung::find($id);
        if (! $gedung) {
            return response()->json(['message' => 'Gedung tidak ditemukan.'], 404);
        }

        if ($gedung->ruangan()->exists()) {
            return response()->json([
                'message' => 'Gedung tidak bisa dihapus karena masih memiliki data ruangan.',
            ], 409);
        }

        try {
            $gedung->delete();
        } catch (QueryException) {
            return response()->json([
                'message' => 'Gedung tidak bisa dihapus karena masih digunakan oleh data lain.',
            ], 409);
        }

        return response()->json(['message' => 'Gedung berhasil dihapus.']);
    }

    // =========================================================================
    // RUANGAN
    // =========================================================================

    public function ruanganIndex(): JsonResponse
    {
        $items = Ruangan::with('gedung')
            ->orderBy('gedung_id')
            ->orderBy('kode_ruangan')
            ->get()
            ->map(fn (Ruangan $r) => $this->formatRuangan($r));

        return response()->json(['data' => $items]);
    }

    public function ruanganStore(RuanganRequest $request): JsonResponse
    {
        $v = $request->validated();
        $ruangan = Ruangan::create([
            'gedung_id' => (int) $v['gedung_id'],
            'kode_ruangan' => trim($v['kode_ruangan']),
            'nama_ruangan' => trim($v['nama_ruangan']),
            'kapasitas' => (int) $v['kapasitas'],
            'jenis_ruangan' => trim($v['jenis_ruangan']),
            'kondisi' => $v['kondisi'],
        ])->load('gedung');

        return response()->json([
            'message' => 'Ruangan berhasil ditambahkan.',
            'data' => $this->formatRuangan($ruangan),
        ], 201);
    }

    public function ruanganUpdate(RuanganRequest $request, int $id): JsonResponse
    {
        $ruangan = Ruangan::find($id);
        if (! $ruangan) {
            return response()->json(['message' => 'Ruangan tidak ditemukan.'], 404);
        }

        $v = $request->validated();
        $ruangan->update([
            'gedung_id' => (int) $v['gedung_id'],
            'kode_ruangan' => trim($v['kode_ruangan']),
            'nama_ruangan' => trim($v['nama_ruangan']),
            'kapasitas' => (int) $v['kapasitas'],
            'jenis_ruangan' => trim($v['jenis_ruangan']),
            'kondisi' => $v['kondisi'],
        ]);

        return response()->json([
            'message' => 'Ruangan berhasil diperbarui.',
            'data' => $this->formatRuangan($ruangan->load('gedung')),
        ]);
    }

    public function ruanganDestroy(int $id): JsonResponse
    {
        $ruangan = Ruangan::find($id);
        if (! $ruangan) {
            return response()->json(['message' => 'Ruangan tidak ditemukan.'], 404);
        }

        if (
            $ruangan->fasilitas()->exists() ||
            $ruangan->jadwalReguler()->exists() ||
            $ruangan->jadwalKhusus()->exists()
        ) {
            return response()->json([
                'message' => 'Ruangan tidak bisa dihapus karena masih memiliki fasilitas atau jadwal.',
            ], 409);
        }

        try {
            $ruangan->delete();
        } catch (QueryException) {
            return response()->json([
                'message' => 'Ruangan tidak bisa dihapus karena masih digunakan oleh data lain.',
            ], 409);
        }

        return response()->json(['message' => 'Ruangan berhasil dihapus.']);
    }

    // =========================================================================
    // FASILITAS
    // =========================================================================

    public function fasilitasIndex(): JsonResponse
    {
        $items = Fasilitas::with('ruangan.gedung')
            ->orderBy('ruangan_id')
            ->orderBy('nama_fasilitas')
            ->get()
            ->map(fn (Fasilitas $f) => $this->formatFasilitas($f));

        return response()->json(['data' => $items]);
    }

    public function fasilitasStore(FasilitasRequest $request): JsonResponse
    {
        $v = $request->validated();
        $fasilitas = Fasilitas::create([
            'ruangan_id' => (int) $v['ruangan_id'],
            'nama_fasilitas' => trim($v['nama_fasilitas']),
            'kondisi' => $v['kondisi'],
            'keterangan' => isset($v['keterangan']) && trim($v['keterangan']) !== '' ? trim($v['keterangan']) : null,
        ])->load('ruangan.gedung');

        return response()->json([
            'message' => 'Fasilitas berhasil ditambahkan.',
            'data' => $this->formatFasilitas($fasilitas),
        ], 201);
    }

    public function fasilitasUpdate(FasilitasRequest $request, int $id): JsonResponse
    {
        $fasilitas = Fasilitas::find($id);
        if (! $fasilitas) {
            return response()->json(['message' => 'Fasilitas tidak ditemukan.'], 404);
        }

        $v = $request->validated();
        $fasilitas->update([
            'ruangan_id' => (int) $v['ruangan_id'],
            'nama_fasilitas' => trim($v['nama_fasilitas']),
            'kondisi' => $v['kondisi'],
            'keterangan' => isset($v['keterangan']) && trim($v['keterangan']) !== '' ? trim($v['keterangan']) : null,
        ]);

        return response()->json([
            'message' => 'Fasilitas berhasil diperbarui.',
            'data' => $this->formatFasilitas($fasilitas->load('ruangan.gedung')),
        ]);
    }

    public function fasilitasDestroy(int $id): JsonResponse
    {
        $fasilitas = Fasilitas::find($id);
        if (! $fasilitas) {
            return response()->json(['message' => 'Fasilitas tidak ditemukan.'], 404);
        }

        if ($fasilitas->laporanKerusakan()->exists()) {
            return response()->json([
                'message' => 'Fasilitas tidak bisa dihapus karena sudah pernah dilaporkan.',
            ], 409);
        }

        try {
            $fasilitas->delete();
        } catch (QueryException) {
            return response()->json([
                'message' => 'Fasilitas tidak bisa dihapus karena masih digunakan oleh data lain.',
            ], 409);
        }

        return response()->json(['message' => 'Fasilitas berhasil dihapus.']);
    }

    // =========================================================================
    // MATA KULIAH
    // =========================================================================

    public function mataKuliahIndex(): JsonResponse
    {
        $items = MataKuliah::orderBy('kode_mk')->get()->map(fn (MataKuliah $m) => [
            'id' => $m->id,
            'kode_mk' => $m->kode_mk,
            'nama_mk' => $m->nama_mk,
        ]);

        return response()->json(['data' => $items]);
    }

    public function mataKuliahStore(MataKuliahRequest $request): JsonResponse
    {
        $v = $request->validated();
        $mk = MataKuliah::create([
            'kode_mk' => trim($v['kode_mk']),
            'nama_mk' => trim($v['nama_mk']),
        ]);

        return response()->json([
            'message' => 'Mata kuliah berhasil ditambahkan.',
            'data' => [
                'id' => $mk->id,
                'kode_mk' => $mk->kode_mk,
                'nama_mk' => $mk->nama_mk,
            ],
        ], 201);
    }

    public function mataKuliahUpdate(MataKuliahRequest $request, int $id): JsonResponse
    {
        $mk = MataKuliah::find($id);
        if (! $mk) {
            return response()->json(['message' => 'Mata kuliah tidak ditemukan.'], 404);
        }

        $v = $request->validated();
        $mk->update([
            'kode_mk' => trim($v['kode_mk']),
            'nama_mk' => trim($v['nama_mk']),
        ]);

        return response()->json([
            'message' => 'Mata kuliah berhasil diperbarui.',
            'data' => [
                'id' => $mk->id,
                'kode_mk' => $mk->kode_mk,
                'nama_mk' => $mk->nama_mk,
            ],
        ]);
    }

    public function mataKuliahDestroy(int $id): JsonResponse
    {
        $mk = MataKuliah::find($id);
        if (! $mk) {
            return response()->json(['message' => 'Mata kuliah tidak ditemukan.'], 404);
        }

        if ($mk->jadwalReguler()->exists() || $mk->jadwalKhusus()->exists()) {
            return response()->json([
                'message' => 'Mata kuliah tidak bisa dihapus karena masih dipakai di jadwal.',
            ], 409);
        }

        try {
            $mk->delete();
        } catch (QueryException) {
            return response()->json([
                'message' => 'Mata kuliah tidak bisa dihapus karena masih digunakan oleh data lain.',
            ], 409);
        }

        return response()->json(['message' => 'Mata kuliah berhasil dihapus.']);
    }

    private function formatRuangan(Ruangan $r): array
    {
        return [
            'id' => $r->id,
            'gedung_id' => $r->gedung_id,
            'nama_gedung' => $r->gedung?->nama_gedung ?? '',
            'kode_ruangan' => $r->kode_ruangan,
            'nama_ruangan' => $r->nama_ruangan,
            'kapasitas' => $r->kapasitas,
            'jenis_ruangan' => $r->jenis_ruangan,
            'kondisi' => $r->kondisi,
        ];
    }

    private function formatFasilitas(Fasilitas $f): array
    {
        return [
            'id' => $f->id,
            'ruangan_id' => $f->ruangan_id,
            'kode_ruangan' => $f->ruangan?->kode_ruangan ?? '',
            'nama_gedung' => $f->ruangan?->gedung?->nama_gedung ?? '',
            'nama_fasilitas' => $f->nama_fasilitas,
            'kondisi' => $f->kondisi,
            'keterangan' => $f->keterangan,
        ];
    }
}
