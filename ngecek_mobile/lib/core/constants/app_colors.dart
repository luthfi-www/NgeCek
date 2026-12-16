import 'package:material_ui/material_ui.dart';

/// Palet warna NgeCek. Semua widget mengambil warna dari sini (jangan hardcode).
/// Nilai diambil dari design/html.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF1D64F2);
  static const headerCircle = Color(0xFF3D7BF5);
  static const primaryLight = Color(0xFFEAF2FF);
  static const accent = Color(0xFFFFC83D);
  static const onAccent = Color(0xFF0F2A5C);

  // Permukaan
  static const background = Color(0xFFF4F8FF);
  static const surface = Color(0xFFFFFFFF);
  static const white = Color(0xFFFFFFFF);

  // Teks & ikon
  static const textPrimary = Color(0xFF0F2A5C);
  static const textSecondary = Color(0xFF4A5B7D);

  /// Teks redup / placeholder / ikon nonaktif (dipakai luas di desain).
  static const textMuted = Color(0xFF5B6B8C);
  static const iconInactive = Color(0xFF5B6B8C);

  // Garis & aksen kartu aktif
  static const cardBorder = Color(0xFFE3ECFA);
  static const inputBorder = Color(0xFFC9DBF8);
  static const activeCardBorder = Color(0xFF9DBBF7);
  static const dashedBorder = Color(0xFF7FA6F5);
  static const photoPlaceholder = Color(0xFFD6E6FF);
  static const logoutBorder = Color(0xFFE5484D);

  // Jadwal berlangsung (kartu merah lembut di Detail Ruangan)
  static const ongoingSurface = Color(0xFFFFF4F4);
  static const ongoingBorder = Color(0xFFF5B5B5);

  // Chip nonaktif
  static const inactiveBg = Color(0xFFE6ECF5);
  static const inactiveFg = Color(0xFF3A4A68);

  // Banner peringatan (kartu "Ada fasilitas rusak?")
  static const warningSurface = Color(0xFFFFF1C2);
  static const warningBorder = Color(0xFFFFE08A);
  static const warningText = Color(0xFF5B4A1A);

  // Chip status (background / teks)
  static const successBg = Color(0xFFDDF7E6);
  static const successFg = Color(0xFF14783A);
  static const warningBg = Color(0xFFFFF1CC);
  static const warningFg = Color(0xFF8A4B00);
  static const dangerBg = Color(0xFFFFE3E3);
  static const dangerFg = Color(0xFFB42318);
  static const infoBg = Color(0xFFDCE8FF);
  static const infoFg = Color(0xFF0B3FA8);
  static const tealBg = Color(0xFFD9F3F5);
  static const tealFg = Color(0xFF0B5D66);

  // Bayangan
  static const shadowPrimary = Color(0x471D64F2); // rgba(29,100,242,0.28)
  static const shadowCard = Color(0x241D64F2); // rgba(29,100,242,0.14)
  static const shadowDark = Color(0x380F2A5C); // rgba(15,42,92,0.22)
  static const shadowAccent = Color(0x40FFC83D);
}
