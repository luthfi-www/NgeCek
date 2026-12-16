import 'package:flutter/foundation.dart';

/// Konfigurasi alamat API Laravel.
///
/// - Emulator Android default: `http://10.0.2.2:8000/api`
/// - Web (Chrome) default:     `http://localhost:8000/api`
/// - Bisa dioverride kapan saja:
///   `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api`
abstract final class ApiConstants {
  static const _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    return kIsWeb ? 'http://localhost:8000/api' : 'http://10.0.2.2:8000/api';
  }

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 20);

  /// Mengubah path foto relatif dari Laravel (`laporan/foto.jpg` atau `storage/laporan/foto.jpg`)
  /// menjadi URL penuh agar bisa ditampilkan lewat `Image.network`.
  static String resolveStorageUrl(String path) {
    if (path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:') ||
        path.startsWith('mock://')) {
      return path;
    }
    final current = baseUrl;
    final origin = current.endsWith('/api')
        ? current.substring(0, current.length - 4)
        : current;
    final clean = path.startsWith('/') ? path.substring(1) : path;
    if (clean.startsWith('storage/')) {
      return '$origin/$clean';
    }
    return '$origin/storage/$clean';
  }
}
