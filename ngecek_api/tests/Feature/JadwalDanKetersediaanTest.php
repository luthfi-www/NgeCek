<?php

namespace Tests\Feature;

use App\Models\Gedung;
use App\Models\MataKuliah;
use App\Models\Ruangan;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class JadwalDanKetersediaanTest extends TestCase
{
    use RefreshDatabase;

    public function test_pencarian_ketersediaan_menangani_jadwal_reguler_berdekatan_dan_sedang_digunakan(): void
    {
        $this->seed(DatabaseSeeder::class);
        $mhs = User::where('email', 'luthfi@email.com')->firstOrFail();
        $token = $mhs->createToken('test')->plainTextToken;

        // Selasa 2026-11-24: A.202 punya jadwal 08:00-10:00, 10:00-12:00, dan 13:00-15:00
        // 1) Pada 10:00-12:00, A.202 bentrok sehingga tidak muncul, sedangkan A.201 muncul
        $pagi = $this->withToken($token)->getJson(
            '/api/ruangan/search?tanggal=2026-11-24&jam_mulai=10:00&jam_selesai=12:00'
        );
        $pagi->assertOk();
        $kodesPagi = collect($pagi->json('data'))->pluck('kode_ruangan')->all();
        $this->assertNotContains('A.202', $kodesPagi);
        $this->assertContains('A.201', $kodesPagi);

        // 2) Jadwal berdekatan 12:00-13:00 (tepat selesai 12:00 dan mulai lagi 13:00) TIDAK bentrok
        $siang = $this->withToken($token)->getJson(
            '/api/ruangan/search?tanggal=2026-11-24&jam_mulai=12:00&jam_selesai=13:00'
        );
        $siang->assertOk();
        $kodesSiang = collect($siang->json('data'))->pluck('kode_ruangan')->all();
        $this->assertContains('A.202', $kodesSiang);

        // 3) Detail ruangan A.202 pada pukul 10:30 berstatus sedang_digunakan
        $a202 = Ruangan::where('kode_ruangan', 'A.202')->firstOrFail();
        $detail = $this->withToken($token)->getJson(
            "/api/ruangan/{$a202->id}?tanggal=2026-11-24&jam=10:30"
        );
        $detail->assertOk()
            ->assertJsonPath('data.status_ketersediaan', 'sedang_digunakan');
    }

    public function test_jadwal_khusus_pembatalan_perubahan_dan_pengganti_mempengaruhi_ketersediaan(): void
    {
        $this->seed(DatabaseSeeder::class);
        $mhs = User::where('email', 'luthfi@email.com')->firstOrFail();
        $token = $mhs->createToken('test')->plainTextToken;

        // 1) Pembatalan: 2026-12-15 (Selasa) jadwal A.201 13:00-15:00 dibatalkan -> A.201 tersedia
        $batal = $this->withToken($token)->getJson(
            '/api/ruangan/search?tanggal=2026-12-15&jam_mulai=13:00&jam_selesai=15:00'
        );
        $this->assertContains('A.201', collect($batal->json('data'))->pluck('kode_ruangan')->all());

        // 2) Perubahan: 2026-12-14 (Senin) jadwal A.201 08:00-10:30 dipindah ke A.206 10:00-12:30
        $pagiSenin = $this->withToken($token)->getJson(
            '/api/ruangan/search?tanggal=2026-12-14&jam_mulai=08:00&jam_selesai=10:00'
        );
        $this->assertContains('A.201', collect($pagiSenin->json('data'))->pluck('kode_ruangan')->all());

        $siangSenin = $this->withToken($token)->getJson(
            '/api/ruangan/search?tanggal=2026-12-14&jam_mulai=10:00&jam_selesai=12:00'
        );
        $this->assertNotContains('A.206', collect($siangSenin->json('data'))->pluck('kode_ruangan')->all());

        // 3) Pengganti: 2026-12-18 (Jumat) kelas pengganti di B.105 13:00-15:30 -> B.105 tidak tersedia
        $jumat = $this->withToken($token)->getJson(
            '/api/ruangan/search?tanggal=2026-12-18&jam_mulai=13:00&jam_selesai=15:00'
        );
        $this->assertNotContains('B.105', collect($jumat->json('data'))->pluck('kode_ruangan')->all());
    }

    public function test_admin_ditolak_saat_input_jadwal_bentrok_atau_hapus_data_terpakai(): void
    {
        $this->seed(DatabaseSeeder::class);
        $admin = User::where('email', 'admin@email.com')->firstOrFail();
        $token = $admin->createToken('adm')->plainTextToken;

        $a202 = Ruangan::where('kode_ruangan', 'A.202')->firstOrFail();
        $mk = MataKuliah::firstOrFail();

        // Input jadwal reguler Selasa 09:30-11:00 di A.202 (bentrok dengan 08:00-10:00 & 10:00-12:00)
        $bentrok = $this->withToken($token)->postJson('/api/admin/jadwal-reguler', [
            'ruangan_id' => $a202->id,
            'mata_kuliah_id' => $mk->id,
            'nama_kelas' => 'Kelas Z',
            'dosen' => 'Dosen Uji',
            'hari' => 2,
            'jam_mulai' => '09:30',
            'jam_selesai' => '11:00',
            'tanggal_mulai' => '2026-08-01',
            'tanggal_selesai' => '2027-01-31',
            'aktif' => true,
        ]);
        $bentrok->assertStatus(422)
            ->assertJsonValidationErrors(['jam_mulai']);

        // Hapus Gedung A yang masih punya ruangan -> ditolak 409
        $gedungA = Gedung::where('nama_gedung', 'Gedung A')->firstOrFail();
        $this->withToken($token)
            ->deleteJson("/api/admin/gedung/{$gedungA->id}")
            ->assertStatus(409);
    }
}
