/// Validator form sisi klien. Mengembalikan pesan error (Bahasa Indonesia) atau null.
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? required(String? value, {String field = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) return '$field wajib diisi.';
    return null;
  }

  static String? email(String? value) {
    final req = required(value, field: 'Email');
    if (req != null) return req;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? password(String? value, {String field = 'Kata sandi'}) {
    final req = required(value, field: field);
    if (req != null) return req;
    if (value!.length < 8) return '$field minimal 8 karakter.';
    return null;
  }

  static String? maxLength(String? value, int max, {String field = 'Kolom'}) {
    if (value != null && value.trim().length > max) {
      return '$field maksimal $max karakter.';
    }
    return null;
  }

  static String? positiveInt(String? value, {String field = 'Nilai'}) {
    final req = required(value, field: field);
    if (req != null) return req;
    final n = int.tryParse(value!.trim());
    if (n == null) return '$field harus berupa angka.';
    if (n <= 0) return '$field harus lebih dari 0.';
    return null;
  }

  /// Gabungkan beberapa validator; error pertama yang ditemukan dikembalikan.
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final v in validators) {
        final result = v(value);
        if (result != null) return result;
      }
      return null;
    };
  }
}
