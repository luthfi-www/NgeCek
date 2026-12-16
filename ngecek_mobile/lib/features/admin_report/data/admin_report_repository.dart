import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/app_exception.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../auth/presentation/auth_controller.dart';

abstract class AdminReportRepository {
  Future<List<LaporanKerusakan>> getAllReports({StatusLaporan? status});
  Future<LaporanKerusakan> getReportDetail(int id);
  Future<LaporanKerusakan> updateStatus({
    required int laporanId,
    required StatusLaporan status,
    required String adminNama,
    String? catatan,
  });
}

class MockAdminReportRepository implements AdminReportRepository {
  MockAdminReportRepository(this._store);
  final MockStore _store;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 220));

  @override
  Future<List<LaporanKerusakan>> getAllReports({StatusLaporan? status}) async {
    await _delay();
    if (status == null) return List.unmodifiable(_store.laporanList);
    return _store.laporanList.where((l) => l.status == status).toList();
  }

  @override
  Future<LaporanKerusakan> getReportDetail(int id) async {
    await _delay();
    final found = _store.laporanList.where((l) => l.id == id).firstOrNull;
    if (found == null) {
      throw const AppException('Laporan tidak ditemukan.', statusCode: 404);
    }
    return found;
  }

  @override
  Future<LaporanKerusakan> updateStatus({
    required int laporanId,
    required StatusLaporan status,
    required String adminNama,
    String? catatan,
  }) async {
    await _delay();
    return _store.updateStatusLaporan(
      laporanId: laporanId,
      status: status,
      adminNama: adminNama,
      catatan: catatan,
    );
  }
}

class ApiAdminReportRepository implements AdminReportRepository {
  ApiAdminReportRepository(this._dio);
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
  Future<List<LaporanKerusakan>> getAllReports({StatusLaporan? status}) async {
    final statusVal = status?.value;
    final res = await guardApi(
      () => _dio.get<dynamic>(
        '/admin/laporan',
        queryParameters: {'status': ?statusVal},
      ),
    );
    return _unwrapList(res.data).map(LaporanKerusakan.fromJson).toList();
  }

  @override
  Future<LaporanKerusakan> getReportDetail(int id) async {
    final res = await guardApi(() => _dio.get<dynamic>('/laporan/$id'));
    var laporan = LaporanKerusakan.fromJson(_unwrapMap(res.data));
    if (laporan.riwayat.isEmpty) {
      final riwayatRes = await guardApi(
        () => _dio.get<dynamic>('/laporan/$id/riwayat'),
      );
      final riwayat = _unwrapList(
        riwayatRes.data,
      ).map(RiwayatLaporanItem.fromJson).toList();
      laporan = LaporanKerusakan(
        id: laporan.id,
        userId: laporan.userId,
        pelaporNama: laporan.pelaporNama,
        fasilitasId: laporan.fasilitasId,
        namaFasilitas: laporan.namaFasilitas,
        kodeRuangan: laporan.kodeRuangan,
        namaGedung: laporan.namaGedung,
        judul: laporan.judul,
        deskripsi: laporan.deskripsi,
        status: laporan.status,
        createdAt: laporan.createdAt,
        fotoPaths: laporan.fotoPaths,
        riwayat: riwayat,
      );
    }
    return laporan;
  }

  @override
  Future<LaporanKerusakan> updateStatus({
    required int laporanId,
    required StatusLaporan status,
    required String adminNama,
    String? catatan,
  }) async {
    final res = await guardApi(
      () => _dio.patch<dynamic>(
        '/admin/laporan/$laporanId/status',
        data: {
          'status': status.value,
          'catatan': catatan?.trim(),
        },
      ),
    );
    return LaporanKerusakan.fromJson(_unwrapMap(res.data));
  }
}

final adminReportRepositoryProvider = Provider<AdminReportRepository>((ref) {
  if (ref.watch(useMockDataProvider)) {
    return MockAdminReportRepository(ref.watch(mockStoreProvider));
  }
  return ApiAdminReportRepository(ref.watch(dioProvider));
});

final adminAllReportsProvider = FutureProvider<List<LaporanKerusakan>>((ref) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminReportRepositoryProvider).getAllReports();
});

final adminReportDetailProvider = FutureProvider.autoDispose
    .family<LaporanKerusakan, int>((ref, id) {
      ref.watch(authControllerProvider.select((s) => s.user?.id));
      return ref.watch(adminReportRepositoryProvider).getReportDetail(id);
    });
