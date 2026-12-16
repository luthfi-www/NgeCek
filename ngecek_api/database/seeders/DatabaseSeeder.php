<?php

namespace Database\Seeders;

use App\Models\Fasilitas;
use App\Models\Gedung;
use App\Models\JadwalKhusus;
use App\Models\JadwalReguler;
use App\Models\LaporanKerusakan;
use App\Models\MataKuliah;
use App\Models\Notifikasi;
use App\Models\RiwayatLaporan;
use App\Models\Ruangan;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // 1. Akun demo sesuai README Flutter
        $luthfi = User::updateOrCreate(
            ['email' => 'luthfi@email.com'],
            [
                'nama' => 'Luthfi',
                'password' => Hash::make('password123'),
                'nim' => '2200000000',
                'role' => 'mahasiswa',
            ]
        );

        $admin = User::updateOrCreate(
            ['email' => 'admin@email.com'],
            [
                'nama' => 'Admin',
                'password' => Hash::make('admin123'),
                'nim' => null,
                'role' => 'admin',
            ]
        );

        $citra = User::updateOrCreate(
            ['email' => 'citra@email.com'],
            [
                'nama' => 'Citra',
                'password' => Hash::make('password123'),
                'nim' => '2200000001',
                'role' => 'mahasiswa',
            ]
        );

        // 2. Gedung
        $gedungA = Gedung::updateOrCreate(
            ['nama_gedung' => 'Gedung A'],
            ['lokasi' => 'Kampus Ketintang, Sayap Utara']
        );
        $gedungB = Gedung::updateOrCreate(
            ['nama_gedung' => 'Gedung B'],
            ['lokasi' => 'Kampus Ketintang, Sayap Selatan']
        );
        $gedungC = Gedung::updateOrCreate(
            ['nama_gedung' => 'Gedung C'],
            ['lokasi' => 'Kampus Ketintang, Laboratorium Terpadu']
        );
        $gedungD = Gedung::updateOrCreate(
            ['nama_gedung' => 'Gedung D'],
            ['lokasi' => 'Kampus Ketintang, Gedung Kuliah Bersama']
        );

        // 3. Ruangan
        $a201 = Ruangan::updateOrCreate(
            ['gedung_id' => $gedungA->id, 'kode_ruangan' => 'A.201'],
            ['nama_ruangan' => 'Ruang Kelas A.201', 'kapasitas' => 40, 'jenis_ruangan' => 'Ruang kelas', 'kondisi' => 'baik']
        );
        $a202 = Ruangan::updateOrCreate(
            ['gedung_id' => $gedungA->id, 'kode_ruangan' => 'A.202'],
            ['nama_ruangan' => 'Ruang Kelas A.202', 'kapasitas' => 40, 'jenis_ruangan' => 'Ruang kelas', 'kondisi' => 'baik']
        );
        $a203 = Ruangan::updateOrCreate(
            ['gedung_id' => $gedungA->id, 'kode_ruangan' => 'A.203'],
            ['nama_ruangan' => 'Ruang Kelas A.203', 'kapasitas' => 36, 'jenis_ruangan' => 'Ruang kelas', 'kondisi' => 'baik']
        );
        $a206 = Ruangan::updateOrCreate(
            ['gedung_id' => $gedungA->id, 'kode_ruangan' => 'A.206'],
            ['nama_ruangan' => 'Laboratorium Komputer A.206', 'kapasitas' => 32, 'jenis_ruangan' => 'Laboratorium', 'kondisi' => 'perbaikan']
        );
        $a208 = Ruangan::updateOrCreate(
            ['gedung_id' => $gedungA->id, 'kode_ruangan' => 'A.208'],
            ['nama_ruangan' => 'Ruang Kelas A.208', 'kapasitas' => 30, 'jenis_ruangan' => 'Ruang kelas', 'kondisi' => 'baik']
        );
        $b105 = Ruangan::updateOrCreate(
            ['gedung_id' => $gedungB->id, 'kode_ruangan' => 'B.105'],
            ['nama_ruangan' => 'Ruang Kelas B.105', 'kapasitas' => 30, 'jenis_ruangan' => 'Ruang kelas', 'kondisi' => 'rusak']
        );
        Ruangan::updateOrCreate(
            ['gedung_id' => $gedungC->id, 'kode_ruangan' => 'C.101'],
            ['nama_ruangan' => 'Lab Sistem Informasi C.101', 'kapasitas' => 35, 'jenis_ruangan' => 'Laboratorium', 'kondisi' => 'baik']
        );
        Ruangan::updateOrCreate(
            ['gedung_id' => $gedungD->id, 'kode_ruangan' => 'D.301'],
            ['nama_ruangan' => 'Aula Utama D.301', 'kapasitas' => 120, 'jenis_ruangan' => 'Aula', 'kondisi' => 'baik']
        );

        // 4. Fasilitas
        $proyektorA202 = Fasilitas::updateOrCreate(
            ['ruangan_id' => $a202->id, 'nama_fasilitas' => 'Proyektor'],
            ['kondisi' => 'baik', 'keterangan' => null]
        );
        Fasilitas::updateOrCreate(
            ['ruangan_id' => $a202->id, 'nama_fasilitas' => 'AC'],
            ['kondisi' => 'perbaikan', 'keterangan' => 'Sedang dicek teknisi']
        );
        Fasilitas::updateOrCreate(
            ['ruangan_id' => $a202->id, 'nama_fasilitas' => 'Papan tulis'],
            ['kondisi' => 'baik', 'keterangan' => null]
        );
        Fasilitas::updateOrCreate(
            ['ruangan_id' => $a201->id, 'nama_fasilitas' => 'Proyektor'],
            ['kondisi' => 'baik', 'keterangan' => null]
        );
        Fasilitas::updateOrCreate(
            ['ruangan_id' => $a201->id, 'nama_fasilitas' => 'AC'],
            ['kondisi' => 'baik', 'keterangan' => null]
        );
        $stopkontakA203 = Fasilitas::updateOrCreate(
            ['ruangan_id' => $a203->id, 'nama_fasilitas' => 'Stopkontak'],
            ['kondisi' => 'baik', 'keterangan' => null]
        );
        $acA206 = Fasilitas::updateOrCreate(
            ['ruangan_id' => $a206->id, 'nama_fasilitas' => 'AC'],
            ['kondisi' => 'perbaikan', 'keterangan' => 'AC kurang dingin']
        );
        Fasilitas::updateOrCreate(
            ['ruangan_id' => $a208->id, 'nama_fasilitas' => 'AC'],
            ['kondisi' => 'perbaikan', 'keterangan' => 'AC dalam perbaikan']
        );
        $kursiB105 = Fasilitas::updateOrCreate(
            ['ruangan_id' => $b105->id, 'nama_fasilitas' => 'Kursi'],
            ['kondisi' => 'baik', 'keterangan' => null]
        );
        Fasilitas::updateOrCreate(
            ['ruangan_id' => $b105->id, 'nama_fasilitas' => 'Stopkontak'],
            ['kondisi' => 'rusak', 'keterangan' => 'Colokan listrik longgar']
        );

        // 5. Mata Kuliah
        $mkMobile = MataKuliah::updateOrCreate(['kode_mk' => 'SI201'], ['nama_mk' => 'Pemrograman Mobile']);
        $mkBasisData = MataKuliah::updateOrCreate(['kode_mk' => 'SI202'], ['nama_mk' => 'Basis Data']);
        $mkWeb = MataKuliah::updateOrCreate(['kode_mk' => 'SI203'], ['nama_mk' => 'Pemrograman Web']);
        $mkJarkom = MataKuliah::updateOrCreate(['kode_mk' => 'SI204'], ['nama_mk' => 'Jaringan Komputer']);
        $mkRpl = MataKuliah::updateOrCreate(['kode_mk' => 'SI205'], ['nama_mk' => 'Rekayasa Perangkat Lunak']);

        // 6. Jadwal Reguler (semester berjalan)
        $semMulai = '2026-08-01';
        $semSelesai = '2027-01-31';

        $jrSeninMobile = JadwalReguler::updateOrCreate(
            ['ruangan_id' => $a201->id, 'hari' => 1, 'jam_mulai' => '08:00:00'],
            [
                'mata_kuliah_id' => $mkMobile->id,
                'nama_kelas' => 'Kelas A',
                'dosen' => 'Dr. Rina Wulandari',
                'jam_selesai' => '10:30:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => true,
            ]
        );

        JadwalReguler::updateOrCreate(
            ['ruangan_id' => $a202->id, 'hari' => 2, 'jam_mulai' => '08:00:00'],
            [
                'mata_kuliah_id' => $mkBasisData->id,
                'nama_kelas' => 'Kelas A',
                'dosen' => 'Budi Santoso, M.Kom.',
                'jam_selesai' => '10:00:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => true,
            ]
        );

        JadwalReguler::updateOrCreate(
            ['ruangan_id' => $a202->id, 'hari' => 2, 'jam_mulai' => '10:00:00'],
            [
                'mata_kuliah_id' => $mkWeb->id,
                'nama_kelas' => 'Kelas A',
                'dosen' => 'Siti Rahmawati, M.T.',
                'jam_selesai' => '12:00:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => true,
            ]
        );

        JadwalReguler::updateOrCreate(
            ['ruangan_id' => $a202->id, 'hari' => 2, 'jam_mulai' => '13:00:00'],
            [
                'mata_kuliah_id' => $mkJarkom->id,
                'nama_kelas' => 'Kelas B',
                'dosen' => 'Ir. Hendra Gunawan',
                'jam_selesai' => '15:00:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => true,
            ]
        );

        $jrSelasaBdA201 = JadwalReguler::updateOrCreate(
            ['ruangan_id' => $a201->id, 'hari' => 2, 'jam_mulai' => '13:00:00'],
            [
                'mata_kuliah_id' => $mkBasisData->id,
                'nama_kelas' => 'Kelas B',
                'dosen' => 'Budi Santoso, M.Kom.',
                'jam_selesai' => '15:00:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => true,
            ]
        );

        JadwalReguler::updateOrCreate(
            ['ruangan_id' => $a206->id, 'hari' => 2, 'jam_mulai' => '13:00:00'],
            [
                'mata_kuliah_id' => $mkWeb->id,
                'nama_kelas' => 'Kelas B',
                'dosen' => 'Siti Rahmawati, M.T.',
                'jam_selesai' => '15:00:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => true,
            ]
        );

        JadwalReguler::updateOrCreate(
            ['ruangan_id' => $b105->id, 'hari' => 2, 'jam_mulai' => '13:00:00'],
            [
                'mata_kuliah_id' => $mkRpl->id,
                'nama_kelas' => 'Kelas A',
                'dosen' => 'Dr. Rina Wulandari',
                'jam_selesai' => '15:00:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => true,
            ]
        );

        JadwalReguler::updateOrCreate(
            ['ruangan_id' => $b105->id, 'hari' => 3, 'jam_mulai' => '13:00:00'],
            [
                'mata_kuliah_id' => $mkJarkom->id,
                'nama_kelas' => 'Kelas A',
                'dosen' => 'Ir. Hendra Gunawan',
                'jam_selesai' => '15:30:00',
                'tanggal_mulai' => $semMulai,
                'tanggal_selesai' => $semSelesai,
                'aktif' => false,
            ]
        );

        // 7. Jadwal Khusus
        JadwalKhusus::updateOrCreate(
            ['jadwal_reguler_id' => $jrSeninMobile->id, 'tanggal' => '2026-12-14'],
            [
                'ruangan_id' => $a206->id,
                'mata_kuliah_id' => $mkMobile->id,
                'nama_kelas' => 'Kelas A',
                'dosen' => 'Dr. Rina Wulandari',
                'jenis' => 'perubahan',
                'jam_mulai' => '10:00:00',
                'jam_selesai' => '12:30:00',
                'keterangan' => 'Pindah ke A.206',
            ]
        );

        JadwalKhusus::updateOrCreate(
            ['jadwal_reguler_id' => $jrSelasaBdA201->id, 'tanggal' => '2026-12-15'],
            [
                'ruangan_id' => null,
                'mata_kuliah_id' => $mkBasisData->id,
                'nama_kelas' => 'Kelas B',
                'dosen' => 'Budi Santoso, M.Kom.',
                'jenis' => 'pembatalan',
                'jam_mulai' => null,
                'jam_selesai' => null,
                'keterangan' => 'Dosen berhalangan hadir',
            ]
        );

        JadwalKhusus::updateOrCreate(
            ['ruangan_id' => $b105->id, 'tanggal' => '2026-12-18', 'jenis' => 'pengganti'],
            [
                'jadwal_reguler_id' => null,
                'mata_kuliah_id' => $mkJarkom->id,
                'nama_kelas' => 'Kelas A',
                'dosen' => 'Ir. Hendra Gunawan',
                'jam_mulai' => '13:00:00',
                'jam_selesai' => '15:30:00',
                'keterangan' => 'Kelas pengganti',
            ]
        );

        // 8. Contoh Laporan Kerusakan + Riwayat + Notifikasi (hanya jika belum ada agar tidak terduplikasi)
        if (LaporanKerusakan::count() === 0) {
            $lap1 = LaporanKerusakan::create([
                'user_id' => $luthfi->id,
                'fasilitas_id' => $proyektorA202->id,
                'judul' => 'Proyektor tidak menyala',
                'deskripsi' => 'Proyektor tidak menyala saat dicoba beberapa kali. Lampu indikator berkedip merah.',
                'status' => 'diproses',
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap1->id,
                'user_id' => $luthfi->id,
                'status' => 'menunggu',
                'catatan' => 'Laporan terkirim.',
                'created_at' => now()->subDays(2),
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap1->id,
                'user_id' => $admin->id,
                'status' => 'diverifikasi',
                'catatan' => 'Kerusakan dikonfirmasi admin.',
                'created_at' => now()->subDay(),
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap1->id,
                'user_id' => $admin->id,
                'status' => 'diproses',
                'catatan' => 'Teknisi dijadwalkan hari ini.',
                'created_at' => now()->subHours(2),
            ]);

            $lap2 = LaporanKerusakan::create([
                'user_id' => $luthfi->id,
                'fasilitas_id' => $kursiB105->id,
                'judul' => 'Kursi patah',
                'deskripsi' => 'Sandaran kursi baris kedua patah sehingga membahayakan.',
                'status' => 'selesai',
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap2->id,
                'user_id' => $luthfi->id,
                'status' => 'menunggu',
                'catatan' => 'Laporan terkirim.',
                'created_at' => now()->subDays(6),
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap2->id,
                'user_id' => $admin->id,
                'status' => 'selesai',
                'catatan' => 'Kursi sudah diganti unit baru.',
                'created_at' => now()->subDays(3),
            ]);

            $lap3 = LaporanKerusakan::create([
                'user_id' => $luthfi->id,
                'fasilitas_id' => $stopkontakA203->id,
                'judul' => 'Colokan listrik longgar',
                'deskripsi' => 'Stopkontak di dekat meja dosen longgar.',
                'status' => 'menunggu',
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap3->id,
                'user_id' => $luthfi->id,
                'status' => 'menunggu',
                'catatan' => 'Laporan terkirim.',
                'created_at' => now()->subDays(8),
            ]);

            $lap4 = LaporanKerusakan::create([
                'user_id' => $citra->id,
                'fasilitas_id' => $acA206->id,
                'judul' => 'AC tidak dingin',
                'deskripsi' => 'AC menyala tetapi udara panas saat praktikum.',
                'status' => 'diverifikasi',
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap4->id,
                'user_id' => $citra->id,
                'status' => 'menunggu',
                'catatan' => 'Laporan terkirim.',
                'created_at' => now()->subDay(),
            ]);
            RiwayatLaporan::create([
                'laporan_id' => $lap4->id,
                'user_id' => $admin->id,
                'status' => 'diverifikasi',
                'catatan' => 'Sudah dicek petugas gedung.',
                'created_at' => now()->subHours(12),
            ]);

            Notifikasi::create([
                'user_id' => $luthfi->id,
                'judul' => 'Laporan sedang diproses',
                'pesan' => 'Laporan proyektor A.202 sekarang berstatus Diproses.',
                'dibaca' => false,
                'created_at' => now()->subHours(2),
            ]);
            Notifikasi::create([
                'user_id' => $luthfi->id,
                'judul' => 'Laporan selesai',
                'pesan' => 'Laporan kursi patah di B.105 sudah selesai ditangani.',
                'dibaca' => true,
                'created_at' => now()->subDays(3),
            ]);
        }
    }
}
