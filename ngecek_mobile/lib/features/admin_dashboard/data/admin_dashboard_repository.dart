import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../auth/presentation/auth_controller.dart';

abstract class AdminDashboardRepository {
  Future<AdminDashboardStats> getStats();
}

class MockAdminDashboardRepository implements AdminDashboardRepository {
  MockAdminDashboardRepository(this._store);
  final MockStore _store;

  @override
  Future<AdminDashboardStats> getStats() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _store.computeStats();
  }
}

class ApiAdminDashboardRepository implements AdminDashboardRepository {
  ApiAdminDashboardRepository(this._dio);
  final Dio _dio;

  @override
  Future<AdminDashboardStats> getStats() async {
    final res = await guardApi(() => _dio.get<dynamic>('/dashboard'));
    final raw = res.data;
    final map = raw is Map<String, dynamic>
        ? (raw['data'] is Map<String, dynamic>
              ? raw['data'] as Map<String, dynamic>
              : raw)
        : const <String, dynamic>{};
    return AdminDashboardStats.fromJson(map);
  }
}

final adminDashboardRepositoryProvider = Provider<AdminDashboardRepository>((
  ref,
) {
  if (ref.watch(useMockDataProvider)) {
    return MockAdminDashboardRepository(ref.watch(mockStoreProvider));
  }
  return ApiAdminDashboardRepository(ref.watch(dioProvider));
});

final adminDashboardStatsProvider = FutureProvider<AdminDashboardStats>((ref) {
  ref.watch(authControllerProvider.select((s) => s.user?.id));
  return ref.watch(adminDashboardRepositoryProvider).getStats();
});
