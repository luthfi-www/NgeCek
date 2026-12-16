import 'package:flutter_riverpod/flutter_riverpod.dart';

/// SATU saklar untuk memilih sumber data seluruh aplikasi.
///
/// false = ApiRepository (terhubung langsung ke Laravel + MySQL via dio) [DEFAULT]
/// true  = MockRepository (data dummy di memori, tanpa backend)
///
/// Untuk menjalankan mode dummy tanpa backend:
///   flutter run --dart-define=USE_MOCK=true
const bool kUseMockData = bool.fromEnvironment('USE_MOCK', defaultValue: false);

final useMockDataProvider = Provider<bool>((ref) => kUseMockData);
