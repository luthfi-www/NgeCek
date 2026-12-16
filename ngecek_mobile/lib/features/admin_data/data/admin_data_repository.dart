import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../auth/presentation/auth_controller.dart';

/// Kontrak CRUD Master Data Admin (Gedung, Ruangan, Fasilitas, Mata Kuliah).
abstract class AdminDataRepository {
  Future<List<Gedung>> getGedungList();
  Future<Gedung> saveGedung({
    int? id,
    required String namaGedung,
    String? lokasi,
  });
  Future<void> deleteGedung(int id);

  Future<List<Ruangan>> getRuanganList();
  Future<Ruangan> saveRuangan({
    int? id,
    required int gedungId,
    required String kodeRuangan,
    required String namaRuangan,
    required int kapasitas,
    required String jenisRuangan,
    required KondisiItem kondisi,
  });
  Future<void> deleteRuangan(int id);

  Future<List<Fasilitas>> getFasilitasList();
  Future<Fasilitas> saveFasilitas({
    int? id,
    required int ruanganId,
    required String namaFasilitas,
    required KondisiItem kondisi,
    String? keterangan,
  });
  Future<void> deleteFasilitas(int id);

  Future<List<MataKuliah>> getMataKuliahList();
  Future<MataKuliah> saveMataKuliah({
    int? id,
    required String kodeMk,
    required String namaMk,
  });
  Future<void> deleteMataKuliah(int id);
}

class MockAdminDataRepository implements AdminDataRepository {
  MockAdminDataRepository(this._store);
  final MockStore _store;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 200));

  @override
  Future<List<Gedung>> getGedungList() async {
    await _delay();
    return List.unmodifiable(_store.gedungList);
  }

  @override
  Future<Gedung> saveGedung({
    int? id,
    required String namaGedung,
    String? lokasi,
  }) async {
    await _delay();
    return _store.saveGedung(id: id, namaGedung: namaGedung, lokasi: lokasi);
  }

  @override
  Future<void> deleteGedung(int id) async {
    await _delay();
    _store.deleteGedung(id);
  }

  @override
  Future<List<Ruangan>> getRuanganList() async {
    await _delay();
    return List.unmodifiable(_store.ruanganList);
  }

  @override
  Future<Ruangan> saveRuangan({
    int? id,
    required int gedungId,
    required String kodeRuangan,
    required String namaRuangan,
    required int kapasitas,
    required String jenisRuangan,
    required KondisiItem kondisi,
  }) async {
    await _delay();
    return _store.saveRuangan(
      id: id,
      gedungId: gedungId,
      kodeRuangan: kodeRuangan,
      namaRuangan: namaRuangan,
      kapasitas: kapasitas,
      jenisRuangan: jenisRuangan,
      kondisi: kondisi,
    );
  }

  @override
  Future<void> deleteRuangan(int id) async {
    await _delay();
    _store.deleteRuangan(id);
  }

  @override
  Future<List<Fasilitas>> getFasilitasList() async {
    await _delay();
    return List.unmodifiable(_store.fasilitasList);
  }

  @override
  Future<Fasilitas> saveFasilitas({
    int? id,
    required int ruanganId,
    required String namaFasilitas,
    required KondisiItem kondisi,
    String? keterangan,
  }) async {
    await _delay();
    return _store.saveFasilitas(
      id: id,
      ruanganId: ruanganId,
      namaFasilitas: namaFasilitas,
      kondisi: kondisi,
      keterangan: keterangan,
    );
  }

  @override
  Future<void> deleteFasilitas(int id) async {
    await _delay();
    _store.deleteFasilitas(id);
  }

  @override
  Future<List<MataKuliah>> getMataKuliahList() async {
    await _delay();
    return List.unmodifiable(_store.mataKuliahList);
  }

  @override
  Future<MataKuliah> saveMataKuliah({
    int? id,
    required String kodeMk,
    required String namaMk,
  }) async {
    await _delay();
    return _store.saveMataKuliah(id: id, kodeMk: kodeMk, namaMk: namaMk);
  }

  @override
  Future<void> deleteMataKuliah(int id) async {
    await _delay();
    _store.deleteMataKuliah(id);
  }
}

class ApiAdminDataRepository implements AdminDataRepository {
  ApiAdminDataRepository(this._dio);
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
  Future<List<Gedung>> getGedungList() async {
    final res = await guardApi(() => _dio.get<dynamic>('/gedung'));
    return _unwrapList(res.data).map(Gedung.fromJson).toList();
  }

  @override
  Future<Gedung> saveGedung({
    int? id,
    required String namaGedung,
    String? lokasi,
  }) async {
    final payload = {'nama_gedung': namaGedung.trim(), 'lokasi': lokasi?.trim()};
    final res = await guardApi(
      () => id == null
          ? _dio.post<dynamic>('/admin/gedung', data: payload)
          : _dio.put<dynamic>('/admin/gedung/$id', data: payload),
    );
    return Gedung.fromJson(_unwrapMap(res.data));
  }

  @override
  Future<void> deleteGedung(int id) async {
    await guardApi(() => _dio.delete<dynamic>('/admin/gedung/$id'));
  }

  @override
  Future<List<Ruangan>> getRuanganList() async {
    final res = await guardApi(() => _dio.get<dynamic>('/ruangan'));
    return _unwrapList(res.data).map(Ruangan.fromJson).toList();
  }

  @override
  Future<Ruangan> saveRuangan({
    int? id,
    required int gedungId,
    required String kodeRuangan,
    required String namaRuangan,
    required int kapasitas,
    required String jenisRuangan,
    required KondisiItem kondisi,
  }) async {
    final payload = {
      'gedung_id': gedungId,
      'kode_ruangan': kodeRuangan.trim(),
      'nama_ruangan': namaRuangan.trim(),
      'kapasitas': kapasitas,
      'jenis_ruangan': jenisRuangan.trim(),
      'kondisi': kondisi.value,
    };
    final res = await guardApi(
      () => id == null
          ? _dio.post<dynamic>('/admin/ruangan', data: payload)
          : _dio.put<dynamic>('/admin/ruangan/$id', data: payload),
    );
    return Ruangan.fromJson(_unwrapMap(res.data));
  }

  @override
  Future<void> deleteRuangan(int id) async {
    await guardApi(() => _dio.delete<dynamic>('/admin/ruangan/$id'));
  }

  @override
  Future<List<Fasilitas>> getFasilitasList() async {
    final res = await guardApi(() => _dio.get<dynamic>('/fasilitas'));
    return _unwrapList(res.data).map(Fasilitas.fromJson).toList();
  }

  @override
  Future<Fasilitas> saveFasilitas({
    int? id,
    required int ruanganId,
    required String namaFasilitas,
    required KondisiItem kondisi,
    String? keterangan,
  }) async {
    final payload = {
      'ruangan_id': ruanganId,
      'nama_fasilitas': namaFasilitas.trim(),
      'kondisi': kondisi.value,
      'keterangan': keterangan?.trim(),
    };
    final res = await guardApi(
      () => id == null
          ? _dio.post<dynamic>('/admin/fasilitas', data: payload)
          : _dio.put<dynamic>('/admin/fasilitas/$id', data: payload),
    );
    return Fasilitas.fromJson(_unwrapMap(res.data));
  }

  @override
  Future<void> deleteFasilitas(int id) async {
    await guardApi(() => _dio.delete<dynamic>('/admin/fasilitas/$id'));
  }

  @override
  Future<List<MataKuliah>> getMataKuliahList() async {
    final res = await guardApi(() => _dio.get<dynamic>('/admin/mata-kuliah'));
    return _unwrapList(res.data).map(MataKuliah.fromJson).toList();
  }

  @override
  Future<MataKuliah> saveMataKuliah({
    int? id,
    required String kodeMk,
    required String namaMk,
  }) async {
    final payload = {'kode_mk': kodeMk.trim(), 'nama_mk': namaMk.trim()};
    final res = await guardApi(
      () => id == null
          ? _dio.post<dynamic>('/admin/mata-kuliah', data: payload)
          : _dio.put<dynamic>('/admin/mata-kuliah/$id', data: payload),
    );
    return MataKuliah.fromJson(_unwrapMap(res.data));
  }

  @override
  Future<void> deleteMataKuliah(int id) async {
    await guardApi(() => _dio.delete<dynamic>('/admin/mata-kuliah/$id'));
  }
}

final adminDataRepositoryProvider = Provider<AdminDataRepository>((ref) {
  if (ref.watch(useMockDataProvider)) {
    return MockAdminDataRepository(ref.watch(mockStoreProvider));
  }
  return ApiAdminDataRepository(ref.watch(dioProvider));
});

final adminGedungListProvider = FutureProvider<List<Gedung>>((ref) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminDataRepositoryProvider).getGedungList();
});

final adminRuanganListProvider = FutureProvider<List<Ruangan>>((ref) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminDataRepositoryProvider).getRuanganList();
});

final adminFasilitasListProvider = FutureProvider<List<Fasilitas>>((ref) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminDataRepositoryProvider).getFasilitasList();
});

final adminMataKuliahListProvider = FutureProvider<List<MataKuliah>>((ref) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminDataRepositoryProvider).getMataKuliahList();
});
