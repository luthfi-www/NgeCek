<?php

namespace Tests\Feature;

use App\Models\Fasilitas;
use App\Models\Notifikasi;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class LaporanDanNotifikasiTest extends TestCase
{
    use RefreshDatabase;

    public function test_alur_lengkap_laporan_kerusakan_upload_foto_ubah_status_dan_notifikasi(): void
    {
        Storage::fake('public');
        $this->seed(DatabaseSeeder::class);

        $luthfi = User::where('email', 'luthfi@email.com')->firstOrFail();
        $citra = User::where('email', 'citra@email.com')->firstOrFail();
        $admin = User::where('email', 'admin@email.com')->firstOrFail();

        $mhsToken = $luthfi->createToken('mhs')->plainTextToken;
        $otherToken = $citra->createToken('citra')->plainTextToken;
        $adminToken = $admin->createToken('adm')->plainTextToken;

        $fasilitas = Fasilitas::firstOrFail();

        // 1) Mahasiswa membuat laporan baru + upload foto (pakai create() agar tidak bergantung ekstensi GD)
        $createRes = $this->withToken($mhsToken)->post('/api/laporan', [
            'fasilitas_id' => $fasilitas->id,
            'judul' => 'Kabel HDMI putus',
            'deskripsi' => 'Kabel konektor proyektor terkelupas dan tidak tampil.',
            'foto' => [
                UploadedFile::fake()->create('bukti.jpg', 120, 'image/jpeg'),
            ],
        ], ['Accept' => 'application/json']);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.status', 'menunggu')
            ->assertJsonCount(1, 'data.foto_laporan')
            ->assertJsonCount(1, 'data.riwayat_laporan');

        $laporanId = (int) $createRes->json('data.id');
        $fotoPath = $createRes->json('data.foto_laporan.0.path_foto');
        Storage::disk('public')->assertExists($fotoPath);

        // 2) Mahasiswa lain tidak boleh melihat detail laporan milik Luthfi
        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken)
            ->getJson("/api/laporan/{$laporanId}")
            ->assertStatus(403);

        // 3) Admin mengubah status laporan + catatan -> tercatat di riwayat & membuat notifikasi ke Luthfi
        $this->app['auth']->forgetGuards();
        $notifBefore = Notifikasi::where('user_id', $luthfi->id)->count();

        $patchRes = $this->withToken($adminToken)->patchJson(
            "/api/admin/laporan/{$laporanId}/status",
            [
                'status' => 'diproses',
                'catatan' => 'Kabel pengganti sedang dipasang teknisi.',
            ]
        );

        $patchRes->assertOk()
            ->assertJsonPath('data.status', 'diproses')
            ->assertJsonCount(2, 'data.riwayat_laporan');

        $this->assertSame($notifBefore + 1, Notifikasi::where('user_id', $luthfi->id)->count());

        // 4) Mahasiswa menandai semua notifikasi sebagai dibaca
        $this->app['auth']->forgetGuards();
        $this->withToken($mhsToken)
            ->patchJson('/api/notifikasi/read-all')
            ->assertOk();

        $this->assertSame(
            0,
            Notifikasi::where('user_id', $luthfi->id)->where('dibaca', false)->count()
        );
    }
}
