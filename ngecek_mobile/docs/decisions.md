# Catatan Keputusan Teknis Frontend (`ngecek_mobile`)

Dokumen ini mencatat keputusan teknis yang diambil saat membangun frontend Flutter agar tetap sederhana, konsisten dengan `design/html`, dan tidak melanggar batasan folder proyek.

1. **Lokasi folder `docs/` di dalam `ngecek_mobile/docs/`**
   - Sesuai aturan *"Kode Flutter ditulis di folder ngecek_mobile saja. Jangan mengubah isi folder design dan ngecek_api"*, seluruh dokumentasi teknis frontend (`decisions.md` dan `api-needed.md`) disimpan di `ngecek_mobile/docs/`.

2. **Migrasi ke `package:material_ui/material_ui.dart` (Flutter 3.47+)**
   - Pada Flutter SDK 3.50 / Dart 3.14 yang terpasang, `package:flutter/material.dart` sudah berstatus `@Deprecated` dan paket ekosistem (`go_router ^18.1.4`, `flutter_riverpod ^3.5.0`, `google_fonts ^9.0.0`) telah bermigrasi ke `package:material_ui/material_ui.dart`.
   - Seluruh widget menggunakan `package:material_ui/material_ui.dart` secara murni tanpa bridge warisan agar bebas dari peringatan *deprecated*.

3. **Layar Registrasi Mahasiswa (`/daftar`)**
   - Pada layar `1 — Masuk` terdapat tautan *"Belum punya akun? Daftar"*, dan spesifikasi sistem menyatakan registrasi publik membuat akun mahasiswa (`nama`, `email`, `nim`, `password`). Karena desain visual khusus layar Daftar tidak disertakan di `design/png`, layar `/daftar` dibuat dengan header biru berlingkaran dekoratif dan komponen form standar yang konsisten dengan layar lainnya.

4. **Navigasi Bawah (`StatefulShellRoute.indexedStack`)**
   - Di `design/html`, sub-halaman seperti Detail Ruangan, Lapor Kerusakan, Notifikasi, Ubah Profil, Ubah Kata Sandi, Daftar/Form CRUD Admin, dan Detail Laporan Admin tetap menampilkan bottom navigation bar dengan tab induknya menyala.
   - Rute disusun sebagai sub-rute di bawah cabang `StatefulShellBranch` masing-masing agar perilaku bottom navigation sesuai persis dengan desain HTML.

5. **Komponen CRUD Generik (`CrudListScaffold` & `CrudFormScaffold`)**
   - Sesuai instruksi untuk Gedung, Fasilitas, dan Mata Kuliah, dibangun widget generik `CrudListScaffold<T>`, `CrudEntityCard`, dan `CrudFormScaffold` di `lib/shared/widgets/crud_scaffolds.dart` sehingga seluruh modul CRUD memakai pola identik dengan Ruangan (`A3` & `A4`) tanpa duplikasi kode.

6. **Form Jadwal Khusus Dinamis (`A8`)**
   - Mengikuti aturan bisnis backend: saat jenis `Perubahan` atau `Pembatalan` dipilih, field `Jadwal reguler terkait` wajib diisi (mata kuliah, kelas, dan dosen disalin dari jadwal reguler); saat `Pembatalan` dipilih, input ruangan dan jam disembunyikan; saat `Pengganti` dipilih, `Jadwal reguler terkait` disembunyikan dan input mata kuliah, kelas, dosen, ruangan, serta jam ditampilkan dan diwajibkan.

7. **Satu Saklar Sumber Data (`MockRepository` vs `ApiRepository`)**
   - Pergantian antara data dummy (`MockStore`) dan REST API Laravel dikendalikan lewat satu provider `useMockDataProvider` (`lib/core/config/data_source.dart`) yang membaca `--dart-define=USE_MOCK=true|false` (default `true` selama backend belum selesai).
