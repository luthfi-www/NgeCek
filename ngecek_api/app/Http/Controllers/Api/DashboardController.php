<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Fasilitas;
use App\Models\Gedung;
use App\Models\LaporanKerusakan;
use App\Models\MataKuliah;
use App\Models\Ruangan;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index(): JsonResponse
    {
        $seringRusak = DB::table('laporan_kerusakan')
            ->join('fasilitas', 'laporan_kerusakan.fasilitas_id', '=', 'fasilitas.id')
            ->select('fasilitas.nama_fasilitas', DB::raw('COUNT(laporan_kerusakan.id) as jumlah'))
            ->groupBy('fasilitas.nama_fasilitas')
            ->orderByDesc('jumlah')
            ->limit(5)
            ->get()
            ->map(fn ($row) => [
                'nama_fasilitas' => $row->nama_fasilitas,
                'jumlah' => (int) $row->jumlah,
            ])
            ->values()
            ->all();

        return response()->json([
            'data' => [
                'total_gedung' => Gedung::count(),
                'total_ruangan' => Ruangan::count(),
                'total_fasilitas' => Fasilitas::count(),
                'total_mata_kuliah' => MataKuliah::count(),
                'total_laporan' => LaporanKerusakan::count(),
                'laporan_menunggu' => LaporanKerusakan::where('status', 'menunggu')->count(),
                'laporan_diproses' => LaporanKerusakan::whereIn('status', ['diverifikasi', 'diproses'])->count(),
                'laporan_selesai' => LaporanKerusakan::where('status', 'selesai')->count(),
                'fasilitas_sering_rusak' => $seringRusak,
            ],
        ]);
    }
}
