<?php

namespace Tests\Feature;

use App\Models\Gedung;
use App\Models\LaporanKerusakan;
use App\Models\Ruangan;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class SeederAndModelTest extends TestCase
{
    use RefreshDatabase;

    public function test_seeder_membuat_akun_demo_dan_data_kampus(): void
    {
        $this->seed(DatabaseSeeder::class);

        $mahasiswa = User::where('email', 'luthfi@email.com')->first();
        $admin = User::where('email', 'admin@email.com')->first();

        $this->assertNotNull($mahasiswa);
        $this->assertSame('mahasiswa', $mahasiswa->role);
        $this->assertSame('2200000000', $mahasiswa->nim);
        $this->assertTrue(Hash::check('password123', $mahasiswa->password));

        $this->assertNotNull($admin);
        $this->assertSame('admin', $admin->role);
        $this->assertTrue(Hash::check('admin123', $admin->password));

        $this->assertSame(4, Gedung::count());
        $this->assertSame(8, Ruangan::count());
        $this->assertSame(4, LaporanKerusakan::count());

        // Jalankan seeder kedua kali untuk memastikan idempoten
        $this->seed(DatabaseSeeder::class);
        $this->assertSame(4, Gedung::count());
        $this->assertSame(4, LaporanKerusakan::count());
    }
}
