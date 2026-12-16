<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\CreateLaporanRequest;
use App\Models\Fasilitas;
use App\Models\FotoLaporan;
use App\Models\LaporanKerusakan;
use App\Models\Notifikasi;
use App\Models\RiwayatLaporan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class LaporanController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = LaporanKerusakan::with([
            'user',
            'fasilitas.ruangan.gedung',
            'fotoLaporan',
            'riwayatLaporan.user',
        ])
            ->where('user_id', $user->id)
            ->orderByDesc('id');

        if ($request->filled('status')) {
            $query->where('status', (string) $request->query('status'));
        }

        $items = $query->get()->map(fn (LaporanKerusakan $l) => self::formatLaporan($l));

        return response()->json(['data' => $items]);
    }

    public function store(CreateLaporanRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();
        $fasilitas = Fasilitas::with('ruangan')->findOrFail((int) $validated['fasilitas_id']);

        $laporan = DB::transaction(function () use ($request, $user, $validated, $fasilitas) {
            $now = now();

            $laporan = LaporanKerusakan::create([
                'user_id' => $user->id,
                'fasilitas_id' => $fasilitas->id,
                'judul' => trim($validated['judul']),
                'deskripsi' => trim($validated['deskripsi']),
                'status' => 'menunggu',
            ]);

            if ($request->hasFile('foto')) {
                foreach ($request->file('foto') as $file) {
                    $path = $file->store('laporan', 'public');
                    FotoLaporan::create([
                        'laporan_id' => $laporan->id,
                        'path_foto' => $path,
                        'created_at' => $now,
                    ]);
                }
            }

            RiwayatLaporan::create([
                'laporan_id' => $laporan->id,
                'user_id' => $user->id,
                'status' => 'menunggu',
                'catatan' => 'Laporan terkirim.',
                'created_at' => $now,
            ]);

            $kodeRuang = $fasilitas->ruangan?->kode_ruangan ?? '';
            Notifikasi::create([
                'user_id' => $user->id,
                'judul' => 'Laporan terkirim',
                'pesan' => 'Laporan '.strtolower($fasilitas->nama_fasilitas)." {$kodeRuang} berhasil dikirim ke admin.",
                'dibaca' => false,
                'created_at' => $now,
            ]);

            return $laporan->load([
                'user',
                'fasilitas.ruangan.gedung',
                'fotoLaporan',
                'riwayatLaporan.user',
            ]);
        });

        return response()->json([
            'message' => 'Laporan kerusakan berhasil dikirim.',
            'data' => self::formatLaporan($laporan),
        ], 201);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $laporan = LaporanKerusakan::with([
            'user',
            'fasilitas.ruangan.gedung',
            'fotoLaporan',
            'riwayatLaporan.user',
        ])->find($id);

        if (! $laporan) {
            return response()->json(['message' => 'Laporan tidak ditemukan.'], 404);
        }

        $user = $request->user();
        if (! $user->isAdmin() && $laporan->user_id !== $user->id) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses untuk melihat laporan ini.',
            ], 403);
        }

        return response()->json(['data' => self::formatLaporan($laporan)]);
    }

    public function riwayat(Request $request, int $id): JsonResponse
    {
        $laporan = LaporanKerusakan::with('riwayatLaporan.user')->find($id);

        if (! $laporan) {
            return response()->json(['message' => 'Laporan tidak ditemukan.'], 404);
        }

        $user = $request->user();
        if (! $user->isAdmin() && $laporan->user_id !== $user->id) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses untuk melihat riwayat laporan ini.',
            ], 403);
        }

        $items = $laporan->riwayatLaporan->map(fn (RiwayatLaporan $r) => [
            'id' => $r->id,
            'status' => $r->status,
            'catatan' => $r->catatan,
            'oleh_nama' => $r->user?->nama ?? 'Admin',
            'created_at' => $r->created_at?->toIso8601String(),
        ]);

        return response()->json(['data' => $items]);
    }

    /**
     * @return array<string, mixed>
     */
    public static function formatLaporan(LaporanKerusakan $laporan): array
    {
        $fasilitas = $laporan->fasilitas;
        $ruangan = $fasilitas?->ruangan;
        $gedung = $ruangan?->gedung;

        return [
            'id' => $laporan->id,
            'user_id' => $laporan->user_id,
            'pelapor_nama' => $laporan->user?->nama ?? 'Mahasiswa',
            'fasilitas_id' => $laporan->fasilitas_id,
            'nama_fasilitas' => $fasilitas?->nama_fasilitas ?? '',
            'kode_ruangan' => $ruangan?->kode_ruangan ?? '',
            'nama_gedung' => $gedung?->nama_gedung ?? '',
            'judul' => $laporan->judul,
            'deskripsi' => $laporan->deskripsi,
            'status' => $laporan->status,
            'created_at' => $laporan->created_at?->toIso8601String(),
            'foto_laporan' => $laporan->fotoLaporan->map(fn (FotoLaporan $f) => [
                'id' => $f->id,
                'path_foto' => $f->path_foto,
            ])->values()->all(),
            'riwayat_laporan' => $laporan->riwayatLaporan->map(fn (RiwayatLaporan $r) => [
                'id' => $r->id,
                'status' => $r->status,
                'catatan' => $r->catatan,
                'oleh_nama' => $r->user?->nama ?? 'Admin',
                'created_at' => $r->created_at?->toIso8601String(),
            ])->values()->all(),
        ];
    }
}
