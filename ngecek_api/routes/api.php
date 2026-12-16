<?php

use App\Http\Controllers\Api\Admin\AdminLaporanController;
use App\Http\Controllers\Api\Admin\JadwalController;
use App\Http\Controllers\Api\Admin\MasterDataController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\LaporanController;
use App\Http\Controllers\Api\NotifikasiController;
use App\Http\Controllers\Api\RoomController;
use Illuminate\Support\Facades\Route;

// Autentikasi publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Endpoint terautentikasi (Mahasiswa & Admin)
Route::middleware('auth:sanctum')->group(function (): void {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::put('/profile', [AuthController::class, 'updateProfile']);
    Route::put('/profile/password', [AuthController::class, 'changePassword']);

    Route::get('/dashboard', [DashboardController::class, 'index']);

    Route::get('/gedung', [RoomController::class, 'gedungList']);
    Route::get('/ruangan/search', [RoomController::class, 'search']);
    Route::get('/ruangan', [RoomController::class, 'ruanganList']);
    Route::get('/ruangan/{id}', [RoomController::class, 'show'])->whereNumber('id');
    Route::get('/ruangan/{id}/jadwal', [RoomController::class, 'jadwal'])->whereNumber('id');
    Route::get('/fasilitas', [RoomController::class, 'fasilitasList']);
    Route::get('/jadwal', [RoomController::class, 'jadwalUmum']);

    Route::get('/laporan', [LaporanController::class, 'index']);
    Route::post('/laporan', [LaporanController::class, 'store']);
    Route::get('/laporan/{id}', [LaporanController::class, 'show'])->whereNumber('id');
    Route::get('/laporan/{id}/riwayat', [LaporanController::class, 'riwayat'])->whereNumber('id');

    Route::get('/notifikasi', [NotifikasiController::class, 'index']);
    Route::patch('/notifikasi/read-all', [NotifikasiController::class, 'markAllAsRead']);
    Route::patch('/notifikasi/{id}/read', [NotifikasiController::class, 'markAsRead'])->whereNumber('id');

    // Endpoint khusus Admin
    Route::middleware('role:admin')->prefix('admin')->group(function (): void {
        // CRUD Gedung
        Route::get('/gedung', [MasterDataController::class, 'gedungIndex']);
        Route::post('/gedung', [MasterDataController::class, 'gedungStore']);
        Route::put('/gedung/{id}', [MasterDataController::class, 'gedungUpdate'])->whereNumber('id');
        Route::delete('/gedung/{id}', [MasterDataController::class, 'gedungDestroy'])->whereNumber('id');

        // CRUD Ruangan
        Route::get('/ruangan', [MasterDataController::class, 'ruanganIndex']);
        Route::post('/ruangan', [MasterDataController::class, 'ruanganStore']);
        Route::put('/ruangan/{id}', [MasterDataController::class, 'ruanganUpdate'])->whereNumber('id');
        Route::delete('/ruangan/{id}', [MasterDataController::class, 'ruanganDestroy'])->whereNumber('id');

        // CRUD Fasilitas
        Route::get('/fasilitas', [MasterDataController::class, 'fasilitasIndex']);
        Route::post('/fasilitas', [MasterDataController::class, 'fasilitasStore']);
        Route::put('/fasilitas/{id}', [MasterDataController::class, 'fasilitasUpdate'])->whereNumber('id');
        Route::delete('/fasilitas/{id}', [MasterDataController::class, 'fasilitasDestroy'])->whereNumber('id');

        // CRUD Mata Kuliah
        Route::get('/mata-kuliah', [MasterDataController::class, 'mataKuliahIndex']);
        Route::post('/mata-kuliah', [MasterDataController::class, 'mataKuliahStore']);
        Route::put('/mata-kuliah/{id}', [MasterDataController::class, 'mataKuliahUpdate'])->whereNumber('id');
        Route::delete('/mata-kuliah/{id}', [MasterDataController::class, 'mataKuliahDestroy'])->whereNumber('id');

        // CRUD Jadwal Reguler & Jadwal Khusus
        Route::get('/jadwal-reguler', [JadwalController::class, 'regulerIndex']);
        Route::post('/jadwal-reguler', [JadwalController::class, 'regulerStore']);
        Route::put('/jadwal-reguler/{id}', [JadwalController::class, 'regulerUpdate'])->whereNumber('id');
        Route::delete('/jadwal-reguler/{id}', [JadwalController::class, 'regulerDestroy'])->whereNumber('id');

        Route::get('/jadwal-khusus', [JadwalController::class, 'khususIndex']);
        Route::post('/jadwal-khusus', [JadwalController::class, 'khususStore']);
        Route::put('/jadwal-khusus/{id}', [JadwalController::class, 'khususUpdate'])->whereNumber('id');
        Route::delete('/jadwal-khusus/{id}', [JadwalController::class, 'khususDestroy'])->whereNumber('id');

        // Kelola Laporan Masuk
        Route::get('/laporan', [AdminLaporanController::class, 'index']);
        Route::get('/laporan/{id}', [AdminLaporanController::class, 'show'])->whereNumber('id');
        Route::patch('/laporan/{id}/status', [AdminLaporanController::class, 'updateStatus'])->whereNumber('id');
    });
});
