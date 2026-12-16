# Daftar Kebutuhan Endpoint REST API (`ngecek_api`)

Dokumen ini menjadi acuan sinkronisasi antara frontend Flutter (`ngecek_mobile`, implementasi `Api*Repository`) dan backend Laravel (`ngecek_api`).

- **Base URL (Emulator Android):** `http://10.0.2.2:8000/api`
- **Autentikasi:** Laravel Sanctum (`Authorization: Bearer <token>`)
- **Header standar:** `Accept: application/json`
- **Format pembungkus respons:** Semua `Api*Repository` mendukung respons langsung maupun terbungkus `{"data": ...}` (standar Laravel API Resource). Error validasi mengikuti format standar Laravel HTTP `422` (`{"message": "...", "errors": {"field": ["..."]}}`).

---

## 1. Autentikasi & Profil (`ApiAuthRepository`)

| Method | Endpoint | Auth | Body / Query | Respons yang Dibaca |
|---|---|---|---|---|
| `POST` | `/register` | Publik | `{ nama, email, nim, password, password_confirmation }` | `{ token, user: { id, nama, email, nim, role } }` (`role = "mahasiswa"`) |
| `POST` | `/login` | Publik | `{ email, password }` | `{ token, user: { id, nama, email, nim, role } }` (`role = "mahasiswa" \| "admin"`) |
| `POST` | `/logout` | Sanctum | – | `200 OK` |
| `GET` | `/me` | Sanctum | – | `{ id, nama, email, nim, role }` (atau di dalam `data` / `user`) |
| `PUT` | `/profile` | Sanctum | `{ nama, email }` *(NIM tidak boleh diubah)* | `{ id, nama, email, nim, role }` |
| `PUT` | `/profile/password` | Sanctum | `{ current_password, password, password_confirmation }` | `200 OK` |

---

## 2. Gedung, Ruangan, Fasilitas & Ketersediaan (`ApiRoomRepository`)

| Method | Endpoint | Auth | Query / Parameter | Respons yang Dibaca |
|---|---|---|---|---|
| `GET` | `/gedung` | Sanctum | – | Array `{ id, nama_gedung, lokasi }` |
| `GET` | `/ruangan` | Sanctum | – | Array `{ id, gedung_id, nama_gedung (atau gedung.nama_gedung), kode_ruangan, nama_ruangan, kapasitas, jenis_ruangan, kondisi }` |
| `GET` | `/ruangan/search` | Sanctum | `tanggal=YYYY-MM-DD`, `jam_mulai=HH:mm`, `jam_selesai=HH:mm`, opsional `gedung_id`, `kapasitas_min` | Array objek ruangan tersedia + `{ status_ketersediaan ("tersedia"\|"terjadwal"\|"sedang_digunakan"), label_status, catatan_kondisi, kondisi_perlu_perhatian, jadwal_berikutnya }` |
| `GET` | `/ruangan/{id}` | Sanctum | opsional `tanggal=YYYY-MM-DD` | Objek ruangan + `status_ketersediaan`, `label_status`, serta opsional array `fasilitas` & `jadwal` |
| `GET` | `/ruangan/{id}/jadwal` | Sanctum | `tanggal=YYYY-MM-DD` | Array `{ jam_mulai, jam_selesai, nama_mk, nama_kelas, dosen, jenis_khusus? }` |
| `GET` | `/fasilitas` | Sanctum | opsional `ruangan_id` | Array `{ id, ruangan_id, kode_ruangan, nama_gedung, nama_fasilitas, kondisi, keterangan }` |

---

## 3. Laporan Kerusakan Mahasiswa (`ApiReportRepository`)

| Method | Endpoint | Auth | Body / Query | Respons yang Dibaca |
|---|---|---|---|---|
| `GET` | `/laporan` | Sanctum | opsional `status` (`menunggu`\|`diverifikasi`\|`diproses`\|`selesai`\|`ditolak`) | Array laporan milik user login: `{ id, user_id, pelapor_nama, fasilitas_id, nama_fasilitas, kode_ruangan, nama_gedung, judul, deskripsi, status, created_at, foto_laporan: [{ path_foto }], riwayat_laporan: [{ id, status, catatan, oleh_nama, created_at }] }` |
| `POST` | `/laporan` | Sanctum | `multipart/form-data`: `fasilitas_id`, `judul`, `deskripsi`, `foto[]` (opsional, beberapa file gambar) | Objek `LaporanKerusakan` baru (status awal `menunggu` + catatan awal di `riwayat_laporan`) |
| `GET` | `/laporan/{id}` | Sanctum | – | Objek `LaporanKerusakan` lengkap |
| `GET` | `/laporan/{id}/riwayat` | Sanctum | – | Array `{ id, status, catatan, oleh_nama (atau user.nama), created_at }` |

*Catatan foto:* `path_foto` boleh berupa URL penuh maupun path relatif storage Laravel (mis. `laporan/abc.jpg`), karena frontend otomatis mengubahnya ke `http://10.0.2.2:8000/storage/...` melalui `ApiConstants.resolveStorageUrl`.

---

## 4. Notifikasi (`ApiNotificationRepository`)

| Method | Endpoint | Auth | Body / Query | Respons yang Dibaca |
|---|---|---|---|---|
| `GET` | `/notifikasi` | Sanctum | – | Array `{ id, user_id, judul, pesan, dibaca, created_at }` |
| `PATCH` | `/notifikasi/{id}/read` | Sanctum | – | `200 OK` |
| `PATCH` | `/notifikasi/read-all` | Sanctum | *(Opsional — bila belum tersedia di backend, frontend otomatis melakukan fallback ke `/notifikasi/{id}/read` satu per satu)* | `200 OK` |

---

## 5. Endpoint Khusus Admin (Middleware `role:admin`)

### 5.1 Statistik Dashboard (`ApiAdminDashboardRepository`)
- `GET /dashboard`
  - Respons yang dibaca:
    ```json
    {
      "total_gedung": 4,
      "total_ruangan": 36,
      "total_fasilitas": 148,
      "total_mata_kuliah": 24,
      "total_laporan": 23,
      "laporan_menunggu": 5,
      "laporan_diproses": 3,
      "laporan_selesai": 15,
      "fasilitas_sering_rusak": [
        { "nama_fasilitas": "Proyektor", "jumlah": 8 }
      ]
    }
    ```

### 5.2 CRUD Master Data (`ApiAdminDataRepository`)
- **Gedung:** `POST /admin/gedung`, `PUT /admin/gedung/{id}`, `DELETE /admin/gedung/{id}` — body `{ nama_gedung, lokasi }`
- **Ruangan:** `POST /admin/ruangan`, `PUT /admin/ruangan/{id}`, `DELETE /admin/ruangan/{id}` — body `{ gedung_id, kode_ruangan, nama_ruangan, kapasitas, jenis_ruangan, kondisi }`
- **Fasilitas:** `POST /admin/fasilitas`, `PUT /admin/fasilitas/{id}`, `DELETE /admin/fasilitas/{id}` — body `{ ruangan_id, nama_fasilitas, kondisi, keterangan }`
- **Mata Kuliah:** `GET /admin/mata-kuliah`, `POST /admin/mata-kuliah`, `PUT /admin/mata-kuliah/{id}`, `DELETE /admin/mata-kuliah/{id}` — body `{ kode_mk, nama_mk }`
- *Catatan hapus:* bila `restrictOnDelete` menolak penghapusan, kembalikan HTTP `409` atau `422` dengan `{"message": "..."}` berbahasa Indonesia.

### 5.3 Jadwal Reguler & Jadwal Khusus (`ApiAdminScheduleRepository`)
- **Jadwal Reguler:**
  - `GET /admin/jadwal-reguler` *(fallback ke `GET /jadwal?tipe=reguler`)*
  - `POST /admin/jadwal-reguler`, `PUT /admin/jadwal-reguler/{id}`, `DELETE /admin/jadwal-reguler/{id}`
  - Body: `{ ruangan_id, mata_kuliah_id, nama_kelas, dosen, hari (1..7), jam_mulai ("HH:mm"), jam_selesai ("HH:mm"), tanggal_mulai ("YYYY-MM-DD"), tanggal_selesai ("YYYY-MM-DD"), aktif (bool) }`
- **Jadwal Khusus:**
  - `GET /admin/jadwal-khusus` *(fallback ke `GET /jadwal?tipe=khusus`)*
  - `POST /admin/jadwal-khusus`, `PUT /admin/jadwal-khusus/{id}`, `DELETE /admin/jadwal-khusus/{id}`
  - Body: `{ jenis ("pengganti"\|"perubahan"\|"pembatalan"), jadwal_reguler_id?, ruangan_id?, mata_kuliah_id?, nama_kelas?, dosen?, tanggal ("YYYY-MM-DD"), jam_mulai?, jam_selesai?, keterangan? }`

### 5.4 Kelola Laporan Masuk (`ApiAdminReportRepository`)
- `GET /admin/laporan` (opsional query `?status=...`) — seluruh laporan mahasiswa beserta relasi fasilitas, ruangan, gedung, pelapor, foto, dan riwayat.
- `PATCH /admin/laporan/{id}/status` — body `{ status, catatan }` (wajib dicatat ke `riwayat_laporan` dan membuat `notifikasi` untuk pelapor dalam satu transaksi database).
