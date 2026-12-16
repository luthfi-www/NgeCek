import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'app_exception.dart';

/// Menampung callback yang dipanggil saat server membalas 401
/// (token tidak valid / kedaluwarsa). Diisi oleh AuthController agar user
/// otomatis diarahkan ke halaman Masuk.
class UnauthorizedHandler {
  Future<void> Function()? onUnauthorized;
}

final unauthorizedHandlerProvider = Provider<UnauthorizedHandler>(
  (ref) => UnauthorizedHandler(),
);

/// Instance dio bersama, sudah dipasangi interceptor token Bearer (Sanctum).
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.read();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final isLoginRequest = error.requestOptions.path.contains('/login');
        if (error.response?.statusCode == 401 && !isLoginRequest) {
          await tokenStorage.clear();
          final callback = ref.read(unauthorizedHandlerProvider).onUnauthorized;
          if (callback != null) await callback();
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});

/// Helper: jalankan request dio dan ubah error menjadi [AppException].
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    throw AppException.fromDio(e);
  }
}
