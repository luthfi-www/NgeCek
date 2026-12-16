import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/app_exception.dart';
import '../../core/utils/formatters.dart';
import 'models.dart';

/// Penyimpanan dummy terpusat di memori agar seluruh fitur Mahasiswa & Admin
/// saling sinkron saat menggunakan `MockRepository`.
///
/// Mengimplementasikan aturan bisnis yang sama dengan backend:
/// - Ketersediaan dihitung murni dari jadwal reguler + jadwal khusus (tanpa booking).
/// - `restrictOnDelete` disimulasikan (menolak hapus data yang masih dirujuk).
/// - Validasi bentrok jadwal di ruangan yang sama.
/// - Perubahan status laporan mencatat `RiwayatLaporanItem` & membuat notifikasi.
class MockStore {
  MockStore() {
    _seed();
  }

  /// Waktu referensi default sesuai desain (Selasa, 24 Nov 2026 pukul 10:30).
  static final DateTime referenceDate = DateTime(2026, 11, 24);
  static const TimeOfDay referenceTime = TimeOfDay(hour: 10, minute: 30);

  final List<Gedung> gedungList = [];
  final List<Ruangan> ruanganList = [];
  final List<Fasilitas> fasilitasList = [];
  final List<MataKuliah> mataKuliahList = [];
  final List<JadwalReguler> jadwalRegulerList = [];
  final List<JadwalKhusus> jadwalKhususList = [];
  final List<LaporanKerusakan> laporanList = [];
  final List<NotifikasiItem> notifikasiList = [];

  int _nextGedungId = 10;
  int _nextRuanganId = 20;
  int _nextFasilitasId = 50;
  int _nextMkId = 20;
  int _nextJadwalRegulerId = 30;
  int _nextJadwalKhususId = 20;
  int _nextLaporanId = 20;
  int _nextRiwayatId = 50;
  int _nextNotifId = 30;

  void _seed() {
    gedungList.addAll(const [
      Gedung(
        id: 1,
        namaGedung: 'Gedung A',
        lokasi: 'Kampus Ketintang, Sayap Utara',
      ),
      Gedung(
        id: 2,
        namaGedung: 'Gedung B',
        lokasi: 'Kampus Ketintang, Sayap Selatan',
      ),
      Gedung(
        id: 3,
        namaGedung: 'Gedung C',
        lokasi: 'Kampus Ketintang, Laboratorium Terpadu',
      ),
      Gedung(
        id: 4,
        namaGedung: 'Gedung D',
        lokasi: 'Kampus Ketintang, Gedung Kuliah Bersama',
      ),
    ]);

    ruanganList.addAll(const [
      Ruangan(
        id: 1,
        gedungId: 1,
        namaGedung: 'Gedung A',
        kodeRuangan: 'A.201',
        namaRuangan: 'Ruang Kelas A.201',
        kapasitas: 40,
        jenisRuangan: 'Ruang kelas',
        kondisi: KondisiItem.baik,
      ),
      Ruangan(
        id: 2,
        gedungId: 1,
        namaGedung: 'Gedung A',
        kodeRuangan: 'A.202',
        namaRuangan: 'Ruang Kelas A.202',
        kapasitas: 40,
        jenisRuangan: 'Ruang kelas',
        kondisi: KondisiItem.baik,
      ),
      Ruangan(
        id: 3,
        gedungId: 1,
        namaGedung: 'Gedung A',
        kodeRuangan: 'A.203',
        namaRuangan: 'Ruang Kelas A.203',
        kapasitas: 36,
        jenisRuangan: 'Ruang kelas',
        kondisi: KondisiItem.baik,
      ),
      Ruangan(
        id: 4,
        gedungId: 1,
        namaGedung: 'Gedung A',
        kodeRuangan: 'A.206',
        namaRuangan: 'Laboratorium Komputer A.206',
        kapasitas: 32,
        jenisRuangan: 'Laboratorium',
        kondisi: KondisiItem.perbaikan,
      ),
      Ruangan(
        id: 5,
        gedungId: 1,
        namaGedung: 'Gedung A',
        kodeRuangan: 'A.208',
        namaRuangan: 'Ruang Kelas A.208',
        kapasitas: 30,
        jenisRuangan: 'Ruang kelas',
        kondisi: KondisiItem.baik,
      ),
      Ruangan(
        id: 6,
        gedungId: 2,
        namaGedung: 'Gedung B',
        kodeRuangan: 'B.105',
        namaRuangan: 'Ruang Kelas B.105',
        kapasitas: 30,
        jenisRuangan: 'Ruang kelas',
        kondisi: KondisiItem.rusak,
      ),
      Ruangan(
        id: 7,
        gedungId: 3,
        namaGedung: 'Gedung C',
        kodeRuangan: 'C.101',
        namaRuangan: 'Lab Sistem Informasi C.101',
        kapasitas: 35,
        jenisRuangan: 'Laboratorium',
        kondisi: KondisiItem.baik,
      ),
      Ruangan(
        id: 8,
        gedungId: 4,
        namaGedung: 'Gedung D',
        kodeRuangan: 'D.301',
        namaRuangan: 'Aula Utama D.301',
        kapasitas: 120,
        jenisRuangan: 'Aula',
        kondisi: KondisiItem.baik,
      ),
    ]);

    fasilitasList.addAll(const [
      Fasilitas(
        id: 1,
        ruanganId: 2,
        kodeRuangan: 'A.202',
        namaGedung: 'Gedung A',
        namaFasilitas: 'Proyektor',
        kondisi: KondisiItem.baik,
      ),
      Fasilitas(
        id: 2,
        ruanganId: 2,
        kodeRuangan: 'A.202',
        namaGedung: 'Gedung A',
        namaFasilitas: 'AC',
        kondisi: KondisiItem.perbaikan,
        keterangan: 'Sedang dicek teknisi',
      ),
      Fasilitas(
        id: 3,
        ruanganId: 2,
        kodeRuangan: 'A.202',
        namaGedung: 'Gedung A',
        namaFasilitas: 'Papan tulis',
        kondisi: KondisiItem.baik,
      ),
      Fasilitas(
        id: 4,
        ruanganId: 1,
        kodeRuangan: 'A.201',
        namaGedung: 'Gedung A',
        namaFasilitas: 'Proyektor',
        kondisi: KondisiItem.baik,
      ),
      Fasilitas(
        id: 5,
        ruanganId: 1,
        kodeRuangan: 'A.201',
        namaGedung: 'Gedung A',
        namaFasilitas: 'AC',
        kondisi: KondisiItem.baik,
      ),
      Fasilitas(
        id: 6,
        ruanganId: 3,
        kodeRuangan: 'A.203',
        namaGedung: 'Gedung A',
        namaFasilitas: 'Stopkontak',
        kondisi: KondisiItem.baik,
      ),
      Fasilitas(
        id: 7,
        ruanganId: 4,
        kodeRuangan: 'A.206',
        namaGedung: 'Gedung A',
        namaFasilitas: 'AC',
        kondisi: KondisiItem.perbaikan,
        keterangan: 'AC kurang dingin',
      ),
      Fasilitas(
        id: 8,
        ruanganId: 5,
        kodeRuangan: 'A.208',
        namaGedung: 'Gedung A',
        namaFasilitas: 'AC',
        kondisi: KondisiItem.perbaikan,
        keterangan: 'AC dalam perbaikan',
      ),
      Fasilitas(
        id: 9,
        ruanganId: 6,
        kodeRuangan: 'B.105',
        namaGedung: 'Gedung B',
        namaFasilitas: 'Kursi',
        kondisi: KondisiItem.baik,
      ),
      Fasilitas(
        id: 10,
        ruanganId: 6,
        kodeRuangan: 'B.105',
        namaGedung: 'Gedung B',
        namaFasilitas: 'Stopkontak',
        kondisi: KondisiItem.rusak,
        keterangan: 'Colokan listrik longgar',
      ),
    ]);

    mataKuliahList.addAll(const [
      MataKuliah(id: 1, kodeMk: 'SI201', namaMk: 'Pemrograman Mobile'),
      MataKuliah(id: 2, kodeMk: 'SI202', namaMk: 'Basis Data'),
      MataKuliah(id: 3, kodeMk: 'SI203', namaMk: 'Pemrograman Web'),
      MataKuliah(id: 4, kodeMk: 'SI204', namaMk: 'Jaringan Komputer'),
      MataKuliah(id: 5, kodeMk: 'SI205', namaMk: 'Rekayasa Perangkat Lunak'),
    ]);

    final semStart = DateTime(2026, 8, 1);
    final semEnd = DateTime(2027, 1, 31);

    jadwalRegulerList.addAll([
      // Senin (hari = 1)
      JadwalReguler(
        id: 1,
        ruanganId: 1,
        kodeRuangan: 'A.201',
        mataKuliahId: 1,
        namaMk: 'Pemrograman Mobile',
        namaKelas: 'Kelas A',
        dosen: 'Dr. Rina Wulandari',
        hari: 1,
        jamMulai: const TimeOfDay(hour: 8, minute: 0),
        jamSelesai: const TimeOfDay(hour: 10, minute: 30),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
      // Selasa (hari = 2) -> selaras dengan desain Beranda, Cari, Detail A.202
      JadwalReguler(
        id: 2,
        ruanganId: 2,
        kodeRuangan: 'A.202',
        mataKuliahId: 2,
        namaMk: 'Basis Data',
        namaKelas: 'Kelas A',
        dosen: 'Budi Santoso, M.Kom.',
        hari: 2,
        jamMulai: const TimeOfDay(hour: 8, minute: 0),
        jamSelesai: const TimeOfDay(hour: 10, minute: 0),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
      JadwalReguler(
        id: 3,
        ruanganId: 2,
        kodeRuangan: 'A.202',
        mataKuliahId: 3,
        namaMk: 'Pemrograman Web',
        namaKelas: 'Kelas A',
        dosen: 'Siti Rahmawati, M.T.',
        hari: 2,
        jamMulai: const TimeOfDay(hour: 10, minute: 0),
        jamSelesai: const TimeOfDay(hour: 12, minute: 0),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
      JadwalReguler(
        id: 4,
        ruanganId: 2,
        kodeRuangan: 'A.202',
        mataKuliahId: 4,
        namaMk: 'Jaringan Komputer',
        namaKelas: 'Kelas B',
        dosen: 'Ir. Hendra Gunawan',
        hari: 2,
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 0),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
      JadwalReguler(
        id: 5,
        ruanganId: 1,
        kodeRuangan: 'A.201',
        mataKuliahId: 2,
        namaMk: 'Basis Data',
        namaKelas: 'Kelas B',
        dosen: 'Budi Santoso, M.Kom.',
        hari: 2,
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 0),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
      JadwalReguler(
        id: 6,
        ruanganId: 4,
        kodeRuangan: 'A.206',
        mataKuliahId: 3,
        namaMk: 'Pemrograman Web',
        namaKelas: 'Kelas B',
        dosen: 'Siti Rahmawati, M.T.',
        hari: 2,
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 0),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
      JadwalReguler(
        id: 7,
        ruanganId: 6,
        kodeRuangan: 'B.105',
        mataKuliahId: 5,
        namaMk: 'Rekayasa Perangkat Lunak',
        namaKelas: 'Kelas A',
        dosen: 'Dr. Rina Wulandari',
        hari: 2,
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 0),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
      // Rabu (hari = 3, nonaktif sesuai desain A5)
      JadwalReguler(
        id: 8,
        ruanganId: 6,
        kodeRuangan: 'B.105',
        mataKuliahId: 4,
        namaMk: 'Jaringan Komputer',
        namaKelas: 'Kelas A',
        dosen: 'Ir. Hendra Gunawan',
        hari: 3,
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 30),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: false,
      ),
      // Jumat (hari = 5) agar pencarian hari Jumat juga kaya data
      JadwalReguler(
        id: 9,
        ruanganId: 2,
        kodeRuangan: 'A.202',
        mataKuliahId: 1,
        namaMk: 'Pemrograman Mobile',
        namaKelas: 'Kelas B',
        dosen: 'Dr. Rina Wulandari',
        hari: 5,
        jamMulai: const TimeOfDay(hour: 9, minute: 30),
        jamSelesai: const TimeOfDay(hour: 12, minute: 0),
        tanggalMulai: semStart,
        tanggalSelesai: semEnd,
        aktif: true,
      ),
    ]);

    jadwalKhususList.addAll([
      JadwalKhusus(
        id: 1,
        jadwalRegulerId: 1,
        ruanganId: 4,
        kodeRuangan: 'A.206',
        mataKuliahId: 1,
        namaMk: 'Pemrograman Mobile',
        namaKelas: 'Kelas A',
        dosen: 'Dr. Rina Wulandari',
        jenis: JenisJadwalKhusus.perubahan,
        tanggal: DateTime(2026, 12, 14),
        jamMulai: const TimeOfDay(hour: 10, minute: 0),
        jamSelesai: const TimeOfDay(hour: 12, minute: 30),
        keterangan: 'Pindah ke A.206',
      ),
      JadwalKhusus(
        id: 2,
        jadwalRegulerId: 5,
        mataKuliahId: 2,
        namaMk: 'Basis Data',
        namaKelas: 'Kelas B',
        dosen: 'Budi Santoso, M.Kom.',
        jenis: JenisJadwalKhusus.pembatalan,
        tanggal: DateTime(2026, 12, 15),
        keterangan: 'Dosen berhalangan hadir',
      ),
      JadwalKhusus(
        id: 3,
        ruanganId: 6,
        kodeRuangan: 'B.105',
        mataKuliahId: 4,
        namaMk: 'Jaringan Komputer',
        namaKelas: 'Kelas A',
        dosen: 'Ir. Hendra Gunawan',
        jenis: JenisJadwalKhusus.pengganti,
        tanggal: DateTime(2026, 12, 18),
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 15, minute: 30),
        keterangan: 'Kelas pengganti',
      ),
    ]);

    laporanList.addAll([
      LaporanKerusakan(
        id: 1,
        userId: 1,
        pelaporNama: 'Luthfi',
        fasilitasId: 1,
        namaFasilitas: 'Proyektor',
        kodeRuangan: 'A.202',
        namaGedung: 'Gedung A',
        judul: 'Proyektor tidak menyala',
        deskripsi:
            'Proyektor tidak menyala saat dicoba beberapa kali. Lampu indikator berkedip merah.',
        status: StatusLaporan.diproses,
        createdAt: DateTime(2026, 11, 23, 9, 12),
        fotoPaths: const ['mock://foto_1.jpg', 'mock://foto_2.jpg'],
        riwayat: [
          RiwayatLaporanItem(
            id: 1,
            status: StatusLaporan.menunggu,
            createdAt: DateTime(2026, 11, 23, 9, 12),
            olehNama: 'Luthfi',
            catatan: 'Laporan terkirim.',
          ),
          RiwayatLaporanItem(
            id: 2,
            status: StatusLaporan.diverifikasi,
            createdAt: DateTime(2026, 11, 23, 11, 40),
            olehNama: 'Admin',
            catatan: 'Kerusakan dikonfirmasi admin.',
          ),
          RiwayatLaporanItem(
            id: 3,
            status: StatusLaporan.diproses,
            createdAt: DateTime(2026, 11, 24, 8, 5),
            olehNama: 'Admin',
            catatan: 'Teknisi dijadwalkan hari ini.',
          ),
        ],
      ),
      LaporanKerusakan(
        id: 2,
        userId: 1,
        pelaporNama: 'Luthfi',
        fasilitasId: 9,
        namaFasilitas: 'Kursi',
        kodeRuangan: 'B.105',
        namaGedung: 'Gedung B',
        judul: 'Kursi patah',
        deskripsi: 'Sandaran kursi baris kedua patah sehingga membahayakan.',
        status: StatusLaporan.selesai,
        createdAt: DateTime(2026, 11, 18, 10, 15),
        fotoPaths: const ['mock://foto_3.jpg'],
        riwayat: [
          RiwayatLaporanItem(
            id: 4,
            status: StatusLaporan.menunggu,
            createdAt: DateTime(2026, 11, 18, 10, 15),
            olehNama: 'Luthfi',
            catatan: 'Laporan terkirim.',
          ),
          RiwayatLaporanItem(
            id: 5,
            status: StatusLaporan.selesai,
            createdAt: DateTime(2026, 11, 21, 14, 0),
            olehNama: 'Admin',
            catatan: 'Kursi sudah diganti unit baru.',
          ),
        ],
      ),
      LaporanKerusakan(
        id: 3,
        userId: 1,
        pelaporNama: 'Luthfi',
        fasilitasId: 6,
        namaFasilitas: 'Stopkontak',
        kodeRuangan: 'A.203',
        namaGedung: 'Gedung A',
        judul: 'Colokan listrik longgar',
        deskripsi: 'Stopkontak di dekat meja dosen longgar dan mengeluarkan percikan.',
        status: StatusLaporan.menunggu,
        createdAt: DateTime(2026, 11, 15, 13, 20),
        fotoPaths: const [],
        riwayat: [
          RiwayatLaporanItem(
            id: 6,
            status: StatusLaporan.menunggu,
            createdAt: DateTime(2026, 11, 15, 13, 20),
            olehNama: 'Luthfi',
            catatan: 'Laporan terkirim.',
          ),
        ],
      ),
      LaporanKerusakan(
        id: 4,
        userId: 3,
        pelaporNama: 'Citra',
        fasilitasId: 7,
        namaFasilitas: 'AC',
        kodeRuangan: 'A.206',
        namaGedung: 'Gedung A',
        judul: 'AC tidak dingin',
        deskripsi: 'AC menyala tetapi udara yang keluar panas saat praktikum.',
        status: StatusLaporan.diverifikasi,
        createdAt: DateTime(2026, 11, 26, 9, 0),
        fotoPaths: const ['mock://foto_4.jpg'],
        riwayat: [
          RiwayatLaporanItem(
            id: 7,
            status: StatusLaporan.menunggu,
            createdAt: DateTime(2026, 11, 26, 9, 0),
            olehNama: 'Citra',
            catatan: 'Laporan terkirim.',
          ),
          RiwayatLaporanItem(
            id: 8,
            status: StatusLaporan.diverifikasi,
            createdAt: DateTime(2026, 11, 26, 14, 30),
            olehNama: 'Admin',
            catatan: 'Sudah dicek petugas gedung.',
          ),
        ],
      ),
    ]);

    notifikasiList.addAll([
      NotifikasiItem(
        id: 1,
        userId: 1,
        judul: 'Laporan sedang diproses',
        pesan: 'Laporan proyektor A.202 sekarang berstatus Diproses.',
        dibaca: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotifikasiItem(
        id: 2,
        userId: 1,
        judul: 'Laporan diverifikasi',
        pesan: 'Admin sudah memverifikasi laporan proyektor A.202.',
        dibaca: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      ),
      NotifikasiItem(
        id: 3,
        userId: 1,
        judul: 'Laporan selesai',
        pesan: 'Laporan kursi patah di B.105 sudah selesai ditangani.',
        dibaca: true,
        createdAt: DateTime(2026, 11, 21, 14, 0),
      ),
      NotifikasiItem(
        id: 4,
        userId: 1,
        judul: 'Laporan terkirim',
        pesan: 'Laporan colokan listrik A.203 berhasil dikirim ke admin.',
        dibaca: true,
        createdAt: DateTime(2026, 11, 15, 13, 20),
      ),
    ]);
  }

  // ===========================================================================
  // LOGIKA INTI KETERSEDIAAN RUANGAN (tanpa booking, murni dari jadwal)
  // ===========================================================================

  /// Dua rentang waktu [aStart..aEnd) dan [bStart..bEnd) bertabrakan
  /// jika dan hanya jika aStart < bEnd DAN aEnd > bStart.
  static bool isOverlapping(
    TimeOfDay aStart,
    TimeOfDay aEnd,
    TimeOfDay bStart,
    TimeOfDay bEnd,
  ) {
    return aStart.minutes < bEnd.minutes && aEnd.minutes > bStart.minutes;
  }

  /// Menghitung daftar slot jadwal efektif untuk [ruanganId] pada [tanggal].
  List<SlotJadwalRuangan> effectiveSchedulesForRoom(
    int ruanganId,
    DateTime tanggal,
  ) {
    final day = tanggal.dateOnly;
    final specialOnDay = jadwalKhususList
        .where((jk) => jk.tanggal.isSameDay(day))
        .toList();

    // ID jadwal reguler yang dibatalkan atau diubah pada tanggal tersebut.
    final overriddenRegularIds = specialOnDay
        .where(
          (jk) =>
              jk.jenis == JenisJadwalKhusus.pembatalan ||
              jk.jenis == JenisJadwalKhusus.perubahan,
        )
        .map((jk) => jk.jadwalRegulerId)
        .whereType<int>()
        .toSet();

    final slots = <SlotJadwalRuangan>[];

    // 1. Jadwal reguler aktif yang berlaku pada tanggal tersebut dan tidak ditimpa.
    for (final jr in jadwalRegulerList) {
      if (!jr.aktif) continue;
      if (jr.ruanganId != ruanganId) continue;
      if (jr.hari != day.weekday) continue;
      if (day.isBefore(jr.tanggalMulai.dateOnly) ||
          day.isAfter(jr.tanggalSelesai.dateOnly)) {
        continue;
      }
      if (overriddenRegularIds.contains(jr.id)) continue;

      slots.add(
        SlotJadwalRuangan(
          jamMulai: jr.jamMulai,
          jamSelesai: jr.jamSelesai,
          namaMk: jr.namaMk,
          namaKelas: jr.namaKelas,
          dosen: jr.dosen,
        ),
      );
    }

    // 2. Tambahkan jadwal khusus perubahan (yang menargetkan ruangan ini) & pengganti.
    for (final jk in specialOnDay) {
      if (jk.jenis == JenisJadwalKhusus.pembatalan) continue;
      final targetRoomId =
          jk.ruanganId ??
          jadwalRegulerList
              .where((r) => r.id == jk.jadwalRegulerId)
              .firstOrNull
              ?.ruanganId;
      if (targetRoomId != ruanganId) continue;
      if (jk.jamMulai == null || jk.jamSelesai == null) continue;

      slots.add(
        SlotJadwalRuangan(
          jamMulai: jk.jamMulai!,
          jamSelesai: jk.jamSelesai!,
          namaMk: jk.namaMk,
          namaKelas: jk.namaKelas,
          dosen: jk.dosen,
          jenisKhusus: jk.jenis,
        ),
      );
    }

    slots.sort((a, b) => a.jamMulai.minutes.compareTo(b.jamMulai.minutes));
    return slots;
  }

  /// Ringkasan kondisi fasilitas di ruangan (mis. "AC dalam perbaikan").
  (String label, bool perluPerhatian) _ringkasanKondisi(Ruangan r) {
    if (r.kondisi == KondisiItem.rusak) {
      return ('Ruangan rusak', true);
    }
    final bermasalah = fasilitasList
        .where((f) => f.ruanganId == r.id && f.kondisi != KondisiItem.baik)
        .firstOrNull;
    if (bermasalah != null) {
      final statusText = bermasalah.kondisi == KondisiItem.perbaikan
          ? 'dalam perbaikan'
          : 'rusak';
      return ('${bermasalah.namaFasilitas} $statusText', true);
    }
    if (r.kondisi == KondisiItem.perbaikan) {
      return ('Dalam perbaikan', true);
    }
    return ('Kondisi baik', false);
  }

  /// Pencarian ruangan tersedia pada [tanggal] & rentang [jamMulai]..[jamSelesai].
  List<RuanganKetersediaan> searchAvailableRooms({
    required DateTime tanggal,
    required TimeOfDay jamMulai,
    required TimeOfDay jamSelesai,
    int? gedungId,
    int? kapasitasMin,
  }) {
    final results = <RuanganKetersediaan>[];

    for (final r in ruanganList) {
      if (gedungId != null && r.gedungId != gedungId) continue;
      if (kapasitasMin != null && r.kapasitas < kapasitasMin) continue;

      final slots = effectiveSchedulesForRoom(r.id, tanggal);
      final bentrok = slots.any(
        (s) => isOverlapping(s.jamMulai, s.jamSelesai, jamMulai, jamSelesai),
      );
      if (bentrok) continue;

      final nextSlot = slots
          .where((s) => s.jamMulai.minutes >= jamSelesai.minutes)
          .firstOrNull;

      // Bila ruangan berstatus perbaikan/laboratorium dan ada jadwal dekat setelahnya,
      // tampilkan "Terjadwal HH.mm" selaras dengan desain.
      final bool nearUpcoming =
          nextSlot != null &&
          (nextSlot.jamMulai.minutes - jamSelesai.minutes <= 60 &&
              (r.jenisRuangan == 'Laboratorium' || r.gedungId == 2));

      final status = nearUpcoming
          ? StatusKetersediaan.terjadwal
          : StatusKetersediaan.tersedia;
      final labelStatus = nearUpcoming
          ? 'Terjadwal ${Fmt.time(nextSlot.jamMulai)}'
          : 'Tersedia';

      final (catatanKondisi, perhatian) = _ringkasanKondisi(r);
      final nextText = nextSlot != null
          ? 'Berikutnya ${Fmt.time(nextSlot.jamMulai)} · ${nextSlot.namaMk}'
          : 'Tidak ada jadwal lagi';

      results.add(
        RuanganKetersediaan(
          ruangan: r,
          status: status,
          labelStatus: labelStatus,
          catatanKondisi: catatanKondisi,
          kondisiPerluPerhatian: perhatian,
          jadwalBerikutnyaText: nextText,
        ),
      );
    }

    return results;
  }

  /// Evaluasi status ruangan pada satu titik waktu (untuk Beranda & Detail Ruangan).
  RuanganKetersediaan evaluateRoomAt(
    Ruangan r, {
    DateTime? tanggal,
    TimeOfDay? jam,
  }) {
    final date = tanggal ?? referenceDate;
    final time = jam ?? referenceTime;
    final slots = effectiveSchedulesForRoom(r.id, date);

    final ongoing = slots
        .where(
          (s) =>
              s.jamMulai.minutes <= time.minutes &&
              s.jamSelesai.minutes > time.minutes,
        )
        .firstOrNull;

    final nextSlot = slots
        .where((s) => s.jamMulai.minutes > time.minutes)
        .firstOrNull;

    final (catatanKondisi, perhatian) = _ringkasanKondisi(r);

    if (ongoing != null) {
      return RuanganKetersediaan(
        ruangan: r,
        status: StatusKetersediaan.sedangDigunakan,
        labelStatus: 'Sedang digunakan',
        catatanKondisi: catatanKondisi,
        kondisiPerluPerhatian: perhatian,
        jadwalBerikutnyaText: nextSlot != null
            ? 'Berikutnya ${Fmt.time(nextSlot.jamMulai)} · ${nextSlot.namaMk}'
            : 'Tidak ada jadwal lagi',
      );
    }

    if (nextSlot != null && r.gedungId != 1) {
      return RuanganKetersediaan(
        ruangan: r,
        status: StatusKetersediaan.terjadwal,
        labelStatus: 'Terjadwal ${Fmt.time(nextSlot.jamMulai)}',
        catatanKondisi: catatanKondisi,
        kondisiPerluPerhatian: perhatian,
        jadwalBerikutnyaText:
            'Berikutnya ${Fmt.time(nextSlot.jamMulai)} · ${nextSlot.namaMk}',
      );
    }

    return RuanganKetersediaan(
      ruangan: r,
      status: StatusKetersediaan.tersedia,
      labelStatus: 'Tersedia',
      catatanKondisi: catatanKondisi,
      kondisiPerluPerhatian: perhatian,
      jadwalBerikutnyaText: nextSlot != null
          ? 'Berikutnya ${Fmt.time(nextSlot.jamMulai)} · ${nextSlot.namaMk}'
          : 'Tidak ada jadwal lagi',
    );
  }

  DetailRuanganData roomDetail(
    int ruanganId, {
    DateTime? tanggal,
    TimeOfDay? jam,
  }) {
    final room = ruanganList.where((r) => r.id == ruanganId).firstOrNull;
    if (room == null) {
      throw const AppException('Ruangan tidak ditemukan.', statusCode: 404);
    }
    final date = tanggal ?? referenceDate;
    final time = jam ?? referenceTime;
    return DetailRuanganData(
      ketersediaan: evaluateRoomAt(room, tanggal: date, jam: time),
      fasilitas: fasilitasList.where((f) => f.ruanganId == room.id).toList(),
      jadwalHariIni: effectiveSchedulesForRoom(room.id, date),
      referensiJam: time,
    );
  }

  // ===========================================================================
  // LAPORAN & NOTIFIKASI
  // ===========================================================================

  LaporanKerusakan createLaporan({
    required int userId,
    required String pelaporNama,
    required int fasilitasId,
    required String judul,
    required String deskripsi,
    required List<String> fotoPaths,
  }) {
    final fas = fasilitasList.where((f) => f.id == fasilitasId).firstOrNull;
    if (fas == null) {
      throw const AppException('Fasilitas tidak ditemukan.', statusCode: 404);
    }
    final now = DateTime.now();
    final id = _nextLaporanId++;
    final laporan = LaporanKerusakan(
      id: id,
      userId: userId,
      pelaporNama: pelaporNama,
      fasilitasId: fas.id,
      namaFasilitas: fas.namaFasilitas,
      kodeRuangan: fas.kodeRuangan,
      namaGedung: fas.namaGedung,
      judul: judul.trim(),
      deskripsi: deskripsi.trim(),
      status: StatusLaporan.menunggu,
      createdAt: now,
      fotoPaths: List.unmodifiable(fotoPaths),
      riwayat: [
        RiwayatLaporanItem(
          id: _nextRiwayatId++,
          status: StatusLaporan.menunggu,
          createdAt: now,
          olehNama: pelaporNama,
          catatan: 'Laporan terkirim.',
        ),
      ],
    );
    laporanList.insert(0, laporan);

    notifikasiList.insert(
      0,
      NotifikasiItem(
        id: _nextNotifId++,
        userId: userId,
        judul: 'Laporan terkirim',
        pesan:
            'Laporan ${fas.namaFasilitas.toLowerCase()} ${fas.kodeRuangan} berhasil dikirim ke admin.',
        dibaca: false,
        createdAt: now,
      ),
    );
    return laporan;
  }

  LaporanKerusakan updateStatusLaporan({
    required int laporanId,
    required StatusLaporan status,
    required String adminNama,
    String? catatan,
  }) {
    final idx = laporanList.indexWhere((l) => l.id == laporanId);
    if (idx < 0) {
      throw const AppException('Laporan tidak ditemukan.', statusCode: 404);
    }
    final old = laporanList[idx];
    final now = DateTime.now();
    final updatedRiwayat = [
      ...old.riwayat,
      RiwayatLaporanItem(
        id: _nextRiwayatId++,
        status: status,
        createdAt: now,
        olehNama: adminNama,
        catatan: (catatan != null && catatan.trim().isNotEmpty)
            ? catatan.trim()
            : 'Status diubah menjadi ${status.label}.',
      ),
    ];
    final updated = LaporanKerusakan(
      id: old.id,
      userId: old.userId,
      pelaporNama: old.pelaporNama,
      fasilitasId: old.fasilitasId,
      namaFasilitas: old.namaFasilitas,
      kodeRuangan: old.kodeRuangan,
      namaGedung: old.namaGedung,
      judul: old.judul,
      deskripsi: old.deskripsi,
      status: status,
      createdAt: old.createdAt,
      fotoPaths: old.fotoPaths,
      riwayat: updatedRiwayat,
    );
    laporanList[idx] = updated;

    notifikasiList.insert(
      0,
      NotifikasiItem(
        id: _nextNotifId++,
        userId: old.userId,
        judul: 'Laporan ${status.label.toLowerCase()}',
        pesan:
            'Laporan ${old.namaFasilitas.toLowerCase()} ${old.kodeRuangan} sekarang berstatus ${status.label}.',
        dibaca: false,
        createdAt: now,
      ),
    );
    return updated;
  }

  // ===========================================================================
  // ADMIN CRUD & VALIDASI BISNIS
  // ===========================================================================

  AdminDashboardStats computeStats() {
    final counts = <String, int>{};
    for (final l in laporanList) {
      counts[l.namaFasilitas] = (counts[l.namaFasilitas] ?? 0) + 1;
    }
    // Tambahkan baseline historis agar grafik sesuai proporsi desain namun tetap reaktif
    counts['Proyektor'] = (counts['Proyektor'] ?? 0) + 7;
    counts['AC'] = (counts['AC'] ?? 0) + 5;
    counts['Kursi'] = (counts['Kursi'] ?? 0) + 3;

    final top = counts.entries
        .map((e) => FasilitasRusakStat(namaFasilitas: e.key, jumlah: e.value))
        .toList()
      ..sort((a, b) => b.jumlah.compareTo(a.jumlah));

    return AdminDashboardStats(
      totalGedung: gedungList.length,
      totalRuangan: ruanganList.length,
      totalFasilitas: fasilitasList.length,
      totalMataKuliah: mataKuliahList.length,
      totalLaporan: laporanList.length,
      laporanMenunggu: laporanList
          .where((l) => l.status == StatusLaporan.menunggu)
          .length,
      laporanDiproses: laporanList
          .where(
            (l) =>
                l.status == StatusLaporan.diproses ||
                l.status == StatusLaporan.diverifikasi,
          )
          .length,
      laporanSelesai: laporanList
          .where((l) => l.status == StatusLaporan.selesai)
          .length,
      fasilitasSeringRusak: top.take(4).toList(),
    );
  }

  Gedung saveGedung({
    int? id,
    required String namaGedung,
    String? lokasi,
  }) {
    final item = Gedung(
      id: id ?? _nextGedungId++,
      namaGedung: namaGedung.trim(),
      lokasi: lokasi?.trim().isEmpty == true ? null : lokasi?.trim(),
    );
    if (id == null) {
      gedungList.add(item);
    } else {
      final idx = gedungList.indexWhere((g) => g.id == id);
      if (idx >= 0) gedungList[idx] = item;
    }
    return item;
  }

  void deleteGedung(int id) {
    if (ruanganList.any((r) => r.gedungId == id)) {
      throw const AppException(
        'Gedung tidak bisa dihapus karena masih memiliki data ruangan.',
        statusCode: 409,
      );
    }
    gedungList.removeWhere((g) => g.id == id);
  }

  Ruangan saveRuangan({
    int? id,
    required int gedungId,
    required String kodeRuangan,
    required String namaRuangan,
    required int kapasitas,
    required String jenisRuangan,
    required KondisiItem kondisi,
  }) {
    final gedung = gedungList.where((g) => g.id == gedungId).firstOrNull;
    if (gedung == null) {
      throw const AppException('Gedung tidak ditemukan.', statusCode: 404);
    }
    final duplicate = ruanganList.any(
      (r) =>
          r.id != id &&
          r.gedungId == gedungId &&
          r.kodeRuangan.toLowerCase() == kodeRuangan.trim().toLowerCase(),
    );
    if (duplicate) {
      throw const AppException(
        'Kode ruangan sudah terdaftar pada gedung tersebut.',
        statusCode: 422,
      );
    }
    final item = Ruangan(
      id: id ?? _nextRuanganId++,
      gedungId: gedungId,
      namaGedung: gedung.namaGedung,
      kodeRuangan: kodeRuangan.trim(),
      namaRuangan: namaRuangan.trim(),
      kapasitas: kapasitas,
      jenisRuangan: jenisRuangan.trim(),
      kondisi: kondisi,
    );
    if (id == null) {
      ruanganList.add(item);
    } else {
      final idx = ruanganList.indexWhere((r) => r.id == id);
      if (idx >= 0) ruanganList[idx] = item;
    }
    return item;
  }

  void deleteRuangan(int id) {
    if (fasilitasList.any((f) => f.ruanganId == id) ||
        jadwalRegulerList.any((j) => j.ruanganId == id) ||
        jadwalKhususList.any((j) => j.ruanganId == id)) {
      throw const AppException(
        'Ruangan tidak bisa dihapus karena masih memiliki fasilitas atau jadwal.',
        statusCode: 409,
      );
    }
    ruanganList.removeWhere((r) => r.id == id);
  }

  Fasilitas saveFasilitas({
    int? id,
    required int ruanganId,
    required String namaFasilitas,
    required KondisiItem kondisi,
    String? keterangan,
  }) {
    final room = ruanganList.where((r) => r.id == ruanganId).firstOrNull;
    if (room == null) {
      throw const AppException('Ruangan tidak ditemukan.', statusCode: 404);
    }
    final item = Fasilitas(
      id: id ?? _nextFasilitasId++,
      ruanganId: room.id,
      kodeRuangan: room.kodeRuangan,
      namaGedung: room.namaGedung,
      namaFasilitas: namaFasilitas.trim(),
      kondisi: kondisi,
      keterangan: keterangan?.trim().isEmpty == true ? null : keterangan?.trim(),
    );
    if (id == null) {
      fasilitasList.add(item);
    } else {
      final idx = fasilitasList.indexWhere((f) => f.id == id);
      if (idx >= 0) fasilitasList[idx] = item;
    }
    return item;
  }

  void deleteFasilitas(int id) {
    if (laporanList.any((l) => l.fasilitasId == id)) {
      throw const AppException(
        'Fasilitas tidak bisa dihapus karena sudah pernah dilaporkan.',
        statusCode: 409,
      );
    }
    fasilitasList.removeWhere((f) => f.id == id);
  }

  MataKuliah saveMataKuliah({
    int? id,
    required String kodeMk,
    required String namaMk,
  }) {
    final duplicate = mataKuliahList.any(
      (m) => m.id != id && m.kodeMk.toLowerCase() == kodeMk.trim().toLowerCase(),
    );
    if (duplicate) {
      throw const AppException(
        'Kode mata kuliah sudah digunakan.',
        statusCode: 422,
      );
    }
    final item = MataKuliah(
      id: id ?? _nextMkId++,
      kodeMk: kodeMk.trim(),
      namaMk: namaMk.trim(),
    );
    if (id == null) {
      mataKuliahList.add(item);
    } else {
      final idx = mataKuliahList.indexWhere((m) => m.id == id);
      if (idx >= 0) mataKuliahList[idx] = item;
    }
    return item;
  }

  void deleteMataKuliah(int id) {
    if (jadwalRegulerList.any((j) => j.mataKuliahId == id) ||
        jadwalKhususList.any((j) => j.mataKuliahId == id)) {
      throw const AppException(
        'Mata kuliah tidak bisa dihapus karena masih dipakai di jadwal.',
        statusCode: 409,
      );
    }
    mataKuliahList.removeWhere((m) => m.id == id);
  }

  JadwalReguler saveJadwalReguler({
    int? id,
    required int ruanganId,
    required int mataKuliahId,
    required String namaKelas,
    required String dosen,
    required int hari,
    required TimeOfDay jamMulai,
    required TimeOfDay jamSelesai,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    required bool aktif,
  }) {
    if (jamSelesai.minutes <= jamMulai.minutes) {
      throw const AppException(
        'Jam selesai harus lebih besar dari jam mulai.',
        statusCode: 422,
      );
    }
    if (tanggalSelesai.dateOnly.isBefore(tanggalMulai.dateOnly)) {
      throw const AppException(
        'Tanggal selesai tidak boleh sebelum tanggal mulai.',
        statusCode: 422,
      );
    }
    final room = ruanganList.where((r) => r.id == ruanganId).firstOrNull;
    final mk = mataKuliahList.where((m) => m.id == mataKuliahId).firstOrNull;
    if (room == null || mk == null) {
      throw const AppException('Ruangan atau mata kuliah tidak valid.');
    }

    if (aktif) {
      final conflict = jadwalRegulerList.any((other) {
        if (other.id == id || !other.aktif) return false;
        if (other.ruanganId != ruanganId || other.hari != hari) return false;
        final dateOverlap = !tanggalMulai.dateOnly.isAfter(
              other.tanggalSelesai.dateOnly,
            ) &&
            !tanggalSelesai.dateOnly.isBefore(other.tanggalMulai.dateOnly);
        if (!dateOverlap) return false;
        return isOverlapping(
          jamMulai,
          jamSelesai,
          other.jamMulai,
          other.jamSelesai,
        );
      });
      if (conflict) {
        throw const AppException(
          'Jadwal bertabrakan dengan jadwal reguler lain di ruangan yang sama.',
          statusCode: 422,
        );
      }
    }

    final item = JadwalReguler(
      id: id ?? _nextJadwalRegulerId++,
      ruanganId: room.id,
      kodeRuangan: room.kodeRuangan,
      mataKuliahId: mk.id,
      namaMk: mk.namaMk,
      namaKelas: namaKelas.trim(),
      dosen: dosen.trim(),
      hari: hari,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      tanggalMulai: tanggalMulai.dateOnly,
      tanggalSelesai: tanggalSelesai.dateOnly,
      aktif: aktif,
    );
    if (id == null) {
      jadwalRegulerList.insert(0, item);
    } else {
      final idx = jadwalRegulerList.indexWhere((j) => j.id == id);
      if (idx >= 0) jadwalRegulerList[idx] = item;
    }
    return item;
  }

  void deleteJadwalReguler(int id) {
    if (jadwalKhususList.any((jk) => jk.jadwalRegulerId == id)) {
      throw const AppException(
        'Jadwal reguler tidak bisa dihapus karena dirujuk jadwal khusus.',
        statusCode: 409,
      );
    }
    jadwalRegulerList.removeWhere((j) => j.id == id);
  }

  JadwalKhusus saveJadwalKhusus({
    int? id,
    required JenisJadwalKhusus jenis,
    int? jadwalRegulerId,
    int? ruanganId,
    int? mataKuliahId,
    String? namaKelas,
    String? dosen,
    required DateTime tanggal,
    TimeOfDay? jamMulai,
    TimeOfDay? jamSelesai,
    String? keterangan,
  }) {
    late final int resolvedMkId;
    late final String resolvedNamaMk;
    late final String resolvedKelas;
    late final String resolvedDosen;
    int? resolvedRuanganId = ruanganId;
    String? resolvedKodeRuangan;

    if (jenis == JenisJadwalKhusus.pembatalan ||
        jenis == JenisJadwalKhusus.perubahan) {
      final reg = jadwalRegulerList
          .where((r) => r.id == jadwalRegulerId)
          .firstOrNull;
      if (reg == null) {
        throw const AppException(
          'Jadwal reguler terkait wajib dipilih.',
          statusCode: 422,
        );
      }
      resolvedMkId = reg.mataKuliahId;
      resolvedNamaMk = reg.namaMk;
      resolvedKelas = reg.namaKelas;
      resolvedDosen = reg.dosen;
      if (jenis == JenisJadwalKhusus.perubahan) {
        resolvedRuanganId ??= reg.ruanganId;
        if (jamMulai == null || jamSelesai == null) {
          throw const AppException(
            'Jam mulai dan jam selesai wajib diisi untuk perubahan jadwal.',
            statusCode: 422,
          );
        }
      } else {
        resolvedRuanganId = null;
        jamMulai = null;
        jamSelesai = null;
      }
    } else {
      // Pengganti: jadwal_reguler_id kosong, ruangan & jam wajib
      jadwalRegulerId = null;
      if (resolvedRuanganId == null || jamMulai == null || jamSelesai == null) {
        throw const AppException(
          'Ruangan dan jam wajib diisi untuk kelas pengganti.',
          statusCode: 422,
        );
      }
      final mk = mataKuliahList
          .where((m) => m.id == mataKuliahId)
          .firstOrNull;
      if (mk == null ||
          namaKelas == null ||
          namaKelas.trim().isEmpty ||
          dosen == null ||
          dosen.trim().isEmpty) {
        throw const AppException(
          'Mata kuliah, nama kelas, dan dosen wajib diisi untuk kelas pengganti.',
          statusCode: 422,
        );
      }
      resolvedMkId = mk.id;
      resolvedNamaMk = mk.namaMk;
      resolvedKelas = namaKelas.trim();
      resolvedDosen = dosen.trim();
    }

    if (jamMulai != null &&
        jamSelesai != null &&
        jamSelesai.minutes <= jamMulai.minutes) {
      throw const AppException(
        'Jam selesai harus lebih besar dari jam mulai.',
        statusCode: 422,
      );
    }

    if (resolvedRuanganId != null) {
      final room = ruanganList
          .where((r) => r.id == resolvedRuanganId)
          .firstOrNull;
      resolvedKodeRuangan = room?.kodeRuangan;

      // Cek bentrok dengan slot efektif ruangan pada tanggal tersebut
      if (jamMulai != null && jamSelesai != null) {
        final regBeingReplaced = jadwalRegulerList
            .where((r) => r.id == jadwalRegulerId)
            .firstOrNull;
        final existing = jadwalKhususList.where((j) => j.id == id).firstOrNull;
        if (existing != null) jadwalKhususList.remove(existing);
        final slots = effectiveSchedulesForRoom(resolvedRuanganId, tanggal)
            .where((s) {
              if (regBeingReplaced == null) return true;
              final isSameRegSlot =
                  regBeingReplaced.ruanganId == resolvedRuanganId &&
                  regBeingReplaced.hari == tanggal.weekday &&
                  s.jamMulai == regBeingReplaced.jamMulai &&
                  s.jamSelesai == regBeingReplaced.jamSelesai &&
                  s.namaMk == regBeingReplaced.namaMk;
              return !isSameRegSlot;
            });
        if (existing != null) jadwalKhususList.add(existing);

        final conflict = slots.any(
          (s) => isOverlapping(jamMulai!, jamSelesai!, s.jamMulai, s.jamSelesai),
        );
        if (conflict) {
          throw const AppException(
            'Jadwal khusus bertabrakan dengan jadwal lain di ruangan tersebut.',
            statusCode: 422,
          );
        }
      }
    }

    final item = JadwalKhusus(
      id: id ?? _nextJadwalKhususId++,
      jadwalRegulerId: jadwalRegulerId,
      ruanganId: resolvedRuanganId,
      kodeRuangan: resolvedKodeRuangan,
      mataKuliahId: resolvedMkId,
      namaMk: resolvedNamaMk,
      namaKelas: resolvedKelas,
      dosen: resolvedDosen,
      jenis: jenis,
      tanggal: tanggal.dateOnly,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      keterangan: keterangan?.trim().isEmpty == true ? null : keterangan?.trim(),
    );

    if (id == null) {
      jadwalKhususList.insert(0, item);
    } else {
      final idx = jadwalKhususList.indexWhere((j) => j.id == id);
      if (idx >= 0) jadwalKhususList[idx] = item;
    }
    return item;
  }

  void deleteJadwalKhusus(int id) {
    jadwalKhususList.removeWhere((j) => j.id == id);
  }
}

final mockStoreProvider = Provider<MockStore>((ref) => MockStore());
