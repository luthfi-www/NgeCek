<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Api\LaporanController;
use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\UpdateStatusLaporanRequest;
use App\Models\LaporanKerusakan;
use App\Models\Notifikasi;
use App\Models\RiwayatLaporan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminLaporanController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = LaporanKerusakan::with([
            'user',
            'fasilitas.ruangan.gedung',
            'fotoLaporan',
            'riwayatLaporan.user',
        ])->orderByDesc('id');

        if ($request->filled('status')) {
            $query->where('status', (string) $request->query('status'));
        }

        $items = $query->get()->map(
            fn (LaporanKerusakan $l) => LaporanController::formatLaporan($l)
        );

        return response()->json(['data' => $items]);
    }

    public function show(int $id): JsonResponse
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

        return response()->json(['data' => LaporanController::formatLaporan($laporan)]);
    }

    public function updateStatus(UpdateStatusLaporanRequest $request, int $id): JsonResponse
    {
        $laporan = LaporanKerusakan::with(['fasilitas.ruangan'])->find($id);
        if (! $laporan) {
            return response()->json(['message' => 'Laporan tidak ditemukan.'], 404);
        }

        $v = $request->validated();
        $admin = $request->user();
        $status = $v['status'];
        $labelStatus = ucfirst($status);
        $catatan = isset($v['catatan']) && trim($v['catatan']) !== ''
            ? trim($v['catatan'])
            : "Status diubah menjadi {$labelStatus}.";

        $updated = DB::transaction(function () use ($laporan, $admin, $status, $labelStatus, $catatan) {
            $now = now();

            $laporan->update(['status' => $status]);

            RiwayatLaporan::create([
                'laporan_id' => $laporan->id,
                'user_id' => $admin->id,
                'status' => $status,
                'catatan' => $catatan,
                'created_at' => $now,
            ]);

            $namaFas = strtolower($laporan->fasilitas?->nama_fasilitas ?? 'fasilitas');
            $kodeRuang = $laporan->fasilitas?->ruangan?->kode_ruangan ?? '';

            Notifikasi::create([
                'user_id' => $laporan->user_id,
                'judul' => 'Laporan '.strtolower($labelStatus),
                'pesan' => "Laporan {$namaFas} {$kodeRuang} sekarang berstatus {$labelStatus}.",
                'dibaca' => false,
                'created_at' => $now,
            ]);

            return $laporan->fresh([
                'user',
                'fasilitas.ruangan.gedung',
                'fotoLaporan',
                'riwayatLaporan.user',
            ]);
        });

        return response()->json([
            'message' => 'Status laporan berhasil diperbarui.',
            'data' => LaporanController::formatLaporan($updated),
        ]);
    }
}
