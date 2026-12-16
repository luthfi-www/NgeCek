import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../auth/presentation/auth_controller.dart';

abstract class AdminScheduleRepository {
  Future<List<JadwalReguler>> getJadwalRegulerList();
  Future<JadwalReguler> saveJadwalReguler({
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
  });
  Future<void> deleteJadwalReguler(int id);

  Future<List<JadwalKhusus>> getJadwalKhususList();
  Future<JadwalKhusus> saveJadwalKhusus({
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
  });
  Future<void> deleteJadwalKhusus(int id);
}

class MockAdminScheduleRepository implements AdminScheduleRepository {
  MockAdminScheduleRepository(this._store);
  final MockStore _store;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 220));

  @override
  Future<List<JadwalReguler>> getJadwalRegulerList() async {
    await _delay();
    return List.unmodifiable(_store.jadwalRegulerList);
  }

  @override
  Future<JadwalReguler> saveJadwalReguler({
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
  }) async {
    await _delay();
    return _store.saveJadwalReguler(
      id: id,
      ruanganId: ruanganId,
      mataKuliahId: mataKuliahId,
      namaKelas: namaKelas,
      dosen: dosen,
      hari: hari,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      tanggalMulai: tanggalMulai,
      tanggalSelesai: tanggalSelesai,
      aktif: aktif,
    );
  }

  @override
  Future<void> deleteJadwalReguler(int id) async {
    await _delay();
    _store.deleteJadwalReguler(id);
  }

  @override
  Future<List<JadwalKhusus>> getJadwalKhususList() async {
    await _delay();
    return List.unmodifiable(_store.jadwalKhususList);
  }

  @override
  Future<JadwalKhusus> saveJadwalKhusus({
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
  }) async {
    await _delay();
    return _store.saveJadwalKhusus(
      id: id,
      jenis: jenis,
      jadwalRegulerId: jadwalRegulerId,
      ruanganId: ruanganId,
      mataKuliahId: mataKuliahId,
      namaKelas: namaKelas,
      dosen: dosen,
      tanggal: tanggal,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      keterangan: keterangan,
    );
  }

  @override
  Future<void> deleteJadwalKhusus(int id) async {
    await _delay();
    _store.deleteJadwalKhusus(id);
  }
}

class ApiAdminScheduleRepository implements AdminScheduleRepository {
  ApiAdminScheduleRepository(this._dio);
  final Dio _dio;

  List<Map<String, dynamic>> _unwrapList(dynamic raw) {
    final list = raw is Map<String, dynamic> ? (raw['data'] ?? const []) : raw;
    return (list as List).whereType<Map<String, dynamic>>().toList();
  }

  Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    return const {};
  }

  @override
  Future<List<JadwalReguler>> getJadwalRegulerList() async {
    try {
      final res = await guardApi(
        () => _dio.get<dynamic>('/admin/jadwal-reguler'),
      );
      return _unwrapList(res.data).map(JadwalReguler.fromJson).toList();
    } catch (_) {
      final res = await guardApi(
        () => _dio.get<dynamic>(
          '/jadwal',
          queryParameters: {'tipe': 'reguler'},
        ),
      );
      return _unwrapList(res.data).map(JadwalReguler.fromJson).toList();
    }
  }

  @override
  Future<JadwalReguler> saveJadwalReguler({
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
  }) async {
    final payload = {
      'ruangan_id': ruanganId,
      'mata_kuliah_id': mataKuliahId,
      'nama_kelas': namaKelas.trim(),
      'dosen': dosen.trim(),
      'hari': hari,
      'jam_mulai': Fmt.apiTime(jamMulai),
      'jam_selesai': Fmt.apiTime(jamSelesai),
      'tanggal_mulai': Fmt.apiDate(tanggalMulai),
      'tanggal_selesai': Fmt.apiDate(tanggalSelesai),
      'aktif': aktif,
    };
    final res = await guardApi(
      () => id == null
          ? _dio.post<dynamic>('/admin/jadwal-reguler', data: payload)
          : _dio.put<dynamic>('/admin/jadwal-reguler/$id', data: payload),
    );
    return JadwalReguler.fromJson(_unwrapMap(res.data));
  }

  @override
  Future<void> deleteJadwalReguler(int id) async {
    await guardApi(() => _dio.delete<dynamic>('/admin/jadwal-reguler/$id'));
  }

  @override
  Future<List<JadwalKhusus>> getJadwalKhususList() async {
    try {
      final res = await guardApi(
        () => _dio.get<dynamic>('/admin/jadwal-khusus'),
      );
      return _unwrapList(res.data).map(JadwalKhusus.fromJson).toList();
    } catch (_) {
      final res = await guardApi(
        () =>
            _dio.get<dynamic>('/jadwal', queryParameters: {'tipe': 'khusus'}),
      );
      return _unwrapList(res.data).map(JadwalKhusus.fromJson).toList();
    }
  }

  @override
  Future<JadwalKhusus> saveJadwalKhusus({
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
  }) async {
    final payload = {
      'jenis': jenis.value,
      'jadwal_reguler_id': jadwalRegulerId,
      'ruangan_id': ruanganId,
      'mata_kuliah_id': mataKuliahId,
      'nama_kelas': namaKelas?.trim(),
      'dosen': dosen?.trim(),
      'tanggal': Fmt.apiDate(tanggal),
      'jam_mulai': jamMulai != null ? Fmt.apiTime(jamMulai) : null,
      'jam_selesai': jamSelesai != null ? Fmt.apiTime(jamSelesai) : null,
      'keterangan': keterangan?.trim(),
    };
    final res = await guardApi(
      () => id == null
          ? _dio.post<dynamic>('/admin/jadwal-khusus', data: payload)
          : _dio.put<dynamic>('/admin/jadwal-khusus/$id', data: payload),
    );
    return JadwalKhusus.fromJson(_unwrapMap(res.data));
  }

  @override
  Future<void> deleteJadwalKhusus(int id) async {
    await guardApi(() => _dio.delete<dynamic>('/admin/jadwal-khusus/$id'));
  }
}

final adminScheduleRepositoryProvider = Provider<AdminScheduleRepository>((ref) {
  if (ref.watch(useMockDataProvider)) {
    return MockAdminScheduleRepository(ref.watch(mockStoreProvider));
  }
  return ApiAdminScheduleRepository(ref.watch(dioProvider));
});

final adminJadwalRegulerListProvider = FutureProvider<List<JadwalReguler>>((
  ref,
) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminScheduleRepositoryProvider).getJadwalRegulerList();
});

final adminJadwalKhususListProvider = FutureProvider<List<JadwalKhusus>>((ref) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminScheduleRepositoryProvider).getJadwalKhususList();
});
