/// Daftar konstanta path rute untuk seluruh aplikasi.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/masuk';
  static const register = '/daftar';

  // Mahasiswa
  static const home = '/beranda';
  static const search = '/cari';
  static const searchResults = '/cari/hasil';
  static String roomDetail(int id) => '/cari/ruangan/$id';

  static const reports = '/laporan';
  static const createReport = '/laporan/baru';

  static const profile = '/profil';
  static const editProfile = '/profil/ubah';
  static const changePassword = '/profil/sandi';
  static const notifications = '/profil/notifikasi';

  // Admin
  static const adminDashboard = '/admin/dashboard';
  static const adminData = '/admin/data';

  static const adminGedung = '/admin/data/gedung';
  static const adminGedungCreate = '/admin/data/gedung/tambah';
  static String adminGedungEdit(int id) => '/admin/data/gedung/$id/ubah';

  static const adminRuangan = '/admin/data/ruangan';
  static const adminRuanganCreate = '/admin/data/ruangan/tambah';
  static String adminRuanganEdit(int id) => '/admin/data/ruangan/$id/ubah';

  static const adminFasilitas = '/admin/data/fasilitas';
  static const adminFasilitasCreate = '/admin/data/fasilitas/tambah';
  static String adminFasilitasEdit(int id) => '/admin/data/fasilitas/$id/ubah';

  static const adminMataKuliah = '/admin/data/mata-kuliah';
  static const adminMataKuliahCreate = '/admin/data/mata-kuliah/tambah';
  static String adminMataKuliahEdit(int id) =>
      '/admin/data/mata-kuliah/$id/ubah';

  static const adminJadwalReguler = '/admin/jadwal';
  static const adminJadwalRegulerCreate = '/admin/jadwal/reguler/tambah';
  static String adminJadwalRegulerEdit(int id) =>
      '/admin/jadwal/reguler/$id/ubah';

  static const adminJadwalKhusus = '/admin/jadwal/khusus';
  static const adminJadwalKhususCreate = '/admin/jadwal/khusus/tambah';
  static String adminJadwalKhususEdit(int id) =>
      '/admin/jadwal/khusus/$id/ubah';

  static const adminLaporan = '/admin/laporan';
  static String adminLaporanDetail(int id) => '/admin/laporan/$id';
}
