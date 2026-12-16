import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_card.dart';

/// Physics standar untuk layar dengan [ScrollableBlueHeader]:
/// mempertahankan efek bounce/overscroll di semua platform dan tetap aktif
/// untuk [RefreshIndicator] meskipun konten pendek.
const ScrollPhysics kHeaderScrollPhysics = BouncingScrollPhysics(
  parent: AlwaysScrollableScrollPhysics(),
);

/// Spesifikasi lingkaran dekoratif di latar header biru.
class HeaderDecorCircle {
  const HeaderDecorCircle({
    required this.size,
    this.top,
    this.bottom,
    this.left,
    this.right,
    this.color = AppColors.headerCircle,
  });

  final double size;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final Color color;
}

/// Header biru yang ikut bergerak bersama konten di dalam [CustomScrollView]
/// (dibungkus [SliverToBoxAdapter]).
///
/// Tinggi latar biru dihitung otomatis dari tinggi intrinsik isi header
/// ditambah proporsi [overlapFraction] dari [overlapChild] (bila ada), tanpa
/// tinggi angka tetap (`Positioned(height: ...)`) ataupun `Transform.translate`.
/// Saat ditarik ke bawah pada posisi paling atas (overscroll/bounce), ekstensi
/// warna biru di atas `y = 0` menjaga area atas tetap biru tanpa celah putih.
class ScrollableBlueHeader extends StatelessWidget {
  const ScrollableBlueHeader({
    super.key,
    this.title,
    this.subtitle,
    this.large = true,
    this.badge,
    this.trailing,
    this.bottom,
    this.customHeader,
    this.overlapChild,
    this.overlapFraction = 0.42,
    this.decorCircles = _defaultDecorCircles,
    this.includeTopSafeArea = true,
    this.headerPadding,
  }) : _overlapOnly = false;

  /// Varian khusus bila bar tombol kembali (`AppHeader`) tetap menempel di atas,
  /// sementara kartu ringkasan di bawahnya tetap bertumpuk (overlap) dengan
  /// latar biru yang ikut tergulir bersama konten.
  const ScrollableBlueHeader.overlapOnly({
    super.key,
    required Widget this.overlapChild,
    this.overlapFraction = 0.36,
  }) : title = null,
       subtitle = null,
       large = false,
       badge = null,
       trailing = null,
       bottom = null,
       customHeader = null,
       decorCircles = const [],
       includeTopSafeArea = false,
       headerPadding = null,
       _overlapOnly = true;

  static const List<HeaderDecorCircle> _defaultDecorCircles = [
    HeaderDecorCircle(size: 190, top: -70, right: -40),
  ];

  final String? title;
  final String? subtitle;

  /// Judul besar (26px) seperti di Beranda; bila false memakai 20-22px.
  final bool large;

  /// Pill/lencana opsional di atas judul (mis. pill kuning "Admin").
  final Widget? badge;

  /// Aksi di sisi kanan header (mis. tombol lonceng notifikasi atau keluar).
  final Widget? trailing;

  /// Konten tambahan di bawah baris judul di dalam area biru (mis. switcher tab).
  final Widget? bottom;

  /// Konten header kustom bila susunannya berbeda (mis. avatar terpusat di Profil).
  final Widget? customHeader;

  /// Kartu/widget yang bertumpuk pada batas bawah latar biru.
  final Widget? overlapChild;

  /// Proporsi tinggi [overlapChild] (0.0 - 1.0) yang ditutupi latar biru.
  final double overlapFraction;

  /// Daftar lingkaran dekoratif yang dipotong rapi di batas area biru.
  final List<HeaderDecorCircle> decorCircles;

  /// Tambahkan padding `MediaQuery.padding.top` untuk status bar.
  final bool includeTopSafeArea;

  /// Override padding area konten header biru bila diperlukan.
  final EdgeInsetsGeometry? headerPadding;

  final bool _overlapOnly;

  @override
  Widget build(BuildContext context) {
    final topInset = includeTopSafeArea ? MediaQuery.paddingOf(context).top : 0.0;
    final clampedOverlap = overlapFraction.clamp(0.0, 1.0);

    final Widget headerSection = _overlapOnly
        ? const SizedBox(height: AppSpacing.xs)
        : Padding(
            padding:
                headerPadding ??
                EdgeInsets.fromLTRB(
                  AppSpacing.x6,
                  topInset + (large ? AppSpacing.x7 : AppSpacing.x5),
                  AppSpacing.x6,
                  overlapChild != null
                      ? AppSpacing.x6
                      : (large ? AppSpacing.x7 : AppSpacing.x6),
                ),
            child: customHeader ?? _buildStandardHeader(),
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Ekstensi atas agar saat overscroll/bounce ditarik ke bawah,
          // area di atas header tetap berwarna biru solid tanpa celah putih.
          const Positioned(
            top: -1000,
            left: 0,
            right: 0,
            height: 1002,
            child: ColoredBox(color: AppColors.primary),
          ),

          // Latar biru + lingkaran dekoratif terpotong rapi secara horizontal.
          Positioned.fill(
            child: ClipRect(
              child: ColoredBox(
                color: AppColors.primary,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    for (final c in decorCircles)
                      Positioned(
                        top: c.top,
                        bottom: c.bottom,
                        left: c.left,
                        right: c.right,
                        child: ExcludeSemantics(
                          child: Container(
                            width: c.size,
                            height: c.size,
                            decoration: BoxDecoration(
                              color: c.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Kolom penentu tinggi intrinsik: isi header + kartu overlap (bila ada).
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              headerSection,
              if (overlapChild != null)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Tutup bagian bawah kartu dengan warna latar halaman (#F4F8FF)
                    // sehingga biru hanya menutupi proporsi [overlapFraction] teratas.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: -2,
                      child: FractionallySizedBox(
                        alignment: Alignment.bottomCenter,
                        heightFactor: 1 - clampedOverlap,
                        child: const ColoredBox(color: AppColors.background),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.page,
                      ),
                      child: ResponsiveCenter(child: overlapChild!),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStandardHeader() {
    final titleStyle = large
        ? AppTextStyles.h1.copyWith(color: AppColors.white)
        : AppTextStyles.headerTitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (badge != null) ...[
                    badge!,
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (title != null)
                    Semantics(
                      header: true,
                      child: Text(title!, style: titleStyle),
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
    );
  }
}
