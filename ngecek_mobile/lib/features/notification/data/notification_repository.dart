import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../auth/presentation/auth_controller.dart';

/// Kontrak data notifikasi pengguna.
abstract class NotificationRepository {
  Future<List<NotifikasiItem>> getNotifications({required int userId});
  Future<void> markAsRead(int id);
  Future<void> markAllAsRead({required int userId});
}

class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository(this._store);
  final MockStore _store;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 180));

  @override
  Future<List<NotifikasiItem>> getNotifications({required int userId}) async {
    await _delay();
    return _store.notifikasiList.where((n) => n.userId == userId).toList();
  }

  @override
  Future<void> markAsRead(int id) async {
    await _delay();
    final idx = _store.notifikasiList.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      _store.notifikasiList[idx] = _store.notifikasiList[idx].copyWith(
        dibaca: true,
      );
    }
  }

  @override
  Future<void> markAllAsRead({required int userId}) async {
    await _delay();
    for (var i = 0; i < _store.notifikasiList.length; i++) {
      final item = _store.notifikasiList[i];
      if (item.userId == userId && !item.dibaca) {
        _store.notifikasiList[i] = item.copyWith(dibaca: true);
      }
    }
  }
}

class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._dio);
  final Dio _dio;

  @override
  Future<List<NotifikasiItem>> getNotifications({required int userId}) async {
    final res = await guardApi(() => _dio.get<dynamic>('/notifikasi'));
    final raw = res.data;
    final list = raw is Map<String, dynamic> ? (raw['data'] ?? const []) : raw;
    return (list as List)
        .whereType<Map<String, dynamic>>()
        .map(NotifikasiItem.fromJson)
        .toList();
  }

  @override
  Future<void> markAsRead(int id) async {
    await guardApi(() => _dio.patch<dynamic>('/notifikasi/$id/read'));
  }

  @override
  Future<void> markAllAsRead({required int userId}) async {
    try {
      await guardApi(() => _dio.patch<dynamic>('/notifikasi/read-all'));
    } catch (_) {
      final items = await getNotifications(userId: userId);
      for (final n in items.where((i) => !i.dibaca)) {
        await markAsRead(n.id);
      }
    }
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  if (ref.watch(useMockDataProvider)) {
    return MockNotificationRepository(ref.watch(mockStoreProvider));
  }
  return ApiNotificationRepository(ref.watch(dioProvider));
});

final notificationsProvider = FutureProvider<List<NotifikasiItem>>((ref) async {
  final user = ref.watch(authControllerProvider).user;
  if (user == null) return const [];
  return ref
      .watch(notificationRepositoryProvider)
      .getNotifications(userId: user.id);
});
