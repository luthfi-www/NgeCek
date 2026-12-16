<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthAndRoleGuardTest extends TestCase
{
    use RefreshDatabase;

    public function test_registrasi_membuat_akun_mahasiswa_dan_mengembalikan_token(): void
    {
        $res = $this->postJson('/api/register', [
            'nama' => 'Budi Mahasiswa',
            'email' => 'budi@mhs.unesa.ac.id',
            'nim' => '22051214099',
            'password' => 'rahasia123',
            'password_confirmation' => 'rahasia123',
            'role' => 'admin', // harus diabaikan, tetap mahasiswa
        ]);

        $res->assertStatus(201)
            ->assertJsonStructure(['token', 'user' => ['id', 'nama', 'email', 'nim', 'role']])
            ->assertJsonPath('user.role', 'mahasiswa');

        $this->assertDatabaseHas('users', [
            'email' => 'budi@mhs.unesa.ac.id',
            'role' => 'mahasiswa',
        ]);
    }

    public function test_login_akun_demo_mahasiswa_dan_admin_mengembalikan_role_yang_benar(): void
    {
        $this->seed(DatabaseSeeder::class);

        $mhsLogin = $this->postJson('/api/login', [
            'email' => 'luthfi@email.com',
            'password' => 'password123',
        ]);
        $mhsLogin->assertOk()
            ->assertJsonPath('user.role', 'mahasiswa')
            ->assertJsonStructure(['token']);

        $adminLogin = $this->postJson('/api/login', [
            'email' => 'admin@email.com',
            'password' => 'admin123',
        ]);
        $adminLogin->assertOk()
            ->assertJsonPath('user.role', 'admin')
            ->assertJsonStructure(['token']);

        $wrong = $this->postJson('/api/login', [
            'email' => 'luthfi@email.com',
            'password' => 'salah',
        ]);
        $wrong->assertStatus(401)
            ->assertJsonPath('message', 'Email atau kata sandi salah.');
    }

    public function test_ubah_profil_menolak_perubahan_nim_dan_ubah_kata_sandi_minimal_8_karakter(): void
    {
        $this->seed(DatabaseSeeder::class);
        $mhs = User::where('email', 'luthfi@email.com')->firstOrFail();
        $token = $mhs->createToken('test')->plainTextToken;

        // Coba ubah NIM -> ditolak 422 Bahasa Indonesia
        $badNim = $this->withToken($token)->putJson('/api/profile', [
            'nama' => 'Luthfi Baru',
            'email' => 'luthfi@email.com',
            'nim' => '9999999999',
        ]);
        $badNim->assertStatus(422)
            ->assertJsonValidationErrors(['nim']);

        // Ubah nama saja berhasil
        $okProfile = $this->withToken($token)->putJson('/api/profile', [
            'nama' => 'Luthfi Pratama',
            'email' => 'luthfi@email.com',
        ]);
        $okProfile->assertOk()
            ->assertJsonPath('data.nama', 'Luthfi Pratama')
            ->assertJsonPath('data.nim', '2200000000');

        // Kata sandi baru < 8 karakter ditolak
        $shortPass = $this->withToken($token)->putJson('/api/profile/password', [
            'current_password' => 'password123',
            'password' => '1234567',
            'password_confirmation' => '1234567',
        ]);
        $shortPass->assertStatus(422)
            ->assertJsonValidationErrors(['password']);

        // Kata sandi valid berhasil
        $okPass = $this->withToken($token)->putJson('/api/profile/password', [
            'current_password' => 'password123',
            'password' => 'sandibaru123',
            'password_confirmation' => 'sandibaru123',
        ]);
        $okPass->assertOk();
    }

    public function test_role_guard_menolak_mahasiswa_mengakses_endpoint_admin(): void
    {
        $this->seed(DatabaseSeeder::class);

        $mhs = User::where('email', 'luthfi@email.com')->firstOrFail();
        $admin = User::where('email', 'admin@email.com')->firstOrFail();

        $mhsToken = $mhs->createToken('mhs')->plainTextToken;
        $adminToken = $admin->createToken('adm')->plainTextToken;

        // Mahasiswa ditolak 403 di endpoint admin
        $this->withToken($mhsToken)
            ->postJson('/api/admin/gedung', ['nama_gedung' => 'Gedung Z'])
            ->assertStatus(403);

        $this->withToken($mhsToken)
            ->getJson('/api/admin/laporan')
            ->assertStatus(403);

        // Admin diizinkan (reset cache guard pengujian sebelum berganti token user)
        $this->app['auth']->forgetGuards();
        $this->withToken($adminToken)
            ->postJson('/api/admin/gedung', [
                'nama_gedung' => 'Gedung E',
                'lokasi' => 'Kampus Lidah Wetan',
            ])
            ->assertStatus(201)
            ->assertJsonPath('data.nama_gedung', 'Gedung E');
    }
}
