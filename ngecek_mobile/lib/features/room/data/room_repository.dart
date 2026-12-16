import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../auth/presentation/auth_controller.dart';

/// Kontrak data ruangan, gedung, fasilitas, dan pencarian ketersediaan.
abstract class RoomRepository {
  Future<List<Gedung>> getGedungList();

  /// Daftar ruangan yang sedang tersedia sekarang untuk ditampilkan di Beranda.
  Future<List<RuanganKetersediaan>> getAvailableNow();

  Future<List<RuanganKetersediaan>> searchRooms({
    required DateTime tanggal,
    required TimeOfDay jamMulai,
    required TimeOfDay jamSelesai,
    int? gedungId,
    int? kapasitasMin,
  });

  Future<DetailRuanganData> getRoomDetail(
    int ruanganId, {
    DateTime? tanggal,
    TimeOfDay? jam,
  });

  Future<List<Fasilitas>> getAllFasilitas({int? ruanganId});
}

class MockRoomRepository implements RoomRepository {
  MockRoomRepository(this._store);
  final MockStore _store;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 220));

  @override
  Future<List<Gedung>> getGedungList() async {
    await _delay();
    return List.unmodifiable(_store.gedungList);
  }

  @override
  Future<List<RuanganKetersediaan>> getAvailableNow() async {
    await _delay();
    // Tampilkan ruangan yang saat ini tidak sedang digunakan (seperti A.201 & B.105 di desain).
    return _store.ruanganList
        .map((r) => _store.evaluateRoomAt(r))
        .where((rk) => rk.status != StatusKetersediaan.sedangDigunakan)
        .take(3)
        .toList();
  }

  @override
  Future<List<RuanganKetersediaan>> searchRooms({
    required DateTime tanggal,
    required TimeOfDay jamMulai,
    required TimeOfDay jamSelesai,
    int? gedungId,
    int? kapasitasMin,
  }) async {
    await _delay();
    return _store.searchAvailableRooms(
      tanggal: tanggal,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      gedungId: gedungId,
      kapasitasMin: kapasitasMin,
    );
  }

  @override
  Future<DetailRuanganData> getRoomDetail(
    int ruanganId, {
    DateTime? tanggal,
    TimeOfDay? jam,
  }) async {
    await _delay();
    return _store.roomDetail(ruanganId, tanggal: tanggal, jam: jam);
  }

  @override
  Future<List<Fasilitas>> getAllFasilitas({int? ruanganId}) async {
    await _delay();
    if (ruanganId == null) return List.unmodifiable(_store.fasilitasList);
    return _store.fasilitasList.where((f) => f.ruanganId == ruanganId).toList();
  }
}

class ApiRoomRepository implements RoomRepository {
  ApiRoomRepository(this._dio);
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
  Future<List<RuanganKetersediaan>> getAvailableNow() async {
    final now = DateTime.now();
    final rawStart = TimeOfDay.fromDateTime(now);
    final startMinutes = rawStart.minutes >= 23 * 60 + 45
        ? 23 * 60
        : rawStart.minutes;
    final start = TimeOfDay(hour: startMinutes ~/ 60, minute: startMinutes % 60);
    final endMinutes = (startMinutes + 60).clamp(startMinutes + 15, 23 * 60 + 59);
    final end = TimeOfDay(hour: endMinutes ~/ 60, minute: endMinutes % 60);
    final res = await guardApi(
      () => _dio.get<dynamic>(
        '/ruangan/search',
        queryParameters: {
          'tanggal': Fmt.apiDate(now),
          'jam_mulai': Fmt.apiTime(start),
          'jam_selesai': Fmt.apiTime(end),
        },
      ),
    );
    return _unwrapList(
      res.data,
    ).map(RuanganKetersediaan.fromJson).take(4).toList();
  }

  @override
  Future<List<RuanganKetersediaan>> searchRooms({
    required DateTime tanggal,
    required TimeOfDay jamMulai,
    required TimeOfDay jamSelesai,
    int? gedungId,
    int? kapasitasMin,
  }) async {
    final res = await guardApi(
      () => _dio.get<dynamic>(
        '/ruangan/search',
        queryParameters: {
          'tanggal': Fmt.apiDate(tanggal),
          'jam_mulai': Fmt.apiTime(jamMulai),
          'jam_selesai': Fmt.apiTime(jamSelesai),
          'gedung_id': ?gedungId,
          'kapasitas_min': ?kapasitasMin,
        },
      ),
    );
    return _unwrapList(res.data).map(RuanganKetersediaan.fromJson).toList();
  }

  @override
  Future<DetailRuanganData> getRoomDetail(
    int ruanganId, {
    DateTime? tanggal,
    TimeOfDay? jam,
  }) async {
    final targetDate = tanggal ?? DateTime.now();
    final targetTime = jam ?? TimeOfDay.fromDateTime(DateTime.now());

    final roomRes = await guardApi(
      () => _dio.get<dynamic>(
        '/ruangan/$ruanganId',
        queryParameters: {'tanggal': Fmt.apiDate(targetDate)},
      ),
    );
    final roomMap = _unwrapMap(roomRes.data);
    final ketersediaan = RuanganKetersediaan.fromJson(roomMap);

    final rawFas = roomMap['fasilitas'];
    final List<Fasilitas> fasilitas = rawFas is List
        ? rawFas.whereType<Map<String, dynamic>>().map(Fasilitas.fromJson).toList()
        : await getAllFasilitas(ruanganId: ruanganId);

    List<SlotJadwalRuangan> jadwal;
    if (roomMap['jadwal'] is List) {
      jadwal = (roomMap['jadwal'] as List)
          .whereType<Map<String, dynamic>>()
          .map(SlotJadwalRuangan.fromJson)
          .toList();
    } else {
      final jadwalRes = await guardApi(
        () => _dio.get<dynamic>(
          '/ruangan/$ruanganId/jadwal',
          queryParameters: {'tanggal': Fmt.apiDate(targetDate)},
        ),
      );
      jadwal = _unwrapList(jadwalRes.data).map(SlotJadwalRuangan.fromJson).toList();
    }

    return DetailRuanganData(
      ketersediaan: ketersediaan,
      fasilitas: fasilitas,
      jadwalHariIni: jadwal,
      referensiJam: targetTime,
    );
  }

  @override
  Future<List<Fasilitas>> getAllFasilitas({int? ruanganId}) async {
    final res = await guardApi(
      () => _dio.get<dynamic>(
        '/fasilitas',
        queryParameters: {'ruangan_id': ?ruanganId},
      ),
    );
    return _unwrapList(res.data).map(Fasilitas.fromJson).toList();
  }
}

final roomRepositoryProvider = Provider<RoomRepository>((ref) {
  if (ref.watch(useMockDataProvider)) {
    return MockRoomRepository(ref.watch(mockStoreProvider));
  }
  return ApiRoomRepository(ref.watch(dioProvider));
});

final gedungListProvider = FutureProvider<List<Gedung>>((ref) {
  final userId = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.watch(roomRepositoryProvider).getGedungList();
});

final availableNowRoomsProvider = FutureProvider<List<RuanganKetersediaan>>((
  ref,
) {
  final userId = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.watch(roomRepositoryProvider).getAvailableNow();
});

final allFasilitasProvider = FutureProvider<List<Fasilitas>>((ref) {
  final userId = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (userId == null) return Future.value(const []);
  return ref.watch(roomRepositoryProvider).getAllFasilitas();
});
