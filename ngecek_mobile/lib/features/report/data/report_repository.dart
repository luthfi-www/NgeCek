import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../auth/presentation/auth_controller.dart';

/// Lampiran foto laporan yang kompatibel di Android/iOS maupun Chrome Web
/// (membawa bytes hasil baca `XFile` agar tidak bergantung pada `dart:io` File).
class ReportPhotoDraft {
  const ReportPhotoDraft({
    required this.path,
    this.bytes,
    this.filename,
    this.mimeType,
  });

  final String path;
  final Uint8List? bytes;
  final String? filename;
  final String? mimeType;
}

/// Kontrak data laporan kerusakan untuk Mahasiswa.
abstract class ReportRepository {
  Future<List<LaporanKerusakan>> getMyReports({
    required int userId,
    StatusLaporan? status,
  });

  Future<LaporanKerusakan> getReportDetail(int id);

  Future<LaporanKerusakan> createReport({
    required int userId,
    required String pelaporNama,
    required int fasilitasId,
    required String judul,
    required String deskripsi,
    required List<ReportPhotoDraft> photos,
  });
}

class MockReportRepository implements ReportRepository {
  MockReportRepository(this._store);
  final MockStore _store;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 240));

  @override
  Future<List<LaporanKerusakan>> getMyReports({
    required int userId,
    StatusLaporan? status,
  }) async {
    await _delay();
    return _store.laporanList.where((l) {
      if (l.userId != userId) return false;
      if (status != null && l.status != status) return false;
      return true;
    }).toList();
  }

  @override
  Future<LaporanKerusakan> getReportDetail(int id) async {
    await _delay();
    return _store.laporanList.firstWhere((l) => l.id == id);
  }

  @override
  Future<LaporanKerusakan> createReport({
    required int userId,
    required String pelaporNama,
    required int fasilitasId,
    required String judul,
    required String deskripsi,
    required List<ReportPhotoDraft> photos,
  }) async {
    await _delay();
    return _store.createLaporan(
      userId: userId,
      pelaporNama: pelaporNama,
      fasilitasId: fasilitasId,
      judul: judul,
      deskripsi: deskripsi,
      fotoPaths: photos.map((p) => p.path).toList(),
    );
  }
}

class ApiReportRepository implements ReportRepository {
  ApiReportRepository(this._dio);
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
  Future<List<LaporanKerusakan>> getMyReports({
    required int userId,
    StatusLaporan? status,
  }) async {
    final res = await guardApi(
      () => _dio.get<dynamic>(
        '/laporan',
        queryParameters: {if (status != null) 'status': status.value},
      ),
    );
    return _unwrapList(res.data).map(LaporanKerusakan.fromJson).toList();
  }

  @override
  Future<LaporanKerusakan> getReportDetail(int id) async {
    final res = await guardApi(() => _dio.get<dynamic>('/laporan/$id'));
    final map = _unwrapMap(res.data);
    var laporan = LaporanKerusakan.fromJson(map);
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

  String _safePhotoFilename(ReportPhotoDraft photo, int index) {
    final raw = (photo.filename ?? '').trim();
    final lower = raw.toLowerCase();
    if (lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp')) {
      return raw;
    }
    final mime = (photo.mimeType ?? '').toLowerCase();
    final ext = mime.contains('png')
        ? 'png'
        : mime.contains('webp')
        ? 'webp'
        : 'jpg';
    return 'foto_${index + 1}.$ext';
  }

  @override
  Future<LaporanKerusakan> createReport({
    required int userId,
    required String pelaporNama,
    required int fasilitasId,
    required String judul,
    required String deskripsi,
    required List<ReportPhotoDraft> photos,
  }) async {
    final formData = FormData.fromMap({
      'fasilitas_id': fasilitasId,
      'judul': judul.trim(),
      'deskripsi': deskripsi.trim(),
    });
    for (var i = 0; i < photos.length; i++) {
      final photo = photos[i];
      if (photo.path.startsWith('mock://')) continue;
      if (photo.bytes != null) {
        final mime = photo.mimeType;
        formData.files.add(
          MapEntry(
            'foto[]',
            MultipartFile.fromBytes(
              photo.bytes!,
              filename: _safePhotoFilename(photo, i),
              contentType: mime != null && mime.contains('/')
                  ? DioMediaType.parse(mime)
                  : null,
            ),
          ),
        );
      } else if (!photo.path.startsWith('blob:')) {
        formData.files.add(
          MapEntry('foto[]', await MultipartFile.fromFile(photo.path)),
        );
      }
    }
    final res = await guardApi(
      () => _dio.post<dynamic>('/laporan', data: formData),
    );
    return LaporanKerusakan.fromJson(_unwrapMap(res.data));
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  if (ref.watch(useMockDataProvider)) {
    return MockReportRepository(ref.watch(mockStoreProvider));
  }
  return ApiReportRepository(ref.watch(dioProvider));
});

final myReportsProvider = FutureProvider<List<LaporanKerusakan>>((ref) async {
  final user = ref.watch(authControllerProvider).user;
  if (user == null) return const [];
  return ref.watch(reportRepositoryProvider).getMyReports(userId: user.id);
});
