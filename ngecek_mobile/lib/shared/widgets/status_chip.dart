import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Nada warna chip status.
enum StatusTone {
  /// Hijau: Tersedia, Selesai, Baik.
  success(AppColors.successBg, AppColors.successFg),

  /// Kuning: Menunggu, Terjadwal, Perbaikan, Perubahan.
  warning(AppColors.warningBg, AppColors.warningFg),

  /// Merah: Sedang digunakan, Ditolak, Rusak, Pembatalan.
  danger(AppColors.dangerBg, AppColors.dangerFg),

  /// Biru: Diproses, Pengganti.
  info(AppColors.infoBg, AppColors.infoFg),

  /// Toska: Diverifikasi.
  teal(AppColors.tealBg, AppColors.tealFg),

  /// Abu-biru netral (Nonaktif).
  neutral(AppColors.inactiveBg, AppColors.inactiveFg);

  const StatusTone(this.background, this.foreground);
  final Color background;
  final Color foreground;
}

/// Chip berbentuk pill untuk status (laporan, ketersediaan, kondisi, jenis jadwal).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: AppTextStyles.chip.copyWith(color: tone.foreground),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
