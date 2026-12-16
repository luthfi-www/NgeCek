import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum ButtonVariant {
  /// Biru, teks putih (aksi utama di form).
  primary,

  /// Kuning, teks navy (aksi utama di bawah layar).
  accent,

  /// Merah muda, teks merah (aksi berbahaya: keluar, hapus).
  danger,

  /// Putih dengan garis (aksi sekunder).
  outline,
}

/// Tombol utama: tinggi 54, radius 16. Menampilkan loading saat [loading] true.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border, shadow, style) = switch (variant) {
      ButtonVariant.primary => (
        AppColors.primary,
        AppColors.white,
        null,
        AppColors.shadowPrimary,
        AppTextStyles.button,
      ),
      ButtonVariant.accent => (
        AppColors.accent,
        AppColors.onAccent,
        null,
        AppColors.shadowAccent,
        AppTextStyles.buttonStrong,
      ),
      ButtonVariant.danger => (
        AppColors.dangerBg,
        AppColors.dangerFg,
        null,
        null,
        AppTextStyles.button,
      ),
      ButtonVariant.outline => (
        AppColors.surface,
        AppColors.textPrimary,
        AppColors.inputBorder,
        null,
        AppTextStyles.button,
      ),
    };

    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(AppRadius.button);

    final content = loading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: fg, size: 22),
                const SizedBox(width: AppSpacing.md),
              ],
              Flexible(
                child: Text(
                  label,
                  style: style.copyWith(color: fg),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: loading ? '$label, sedang diproses' : null,
      child: Opacity(
        opacity: enabled || loading ? 1 : 0.55,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: shadow != null && enabled
                ? [
                    BoxShadow(
                      color: shadow,
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: bg,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: border != null
                  ? BorderSide(color: border, width: 1.5)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              child: SizedBox(
                height: AppSizes.buttonHeight,
                width: expand ? double.infinity : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x5,
                  ),
                  child: Center(child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Area tombol yang menempel di bawah layar (di atas bottom nav).
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// Tombol ikon persegi kecil (edit/hapus) di kartu daftar admin. Minimal 44x44.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.danger = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final bg = danger ? AppColors.dangerBg : AppColors.primaryLight;
    final fg = danger ? AppColors.dangerFg : AppColors.primary;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.input),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.input),
          onTap: onPressed,
          child: SizedBox(
            width: AppSizes.minTouch,
            height: AppSizes.minTouch,
            child: Icon(icon, color: fg, size: 22),
          ),
        ),
      ),
    );
  }
}
