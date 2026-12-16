# Catatan Sinkronisasi Kontrak API (`ngecek_api` ↔ `ngecek_mobile`)

Seluruh kontrak endpoint pada `ngecek_mobile/docs/api-needed.md` diimplementasikan **100% sesuai spesifikasi** tanpa mengubah path, method, maupun nama field JSON yang sudah digunakan oleh `Api*Repository` di Flutter.

## Tambahan Non-Breaking untuk Kemudahan Integrasi

1. **Resolusi Otomatis Base URL (`ngecek_mobile/lib/core/constants/api_constants.dart`)**
   - Web (Chrome): default `http://localhost:8000/api`
   - Emulator Android: default `http://10.0.2.2:8000/api`
   - Tetap dapat di-*override* menggunakan `--dart-define=API_BASE_URL=...`.

2. **CORS untuk Foto Laporan (`ngecek_api/config/cors.php`)**
   - Selain `api/*` dan `sanctum/csrf-cookie`, path `storage/*` ditambahkan pada `config/cors.php` agar komponen gambar Flutter Web (CanvasKit) di Chrome dapat memuat foto bukti kerusakan dari `http://localhost:8000/storage/laporan/...` tanpa diblokir kebijakan CORS browser.

3. **Endpoint Pembantu `GET /api/admin/{gedung,ruangan,fasilitas}` dan `GET /api/admin/laporan/{id}`**
   - Selain endpoint publik terautentikasi (`GET /api/gedung`, `GET /api/ruangan`, `GET /api/fasilitas`, `GET /api/laporan/{id}`), rute `GET` di bawah prefix `/api/admin/*` juga disediakan agar konsisten penuh dengan grup CRUD Admin.
