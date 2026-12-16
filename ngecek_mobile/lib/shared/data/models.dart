import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../widgets/status_chip.dart';

/// Kondisi ruangan atau fasilitas (`baik` | `perbaikan` | `rusak`).
enum KondisiItem {
  baik('baik', 'Baik', StatusTone.success),
  perbaikan('perbaikan', 'Perbaikan', StatusTone.warning),
  rusak('rusak', 'Rusak', StatusTone.danger);

  const KondisiItem(this.value, this.label, this.tone);
  final String value;
  final String label;
  final StatusTone tone;

  static KondisiItem fromString(String? raw) {
    return switch (raw?.toLowerCase()) {
      'perbaikan' => KondisiItem.perbaikan,
      'rusak' => KondisiItem.rusak,
      _ => KondisiItem.baik,
    };
  }
}

/// Status laporan kerusakan sesuai skema database.
enum StatusLaporan {
  menunggu('menunggu', 'Menunggu', StatusTone.warning),
  diverifikasi('diverifikasi', 'Diverifikasi', StatusTone.teal),
  diproses('diproses', 'Diproses', StatusTone.info),
  selesai('selesai', 'Selesai', StatusTone.success),
  ditolak('ditolak', 'Ditolak', StatusTone.danger);

  const StatusLaporan(this.value, this.label, this.tone);
  final String value;
  final String label;
  final StatusTone tone;

  static StatusLaporan fromString(String? raw) {
    return StatusLaporan.values.firstWhere(
      (s) => s.value == raw?.toLowerCase(),
      orElse: () => StatusLaporan.menunggu,
    );
  }
}

/// Jenis jadwal khusus (`pengganti` | `perubahan` | `pembatalan`).
enum JenisJadwalKhusus {
  pengganti('pengganti', 'Pengganti', StatusTone.info),
  perubahan('perubahan', 'Perubahan', StatusTone.warning),
  pembatalan('pembatalan', 'Pembatalan', StatusTone.danger);

  const JenisJadwalKhusus(this.value, this.label, this.tone);
  final String value;
  final String label;
  final StatusTone tone;

  static JenisJadwalKhusus fromString(String? raw) {
    return JenisJadwalKhusus.values.firstWhere(
      (j) => j.value == raw?.toLowerCase(),
      orElse: () => JenisJadwalKhusus.perubahan,
    );
  }
}

/// Status ketersediaan ruangan pada waktu tertentu.
enum StatusKetersediaan {
  tersedia('tersedia', StatusTone.success),
  sedangDigunakan('sedang_digunakan', StatusTone.danger),
  terjadwal('terjadwal', StatusTone.warning);

  const StatusKetersediaan(this.value, this.tone);
  final String value;
  final StatusTone tone;

  static StatusKetersediaan fromString(String? raw) {
    return switch (raw?.toLowerCase()) {
      'sedang_digunakan' => StatusKetersediaan.sedangDigunakan,
      'terjadwal' => StatusKetersediaan.terjadwal,
      _ => StatusKetersediaan.tersedia,
    };
  }
}

class Gedung {
  const Gedung({required this.id, required this.namaGedung, this.lokasi});

  final int id;
  final String namaGedung;
  final String? lokasi;

  factory Gedung.fromJson(Map<String, dynamic> json) => Gedung(
    id: (json['id'] as num).toInt(),
    namaGedung: (json['nama_gedung'] ?? '') as String,
    lokasi: json['lokasi'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama_gedung': namaGedung,
    'lokasi': lokasi,
  };
}

class Ruangan {
  const Ruangan({
    required this.id,
    required this.gedungId,
    required this.namaGedung,
    required this.kodeRuangan,
    required this.namaRuangan,
    required this.kapasitas,
    required this.jenisRuangan,
    required this.kondisi,
  });

  final int id;
  final int gedungId;
  final String namaGedung;
  final String kodeRuangan;
  final String namaRuangan;
  final int kapasitas;
  final String jenisRuangan;
  final KondisiItem kondisi;

  factory Ruangan.fromJson(Map<String, dynamic> json) {
    final gedungMap = json['gedung'] as Map<String, dynamic>?;
    return Ruangan(
      id: (json['id'] as num).toInt(),
      gedungId: (json['gedung_id'] as num).toInt(),
      namaGedung:
          (json['nama_gedung'] ?? gedungMap?['nama_gedung'] ?? '') as String,
      kodeRuangan: (json['kode_ruangan'] ?? '') as String,
      namaRuangan: (json['nama_ruangan'] ?? '') as String,
      kapasitas: (json['kapasitas'] as num).toInt(),
      jenisRuangan: (json['jenis_ruangan'] ?? '') as String,
      kondisi: KondisiItem.fromString(json['kondisi'] as String?),
    );
  }
}

class Fasilitas {
  const Fasilitas({
    required this.id,
    required this.ruanganId,
    required this.kodeRuangan,
    required this.namaGedung,
    required this.namaFasilitas,
    required this.kondisi,
    this.keterangan,
  });

  final int id;
  final int ruanganId;
  final String kodeRuangan;
  final String namaGedung;
  final String namaFasilitas;
  final KondisiItem kondisi;
  final String? keterangan;

  /// Label gabungan untuk dropdown laporan: "Proyektor · A.202".
  String get labelLengkap => '$namaFasilitas · $kodeRuangan';

  factory Fasilitas.fromJson(Map<String, dynamic> json) {
    final ruangMap = json['ruangan'] as Map<String, dynamic>?;
    final gedungMap = ruangMap?['gedung'] as Map<String, dynamic>?;
    return Fasilitas(
      id: (json['id'] as num).toInt(),
      ruanganId: (json['ruangan_id'] as num).toInt(),
      kodeRuangan:
          (json['kode_ruangan'] ?? ruangMap?['kode_ruangan'] ?? '') as String,
      namaGedung:
          (json['nama_gedung'] ?? gedungMap?['nama_gedung'] ?? '') as String,
      namaFasilitas: (json['nama_fasilitas'] ?? '') as String,
      kondisi: KondisiItem.fromString(json['kondisi'] as String?),
      keterangan: json['keterangan'] as String?,
    );
  }
}

class MataKuliah {
  const MataKuliah({
    required this.id,
    required this.kodeMk,
    required this.namaMk,
  });

  final int id;
  final String kodeMk;
  final String namaMk;

  factory MataKuliah.fromJson(Map<String, dynamic> json) => MataKuliah(
    id: (json['id'] as num).toInt(),
    kodeMk: (json['kode_mk'] ?? '') as String,
    namaMk: (json['nama_mk'] ?? '') as String,
  );
}

class JadwalReguler {
  const JadwalReguler({
    required this.id,
    required this.ruanganId,
    required this.kodeRuangan,
    required this.mataKuliahId,
    required this.namaMk,
    required this.namaKelas,
    required this.dosen,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.aktif,
  });

  final int id;
  final int ruanganId;
  final String kodeRuangan;
  final int mataKuliahId;
  final String namaMk;
  final String namaKelas;
  final String dosen;
  final int hari; // 1=Senin .. 7=Minggu
  final TimeOfDay jamMulai;
  final TimeOfDay jamSelesai;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final bool aktif;

  /// Label ringkas untuk dropdown jadwal khusus: "Pemrograman Mobile · A · Senin".
  String get labelDropdown => '$namaMk · $namaKelas · ${Fmt.hari(hari)}';

  factory JadwalReguler.fromJson(Map<String, dynamic> json) {
    final ruangMap = json['ruangan'] as Map<String, dynamic>?;
    final mkMap = json['mata_kuliah'] as Map<String, dynamic>?;
    return JadwalReguler(
      id: (json['id'] as num).toInt(),
      ruanganId: (json['ruangan_id'] as num).toInt(),
      kodeRuangan:
          (json['kode_ruangan'] ?? ruangMap?['kode_ruangan'] ?? '') as String,
      mataKuliahId: (json['mata_kuliah_id'] as num).toInt(),
      namaMk: (json['nama_mk'] ?? mkMap?['nama_mk'] ?? '') as String,
      namaKelas: (json['nama_kelas'] ?? '') as String,
      dosen: (json['dosen'] ?? '') as String,
      hari: (json['hari'] as num).toInt(),
      jamMulai: TimeOfDayX.parse((json['jam_mulai'] ?? '08:00') as String),
      jamSelesai: TimeOfDayX.parse((json['jam_selesai'] ?? '10:00') as String),
      tanggalMulai: DateTime.parse(json['tanggal_mulai'] as String),
      tanggalSelesai: DateTime.parse(json['tanggal_selesai'] as String),
      aktif: json['aktif'] == true || json['aktif'] == 1,
    );
  }
}

class JadwalKhusus {
  const JadwalKhusus({
    required this.id,
    this.jadwalRegulerId,
    this.ruanganId,
    this.kodeRuangan,
    required this.mataKuliahId,
    required this.namaMk,
    required this.namaKelas,
    required this.dosen,
    required this.jenis,
    required this.tanggal,
    this.jamMulai,
    this.jamSelesai,
    this.keterangan,
  });

  final int id;
  final int? jadwalRegulerId;
  final int? ruanganId;
  final String? kodeRuangan;
  final int mataKuliahId;
  final String namaMk;
  final String namaKelas;
  final String dosen;
  final JenisJadwalKhusus jenis;
  final DateTime tanggal;
  final TimeOfDay? jamMulai;
  final TimeOfDay? jamSelesai;
  final String? keterangan;

  factory JadwalKhusus.fromJson(Map<String, dynamic> json) {
    final ruangMap = json['ruangan'] as Map<String, dynamic>?;
    final mkMap = json['mata_kuliah'] as Map<String, dynamic>?;
    return JadwalKhusus(
      id: (json['id'] as num).toInt(),
      jadwalRegulerId: (json['jadwal_reguler_id'] as num?)?.toInt(),
      ruanganId: (json['ruangan_id'] as num?)?.toInt(),
      kodeRuangan:
          (json['kode_ruangan'] ?? ruangMap?['kode_ruangan']) as String?,
      mataKuliahId: (json['mata_kuliah_id'] as num).toInt(),
      namaMk: (json['nama_mk'] ?? mkMap?['nama_mk'] ?? '') as String,
      namaKelas: (json['nama_kelas'] ?? '') as String,
      dosen: (json['dosen'] ?? '') as String,
      jenis: JenisJadwalKhusus.fromString(json['jenis'] as String?),
      tanggal: DateTime.parse(json['tanggal'] as String),
      jamMulai: json['jam_mulai'] != null
          ? TimeOfDayX.parse(json['jam_mulai'] as String)
          : null,
      jamSelesai: json['jam_selesai'] != null
          ? TimeOfDayX.parse(json['jam_selesai'] as String)
          : null,
      keterangan: json['keterangan'] as String?,
    );
  }
}

/// Satu slot jadwal efektif pada suatu tanggal di satu ruangan.
class SlotJadwalRuangan {
  const SlotJadwalRuangan({
    required this.jamMulai,
    required this.jamSelesai,
    required this.namaMk,
    required this.namaKelas,
    required this.dosen,
    this.jenisKhusus,
  });

  final TimeOfDay jamMulai;
  final TimeOfDay jamSelesai;
  final String namaMk;
  final String namaKelas;
  final String dosen;
  final JenisJadwalKhusus? jenisKhusus;

  factory SlotJadwalRuangan.fromJson(Map<String, dynamic> json) {
    return SlotJadwalRuangan(
      jamMulai: TimeOfDayX.parse((json['jam_mulai'] ?? '08:00') as String),
      jamSelesai: TimeOfDayX.parse((json['jam_selesai'] ?? '10:00') as String),
      namaMk: (json['nama_mk'] ?? '') as String,
      namaKelas: (json['nama_kelas'] ?? '') as String,
      dosen: (json['dosen'] ?? '') as String,
      jenisKhusus: json['jenis_khusus'] != null
          ? JenisJadwalKhusus.fromString(json['jenis_khusus'] as String)
          : null,
    );
  }
}

/// Ringkasan ruangan beserta status ketersediaannya pada waktu pencarian/sekarang.
class RuanganKetersediaan {
  const RuanganKetersediaan({
    required this.ruangan,
    required this.status,
    required this.labelStatus,
    this.catatanKondisi,
    this.kondisiPerluPerhatian = false,
    this.jadwalBerikutnyaText,
  });

  final Ruangan ruangan;
  final StatusKetersediaan status;
  final String labelStatus; // "Tersedia", "Terjadwal 13.00", "Sedang digunakan"
  final String? catatanKondisi; // "Kondisi baik" / "AC dalam perbaikan"
  final bool kondisiPerluPerhatian;
  final String? jadwalBerikutnyaText; // "Berikutnya 13.00 · Basis Data"

  factory RuanganKetersediaan.fromJson(Map<String, dynamic> json) {
    final ruangan = Ruangan.fromJson(json);
    final status = StatusKetersediaan.fromString(
      json['status_ketersediaan'] as String?,
    );
    return RuanganKetersediaan(
      ruangan: ruangan,
      status: status,
      labelStatus:
          (json['label_status'] ??
                  (status == StatusKetersediaan.sedangDigunakan
                      ? 'Sedang digunakan'
                      : status == StatusKetersediaan.terjadwal
                      ? 'Terjadwal'
                      : 'Tersedia'))
              as String,
      catatanKondisi: json['catatan_kondisi'] as String?,
      kondisiPerluPerhatian: json['kondisi_perlu_perhatian'] == true,
      jadwalBerikutnyaText: json['jadwal_berikutnya'] as String?,
    );
  }
}

/// Detail lengkap satu ruangan (info + fasilitas + jadwal hari tersebut).
class DetailRuanganData {
  const DetailRuanganData({
    required this.ketersediaan,
    required this.fasilitas,
    required this.jadwalHariIni,
    required this.referensiJam,
  });

  final RuanganKetersediaan ketersediaan;
  final List<Fasilitas> fasilitas;
  final List<SlotJadwalRuangan> jadwalHariIni;
  final TimeOfDay referensiJam;
}

class RiwayatLaporanItem {
  const RiwayatLaporanItem({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.olehNama,
    this.catatan,
  });

  final int id;
  final StatusLaporan status;
  final DateTime createdAt;
  final String olehNama;
  final String? catatan;

  factory RiwayatLaporanItem.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] as Map<String, dynamic>?;
    return RiwayatLaporanItem(
      id: (json['id'] as num).toInt(),
      status: StatusLaporan.fromString(json['status'] as String?),
      createdAt: DateTime.parse(json['created_at'] as String),
      olehNama: (json['oleh_nama'] ?? userMap?['nama'] ?? 'Admin') as String,
      catatan: json['catatan'] as String?,
    );
  }
}

class LaporanKerusakan {
  const LaporanKerusakan({
    required this.id,
    required this.userId,
    required this.pelaporNama,
    required this.fasilitasId,
    required this.namaFasilitas,
    required this.kodeRuangan,
    required this.namaGedung,
    required this.judul,
    required this.deskripsi,
    required this.status,
    required this.createdAt,
    required this.fotoPaths,
    required this.riwayat,
  });

  final int id;
  final int userId;
  final String pelaporNama;
  final int fasilitasId;
  final String namaFasilitas;
  final String kodeRuangan;
  final String namaGedung;
  final String judul;
  final String deskripsi;
  final StatusLaporan status;
  final DateTime createdAt;
  final List<String> fotoPaths;
  final List<RiwayatLaporanItem> riwayat;

  factory LaporanKerusakan.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] as Map<String, dynamic>?;
    final fasMap = json['fasilitas'] as Map<String, dynamic>?;
    final ruangMap = fasMap?['ruangan'] as Map<String, dynamic>?;
    final gedungMap = ruangMap?['gedung'] as Map<String, dynamic>?;
    final rawFotos = json['foto_laporan'] ?? json['fotos'] ?? const <dynamic>[];
    final rawRiwayat =
        json['riwayat_laporan'] ?? json['riwayat'] ?? const <dynamic>[];

    return LaporanKerusakan(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      pelaporNama:
          (json['pelapor_nama'] ?? userMap?['nama'] ?? 'Mahasiswa') as String,
      fasilitasId: (json['fasilitas_id'] as num).toInt(),
      namaFasilitas:
          (json['nama_fasilitas'] ?? fasMap?['nama_fasilitas'] ?? '') as String,
      kodeRuangan:
          (json['kode_ruangan'] ?? ruangMap?['kode_ruangan'] ?? '') as String,
      namaGedung:
          (json['nama_gedung'] ?? gedungMap?['nama_gedung'] ?? '') as String,
      judul: (json['judul'] ?? '') as String,
      deskripsi: (json['deskripsi'] ?? '') as String,
      status: StatusLaporan.fromString(json['status'] as String?),
      createdAt: DateTime.parse(json['created_at'] as String),
      fotoPaths: (rawFotos as List)
          .map(
            (f) => f is Map ? (f['path_foto'] ?? '').toString() : f.toString(),
          )
          .where((p) => p.isNotEmpty)
          .toList(),
      riwayat: (rawRiwayat as List)
          .whereType<Map<String, dynamic>>()
          .map(RiwayatLaporanItem.fromJson)
          .toList(),
    );
  }
}

class NotifikasiItem {
  const NotifikasiItem({
    required this.id,
    required this.userId,
    required this.judul,
    required this.pesan,
    required this.dibaca,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final String judul;
  final String pesan;
  final bool dibaca;
  final DateTime createdAt;

  NotifikasiItem copyWith({bool? dibaca}) => NotifikasiItem(
    id: id,
    userId: userId,
    judul: judul,
    pesan: pesan,
    dibaca: dibaca ?? this.dibaca,
    createdAt: createdAt,
  );

  factory NotifikasiItem.fromJson(Map<String, dynamic> json) => NotifikasiItem(
    id: (json['id'] as num).toInt(),
    userId: (json['user_id'] as num?)?.toInt() ?? 0,
    judul: (json['judul'] ?? '') as String,
    pesan: (json['pesan'] ?? '') as String,
    dibaca: json['dibaca'] == true || json['dibaca'] == 1,
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}

class FasilitasRusakStat {
  const FasilitasRusakStat({required this.namaFasilitas, required this.jumlah});

  final String namaFasilitas;
  final int jumlah;

  factory FasilitasRusakStat.fromJson(Map<String, dynamic> json) =>
      FasilitasRusakStat(
        namaFasilitas: (json['nama_fasilitas'] ?? '') as String,
        jumlah: (json['jumlah'] as num).toInt(),
      );
}

class AdminDashboardStats {
  const AdminDashboardStats({
    required this.totalGedung,
    required this.totalRuangan,
    required this.totalFasilitas,
    required this.totalMataKuliah,
    required this.totalLaporan,
    required this.laporanMenunggu,
    required this.laporanDiproses,
    required this.laporanSelesai,
    required this.fasilitasSeringRusak,
  });

  final int totalGedung;
  final int totalRuangan;
  final int totalFasilitas;
  final int totalMataKuliah;
  final int totalLaporan;
  final int laporanMenunggu;
  final int laporanDiproses;
  final int laporanSelesai;
  final List<FasilitasRusakStat> fasilitasSeringRusak;

  factory AdminDashboardStats.fromJson(Map<String, dynamic> json) {
    final rawTop = json['fasilitas_sering_rusak'] as List? ?? const [];
    return AdminDashboardStats(
      totalGedung: (json['total_gedung'] as num?)?.toInt() ?? 0,
      totalRuangan: (json['total_ruangan'] as num?)?.toInt() ?? 0,
      totalFasilitas: (json['total_fasilitas'] as num?)?.toInt() ?? 0,
      totalMataKuliah: (json['total_mata_kuliah'] as num?)?.toInt() ?? 0,
      totalLaporan: (json['total_laporan'] as num?)?.toInt() ?? 0,
      laporanMenunggu: (json['laporan_menunggu'] as num?)?.toInt() ?? 0,
      laporanDiproses: (json['laporan_diproses'] as num?)?.toInt() ?? 0,
      laporanSelesai: (json['laporan_selesai'] as num?)?.toInt() ?? 0,
      fasilitasSeringRusak: rawTop
          .whereType<Map<String, dynamic>>()
          .map(FasilitasRusakStat.fromJson)
          .toList(),
    );
  }
}
