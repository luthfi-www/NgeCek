import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Kartu putih berborder (radius 20). Bisa diketuk bila [onTap] diisi.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.x3),
    this.radius = AppRadius.card,
    this.color = AppColors.surface,
    this.borderColor = AppColors.cardBorder,
    this.borderWidth = 1,
    this.elevated = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final Color borderColor;
  final double borderWidth;

  /// Bayangan biru lembut (kartu utama yang menumpuk header).
  final bool elevated;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: elevated
          ? BorderSide.none
          : BorderSide(color: borderColor, width: borderWidth),
    );
    Widget card = Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (elevated) {
      card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowCard,
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: card,
      );
    }
    if (semanticLabel != null) {
      card = Semantics(
        button: onTap != null,
        label: semanticLabel,
        child: card,
      );
    }
    return card;
  }
}

/// Kotak ikon 48x48 (radius 15) di kiri kartu.
class IconBox extends StatelessWidget {
  const IconBox({
    super.key,
    required this.icon,
    this.background = AppColors.primaryLight,
    this.foreground = AppColors.primary,
    this.size = AppSizes.iconBox,
    this.iconSize = 24,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.iconBox),
        ),
        child: Icon(icon, color: foreground, size: iconSize),
      ),
    );
  }
}

/// Judul bagian + tautan aksi di kanan ("Ruangan tersedia sekarang" · "Lihat semua").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTextStyles.section),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            ),
            child: Text(actionLabel!, style: AppTextStyles.link),
          ),
      ],
    );
  }
}

/// Membatasi lebar konten di layar lebar (tablet) agar tetap nyaman dibaca.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: child,
      ),
    );
  }
}
