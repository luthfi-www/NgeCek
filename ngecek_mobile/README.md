# NgeCek Mobile — Campus Room & Facility Monitor

**Tagline:** *"Cek Ruangan, Pantau Fasilitas!"*

Frontend Android (Flutter) untuk aplikasi **NgeCek** dengan dua peran dalam satu aplikasi (**Mahasiswa** dan **Admin**):
- **Mahasiswa:** cek ketersediaan ruangan berdasarkan tanggal/jam/gedung/kapasitas (murni dihitung dari jadwal kuliah tanpa fitur booking), lihat detail fasilitas & jadwal ruangan, kirim laporan kerusakan beserta foto, pantau riwayat status laporan, notifikasi, dan kelola profil.
- **Admin:** pantau statistik kampus, CRUD Gedung / Ruangan / Fasilitas / Mata Kuliah, kelola Jadwal Reguler & Jadwal Khusus, serta verifikasi dan perbarui status laporan kerusakan mahasiswa.

---

## Prasyarat Lingkungan

- **Flutter SDK:** Stable terbaru (diuji pada Flutter `3.50.x` / Dart `3.14.x`)
- **Windows Developer Mode:** aktifkan melalui `start ms-settings:developers` (diperlukan oleh plugin Flutter di Windows untuk membuat symlink)
- **Android Studio + Android SDK** untuk menjalankan di Emulator/perangkat Android

---

## Cara Menjalankan

Masuk ke folder `ngecek_mobile`:

```bash
cd ngecek_mobile
flutter pub get
```

### 1. Mode Terhubung ke Backend Laravel & MySQL (Default)

Secara bawaan aplikasi langsung terhubung ke API Laravel (`ngecek_api`) dan database MySQL (`USE_MOCK=false`):

1. Pastikan MySQL aktif dan jalankan server Laravel di folder `ngecek_api`:
   ```bash
   cd ../ngecek_api
   php artisan serve
   ```
2. Jalankan aplikasi Flutter di folder `ngecek_mobile`:
   ```bash
   # Web (Chrome) -> otomatis mengarah ke http://localhost:8000/api
   flutter run -d chrome

   # Emulator Android -> otomatis mengarah ke http://10.0.2.2:8000/api
   flutter run

   # Perangkat fisik Android (ganti dengan IP lokal laptop pada jaringan Wi-Fi yang sama)
   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
   ```

**Akun Seeder Database (`DatabaseSeeder`):**
- **Mahasiswa:** `luthfi@email.com` / `password123`
- **Admin:** `admin@email.com` / `admin123`

Daftar lengkap kontrak endpoint tersedia di [`docs/api-needed.md`](docs/api-needed.md).

### 2. Mode Data Dummy / Mock (Opsional — tanpa backend)

Jika ingin mencoba UI tanpa menyalakan MySQL/Laravel, aktifkan `USE_MOCK=true`:

```bash
flutter run -d chrome --dart-define=USE_MOCK=true
```

---

## Pemeriksaan Kualitas Kode & Pengujian

```bash
flutter analyze
flutter test
```

---

## Struktur Folder (`lib/`)

```text
lib/
├── main.dart                  # Entry point & inisialisasi locale id_ID
├── app.dart                   # MaterialApp.router + AppTheme
├── core/
│   ├── config/                # Saklar tunggal USE_MOCK (data_source.dart)
│   ├── constants/             # AppColors, AppSpacing/AppRadius, ApiConstants
│   ├── network/               # Dio + Bearer token interceptor + AppException (ID)
│   ├── router/                # GoRouter + guard login & pemisahan role
│   ├── storage/               # TokenStorage (flutter_secure_storage)
│   ├── theme/                 # AppTheme & AppTextStyles (Plus Jakarta Sans)
│   └── utils/                 # Formatter tanggal/jam Indonesia & Validators
├── shared/
│   ├── data/                  # Model domain & MockStore reaktif terpusat
│   └── widgets/               # AppHeader, PrimaryButton, StatusChip, AppTextField,
│                              # AppBottomNavBar, CrudListScaffold, CrudFormScaffold, dll.
└── features/
    ├── auth/                  # Masuk, Daftar Mahasiswa, AuthController
    ├── home/                  # Beranda Mahasiswa
    ├── search/                # Cari Ruangan & Hasil Pencarian
    ├── room/                  # Detail Ruangan, Fasilitas & Jadwal Harian
    ├── report/                # Lapor Kerusakan (+ foto) & Riwayat Laporan
    ├── notification/          # Notifikasi Mahasiswa
    ├── profile/               # Profil, Ubah Profil (NIM terkunci), Ubah Kata Sandi
    ├── admin_dashboard/       # Statistik Dashboard Admin
    ├── admin_data/            # Kelola Data + CRUD Gedung, Ruangan, Fasilitas, MK
    ├── admin_schedule/        # CRUD Jadwal Reguler & Jadwal Khusus
    └── admin_report/          # Laporan Masuk & Detail/Ubah Status Laporan
```
