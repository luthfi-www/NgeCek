# NgeCek API — Backend REST API (Laravel 13 + Sanctum)

Backend REST API untuk aplikasi **NgeCek (Campus Room & Facility Monitor)**.  
Menyediakan autentikasi berbasis token **Laravel Sanctum**, pemisahan peran (`mahasiswa` dan `admin`), perhitungan ketersediaan ruangan murni dari jadwal kuliah (`KetersediaanRuanganService`, tanpa fitur booking), serta pelaporan kerusakan fasilitas kampus beserta foto, riwayat status, dan notifikasi.

---

## Prasyarat

- **Laragon** dengan **PHP 8.3+**, **Composer**, dan **MySQL 8.x** menyala (`Start All` di Laragon)
- Database MySQL bernama `ngecek_api` (konfigurasi di `.env`, `APP_TIMEZONE=Asia/Jakarta`)

---

## Cara Menjalankan

Masuk ke folder `ngecek_api`:

```bash
cd ngecek_api

# 1. Jalankan migrasi tabel (tanpa menghapus data yang sudah ada)
php artisan migrate

# 2. Isi akun demo & data contoh kampus (idempoten, aman dijalankan ulang)
php artisan db:seed

# 3. Buat symlink folder public/storage untuk akses foto laporan
php artisan storage:link

# 4. Jalankan server pengembangan di http://127.0.0.1:8000
php artisan serve
```

> **Tip Laragon (jika `php` belum ada di PATH Windows):** gunakan terminal **Cmder bawaan Laragon**, atau panggil `C:\laragon\bin\php\php-8.3.33-Win32-vs16-x64\php.exe artisan ...`.

---

## Akun Demo (Seeder)

| Peran | Email | Kata Sandi | NIM |
|---|---|---|---|
| **Mahasiswa** | `luthfi@email.com` | `password123` | `2200000000` |
| **Admin** | `admin@email.com` | `admin123` | – |

---

## Koneksi dari Aplikasi Flutter (`ngecek_mobile`)

CORS sudah dikonfigurasi di `config/cors.php` untuk mengizinkan akses dari Flutter Web (Chrome) maupun perangkat mobile:

- **Chrome (Web):** otomatis mengarah ke `http://localhost:8000/api` (`USE_MOCK=false` sudah aktif secara default)
  ```bash
  cd ../ngecek_mobile
  flutter run -d chrome
  ```
- **Emulator Android:** otomatis mengarah ke `http://10.0.2.2:8000/api`
  ```bash
  cd ../ngecek_mobile
  flutter run
  ```
- **Perangkat Fisik (Wi-Fi yang sama):** jalankan Laravel dengan `php artisan serve --host=0.0.0.0 --port=8000`, lalu:
  ```bash
  flutter run --dart-define=API_BASE_URL=http://<IP-LAPTOP>:8000/api
  ```

---

## Pengujian Otomatis & Daftar Rute

Pengujian otomatis berjalan menggunakan database SQLite `:memory:` sehingga tidak mengganggu data di MySQL:

```bash
php artisan test
php artisan route:list --path=api
```
