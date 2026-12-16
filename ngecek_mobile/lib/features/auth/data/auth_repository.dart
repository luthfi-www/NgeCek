import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/data_source.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import 'user_model.dart';

/// Kontrak autentikasi & profil pengguna.
abstract class AuthRepository {
  /// Memulihkan sesi dari token yang tersimpan (jika ada).
  Future<AppUser?> restoreSession();

  Future<AppUser> login({required String email, required String password});

  /// Registrasi publik hanya membuat akun mahasiswa.
  Future<AppUser> register({
    required String nama,
    required String email,
    required String nim,
    required String password,
    required String passwordConfirmation,
  });

  Future<void> logout();

  Future<AppUser> updateProfile({required String nama, required String email});

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  });
}

class _MockAccount {
  _MockAccount({required this.user, required this.password});
  AppUser user;
  String password;
}

/// Implementasi dummy di memori sesuai desain.
///
/// Akun bawaan untuk pengujian:
/// - Mahasiswa: `luthfi@email.com` / `password123`
/// - Admin:     `admin@email.com`  / `admin123`
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._tokenStorage);

  final TokenStorage _tokenStorage;

  final List<_MockAccount> _accounts = [
    _MockAccount(
      user: const AppUser(
        id: 1,
        nama: 'Luthfi',
        email: 'luthfi@email.com',
        nim: '2200000000',
        role: UserRole.mahasiswa,
      ),
      password: 'password123',
    ),
    _MockAccount(
      user: const AppUser(
        id: 2,
        nama: 'Admin',
        email: 'admin@email.com',
        role: UserRole.admin,
      ),
      password: 'admin123',
    ),
  ];

  int _nextId = 3;
  _MockAccount? _current;

  Future<void> _delay() => Future<void>.delayed(const Duration(milliseconds: 280));

  @override
  Future<AppUser?> restoreSession() async {
    final token = await _tokenStorage.read();
    if (token == null || !token.startsWith('mock-token:')) return null;
    final id = int.tryParse(token.substring('mock-token:'.length));
    if (id == null) return null;
    final found = _accounts.where((a) => a.user.id == id).firstOrNull;
    _current = found;
    return found?.user;
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await _delay();
    final normalized = email.trim().toLowerCase();
    final account = _accounts
        .where((a) => a.user.email.toLowerCase() == normalized)
        .firstOrNull;
    if (account == null || account.password != password) {
      throw const AppException('Email atau kata sandi salah.', statusCode: 401);
    }
    _current = account;
    await _tokenStorage.save('mock-token:${account.user.id}');
    return account.user;
  }

  @override
  Future<AppUser> register({
    required String nama,
    required String email,
    required String nim,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _delay();
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedNim = nim.trim();

    if (_accounts.any((a) => a.user.email.toLowerCase() == normalizedEmail)) {
      throw const AppException(
        'Email sudah terdaftar.',
        statusCode: 422,
        fieldErrors: {
          'email': ['Email sudah terdaftar.'],
        },
      );
    }
    if (_accounts.any((a) => a.user.nim == normalizedNim)) {
      throw const AppException(
        'NIM sudah terdaftar.',
        statusCode: 422,
        fieldErrors: {
          'nim': ['NIM sudah terdaftar.'],
        },
      );
    }
    if (password != passwordConfirmation) {
      throw const AppException(
        'Konfirmasi kata sandi tidak cocok.',
        statusCode: 422,
      );
    }

    final user = AppUser(
      id: _nextId++,
      nama: nama.trim(),
      email: normalizedEmail,
      nim: normalizedNim,
      role: UserRole.mahasiswa,
    );
    final account = _MockAccount(user: user, password: password);
    _accounts.add(account);
    _current = account;
    await _tokenStorage.save('mock-token:${user.id}');
    return user;
  }

  @override
  Future<void> logout() async {
    await _delay();
    _current = null;
    await _tokenStorage.clear();
  }

  @override
  Future<AppUser> updateProfile({
    required String nama,
    required String email,
  }) async {
    await _delay();
    final current = _current;
    if (current == null) {
      throw const AppException('Sesi berakhir. Silakan masuk kembali.', statusCode: 401);
    }
    final normalizedEmail = email.trim().toLowerCase();
    final duplicate = _accounts.any(
      (a) =>
          a.user.id != current.user.id &&
          a.user.email.toLowerCase() == normalizedEmail,
    );
    if (duplicate) {
      throw const AppException(
        'Email sudah digunakan akun lain.',
        statusCode: 422,
        fieldErrors: {
          'email': ['Email sudah digunakan akun lain.'],
        },
      );
    }
    current.user = current.user.copyWith(
      nama: nama.trim(),
      email: normalizedEmail,
    );
    return current.user;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await _delay();
    final current = _current;
    if (current == null) {
      throw const AppException('Sesi berakhir. Silakan masuk kembali.', statusCode: 401);
    }
    if (current.password != currentPassword) {
      throw const AppException(
        'Kata sandi saat ini tidak sesuai.',
        statusCode: 422,
        fieldErrors: {
          'current_password': ['Kata sandi saat ini tidak sesuai.'],
        },
      );
    }
    if (newPassword != newPasswordConfirmation) {
      throw const AppException(
        'Ulangi kata sandi baru tidak cocok.',
        statusCode: 422,
      );
    }
    current.password = newPassword;
  }
}

/// Implementasi REST API Laravel + Sanctum (disempurnakan di Tahap 4).
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._dio, this._tokenStorage);

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Map<String, dynamic> _unwrapUser(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['user'] is Map<String, dynamic>) {
        return raw['user'] as Map<String, dynamic>;
      }
      if (raw['data'] is Map<String, dynamic>) {
        final inner = raw['data'] as Map<String, dynamic>;
        if (inner['user'] is Map<String, dynamic>) {
          return inner['user'] as Map<String, dynamic>;
        }
        return inner;
      }
      return raw;
    }
    throw const AppException('Format respons pengguna tidak dikenali.');
  }

  String? _extractToken(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['token'] is String) return raw['token'] as String;
      if (raw['access_token'] is String) return raw['access_token'] as String;
      if (raw['data'] is Map<String, dynamic>) {
        final d = raw['data'] as Map<String, dynamic>;
        if (d['token'] is String) return d['token'] as String;
        if (d['access_token'] is String) return d['access_token'] as String;
      }
    }
    return null;
  }

  @override
  Future<AppUser?> restoreSession() async {
    final token = await _tokenStorage.read();
    if (token == null || token.isEmpty) return null;
    try {
      final res = await guardApi(() => _dio.get<dynamic>('/me'));
      return AppUser.fromJson(_unwrapUser(res.data));
    } on AppException catch (e) {
      if (e.isUnauthorized) {
        await _tokenStorage.clear();
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final res = await guardApi(
      () => _dio.post<dynamic>(
        '/login',
        data: {'email': email.trim(), 'password': password},
      ),
    );
    final token = _extractToken(res.data);
    if (token == null || token.isEmpty) {
      throw const AppException('Token autentikasi tidak ditemukan dari server.');
    }
    await _tokenStorage.save(token);
    return AppUser.fromJson(_unwrapUser(res.data));
  }

  @override
  Future<AppUser> register({
    required String nama,
    required String email,
    required String nim,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await guardApi(
      () => _dio.post<dynamic>(
        '/register',
        data: {
          'nama': nama.trim(),
          'email': email.trim(),
          'nim': nim.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      ),
    );
    final token = _extractToken(res.data);
    if (token != null && token.isNotEmpty) {
      await _tokenStorage.save(token);
    }
    return AppUser.fromJson(_unwrapUser(res.data));
  }

  @override
  Future<void> logout() async {
    try {
      await guardApi(() => _dio.post<dynamic>('/logout'));
    } finally {
      await _tokenStorage.clear();
    }
  }

  @override
  Future<AppUser> updateProfile({
    required String nama,
    required String email,
  }) async {
    final res = await guardApi(
      () => _dio.put<dynamic>(
        '/profile',
        data: {'nama': nama.trim(), 'email': email.trim()},
      ),
    );
    return AppUser.fromJson(_unwrapUser(res.data));
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await guardApi(
      () => _dio.put<dynamic>(
        '/profile/password',
        data: {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': newPasswordConfirmation,
        },
      ),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final useMock = ref.watch(useMockDataProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  if (useMock) {
    return MockAuthRepository(tokenStorage);
  }
  return ApiAuthRepository(ref.watch(dioProvider), tokenStorage);
});
