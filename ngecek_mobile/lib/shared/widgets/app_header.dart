import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Header biru dengan lingkaran dekoratif di pojok kanan atas.
///
/// Dipakai di hampir semua layar. Bisa berisi tombol kembali, judul,
/// subjudul, aksi di kanan ([trailing]), dan konten tambahan di bawah ([bottom]).
/// [extraBottomPadding] dipakai bila ada kartu yang "menumpuk" header
/// (Beranda, Detail Ruangan).
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.onBack,
    this.backLabel = 'Kembali',
    this.trailing,
    this.bottom,
    this.large = false,
    this.extraBottomPadding = 0,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final String backLabel;
  final Widget? trailing;
  final Widget? bottom;

  /// Judul besar (26px) seperti di Beranda; default 20px.
  final bool large;
  final double extraBottomPadding;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final titleStyle = large
        ? AppTextStyles.h1.copyWith(color: AppColors.white)
        : AppTextStyles.headerTitle;

    return Container(
      width: double.infinity,
      color: AppColors.primary,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const Positioned(
            top: -80,
            right: -50,
            child: _DecorCircle(size: 190),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              topInset + (large ? AppSpacing.x7 : AppSpacing.x5),
              AppSpacing.page,
              (large ? AppSpacing.x7 : 22) + extraBottomPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (showBack) ...[
                      HeaderIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        iconSize: 20,
                        semanticLabel: backLabel,
                        onPressed: onBack ?? () => Navigator.maybePop(context),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(title, style: titleStyle),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              subtitle!,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.white,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: AppSpacing.xl),
                      trailing!,
                    ],
                  ],
                ),
                if (bottom != null) ...[
                  const SizedBox(height: AppSpacing.x3),
                  bottom!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.headerCircle,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Tombol bulat 48x48 di header (kembali, notifikasi, dll).
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.showBadge = false,
    this.iconSize = 24,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final bool showBadge;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AppColors.headerCircle,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: AppSizes.headerButton,
            height: AppSizes.headerButton,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: AppColors.white, size: iconSize),
                if (showBadge)
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.headerCircle,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill putih di dalam header (ringkasan filter pencarian).
class HeaderPill extends StatelessWidget {
  const HeaderPill({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.chip),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.chipHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.md,
            ),
            child: Text(label, style: AppTextStyles.pill),
          ),
        ),
      ),
    );
  }
}
