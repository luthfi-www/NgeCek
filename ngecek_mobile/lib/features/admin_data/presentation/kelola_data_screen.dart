import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../data/admin_data_repository.dart';

/// Layar A2 — Kelola Data Master (Gedung, Ruangan, Fasilitas, Mata Kuliah).
class KelolaDataScreen extends ConsumerWidget {
  const KelolaDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gedungCount = ref.watch(adminGedungListProvider).asData?.value.length;
    final ruanganCount =
        ref.watch(adminRuanganListProvider).asData?.value.length;
    final fasilitasCount =
        ref.watch(adminFasilitasListProvider).asData?.value.length;
    final mkCount = ref.watch(adminMataKuliahListProvider).asData?.value.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: kHeaderScrollPhysics,
        slivers: [
          const SliverToBoxAdapter(
            child: ScrollableBlueHeader(
              title: 'Kelola Data',
              subtitle: 'Pilih data yang mau dikelola.',
              large: true,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.page),
            sliver: SliverToBoxAdapter(
              child: ResponsiveCenter(
                child: Column(
                  children: [
                    _DataMenuCard(
                      icon: Icons.apartment_rounded,
                      title: 'Gedung',
                      count: gedungCount,
                      onTap: () => context.push(AppRoutes.adminGedung),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _DataMenuCard(
                      icon: Icons.meeting_room_outlined,
                      title: 'Ruangan',
                      count: ruanganCount,
                      onTap: () => context.push(AppRoutes.adminRuangan),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _DataMenuCard(
                      icon: Icons.tv_rounded,
                      title: 'Fasilitas',
                      count: fasilitasCount,
                      onTap: () => context.push(AppRoutes.adminFasilitas),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _DataMenuCard(
                      icon: Icons.menu_book_rounded,
                      title: 'Mata Kuliah',
                      count: mkCount,
                      onTap: () => context.push(AppRoutes.adminMataKuliah),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DataMenuCard extends StatelessWidget {
  const _DataMenuCard({
    required this.icon,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.cardLarge,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x3,
        vertical: AppSpacing.x4,
      ),
      onTap: onTap,
      child: Row(
        children: [
          IconBox(icon: icon),
          const SizedBox(width: AppSpacing.xxl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                const SizedBox(height: 2),
                Text(
                  count != null ? '$count data' : 'Memuat...',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.iconInactive,
          ),
        ],
      ),
    );
  }
}
