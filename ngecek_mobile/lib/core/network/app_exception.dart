import 'package:dio/dio.dart';

/// Error aplikasi dengan pesan berbahasa Indonesia yang siap ditampilkan ke user.
class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.fieldErrors});

  final String message;
  final int? statusCode;

  /// Error validasi per field dari Laravel (HTTP 422), mis. {'email': ['Email sudah dipakai.']}.
  final Map<String, List<String>>? fieldErrors;

  bool get isUnauthorized => statusCode == 401;

  /// Ambil pesan error untuk satu field (untuk ditampilkan di bawah input).
  String? fieldError(String field) => fieldErrors?[field]?.first;

  /// Ubah error dari dio menjadi pesan yang mudah dipahami.
  factory AppException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const AppException(
          'Server terlalu lama merespons. Periksa koneksi internet Anda lalu coba lagi.',
        );
      case DioExceptionType.connectionError:
        return const AppException(
          'Tidak dapat terhubung ke server. Pastikan internet aktif dan server berjalan.',
        );
      case DioExceptionType.cancel:
        return const AppException('Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
        return const AppException('Sertifikat keamanan server tidak valid.');
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      case DioExceptionType.unknown:
        return const AppException(
          'Terjadi kesalahan yang tidak diketahui. Coba lagi nanti.',
        );
    }
  }

  static AppException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final data = response?.data;
    String? serverMessage;
    Map<String, List<String>>? fieldErrors;

    if (data is Map) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) serverMessage = msg;
      final errors = data['errors'];
      if (errors is Map) {
        fieldErrors = errors.map(
          (key, value) => MapEntry(
            key.toString(),
            value is List
                ? value.map((v) => v.toString()).toList()
                : [value.toString()],
          ),
        );
      }
    }

    switch (status) {
      case 400:
        return AppException(
          serverMessage ?? 'Permintaan tidak valid.',
          statusCode: status,
        );
      case 401:
        return AppException(
          serverMessage ?? 'Sesi Anda berakhir. Silakan masuk kembali.',
          statusCode: status,
        );
      case 403:
        return AppException(
          'Anda tidak memiliki akses untuk melakukan tindakan ini.',
          statusCode: status,
        );
      case 404:
        return AppException('Data tidak ditemukan.', statusCode: status);
      case 409:
        return AppException(
          serverMessage ?? 'Data bentrok dengan data lain.',
          statusCode: status,
        );
      case 413:
        return AppException(
          'Ukuran file terlalu besar.',
          statusCode: status,
        );
      case 422:
        final first = fieldErrors?.values
            .expand((list) => list)
            .cast<String?>()
            .firstWhere((m) => m != null && m.isNotEmpty, orElse: () => null);
        return AppException(
          first ?? serverMessage ?? 'Data yang dikirim tidak valid.',
          statusCode: status,
          fieldErrors: fieldErrors,
        );
      case 429:
        return AppException(
          'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
          statusCode: status,
        );
      default:
        if (status != null && status >= 500) {
          return AppException(
            'Terjadi kesalahan di server. Coba lagi nanti.',
            statusCode: status,
          );
        }
        return AppException(
          serverMessage ?? 'Terjadi kesalahan. Coba lagi.',
          statusCode: status,
        );
    }
  }

  @override
  String toString() => message;
}

/// Ambil pesan yang ramah dari error apa pun (dipakai di layar).
String errorMessage(Object error) {
  if (error is AppException) return error.message;
  if (error is DioException) return AppException.fromDio(error).message;
  return 'Terjadi kesalahan. Coba lagi.';
}
