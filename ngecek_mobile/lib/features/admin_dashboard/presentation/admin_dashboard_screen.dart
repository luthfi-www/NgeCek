import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/admin_dashboard_repository.dart';

/// Layar A1 — Dashboard Admin (statistik Gedung/Ruangan/Fasilitas/Laporan,
/// status laporan, dan fasilitas paling sering rusak).
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Keluar dari akun Admin?',
      message: 'Sesi admin akan diakhiri pada perangkat ini.',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (ok) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final statsAsync = ref.watch(adminDashboardStatsProvider);
    final statsData = statsAsync.asData?.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(adminDashboardStatsProvider);
          await ref.read(adminDashboardStatsProvider.future);
        },
        child: CustomScrollView(
          physics: kHeaderScrollPhysics,
          slivers: [
            SliverToBoxAdapter(
              child: ScrollableBlueHeader(
                title: 'Halo, ${user?.firstName ?? 'Admin'}',
                subtitle: 'Ringkasan data kampus.',
                large: true,
                overlapFraction: 0.48,
                badge: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    'Admin',
                    style: AppTextStyles.chip.copyWith(
                      color: AppColors.onAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                trailing: HeaderIconButton(
                  icon: Icons.logout_rounded,
                  iconSize: 22,
                  semanticLabel: 'Keluar',
                  onPressed: () => _confirmLogout(context, ref),
                ),
                overlapChild: statsData == null
                    ? null
                    : Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.apartment_rounded,
                              count: statsData.totalGedung,
                              label: 'Gedung',
                              onTap: () => context.go(AppRoutes.adminGedung),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.meeting_room_outlined,
                              count: statsData.totalRuangan,
                              label: 'Ruangan',
                              onTap: () => context.go(AppRoutes.adminRuangan),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            ...statsAsync.when(
              skipLoadingOnRefresh: false,
              loading: () => const [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: LoadingView(),
                ),
              ],
              error: (err, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState(
                    message: errorMessage(err),
                    onRetry: () => ref.invalidate(adminDashboardStatsProvider),
                  ),
                ),
              ],
              data: (stats) {
                final maxBroken = stats.fasilitasSeringRusak.isEmpty
                    ? 1
                    : stats.fasilitasSeringRusak
                          .map((e) => e.jumlah)
                          .reduce((a, b) => a > b ? a : b);

                return [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.lg,
                      AppSpacing.page,
                      AppSpacing.x6,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: ResponsiveCenter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Baris kedua statistik utama
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    icon: Icons.tv_rounded,
                                    count: stats.totalFasilitas,
                                    label: 'Fasilitas',
                                    onTap: () =>
                                        context.go(AppRoutes.adminFasilitas),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: _StatCard(
                                    icon: Icons.warning_amber_rounded,
                                    iconBg: AppColors.warningSurface,
                                    iconFg: AppColors.onAccent,
                                    count: stats.totalLaporan,
                                    label: 'Laporan',
                                    onTap: () =>
                                        context.go(AppRoutes.adminLaporan),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.x3),

                            // Status laporan
                            SectionHeader(
                              title: 'Status laporan',
                              actionLabel: 'Lihat semua',
                              onAction: () =>
                                  context.go(AppRoutes.adminLaporan),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: _ReportCountBox(
                                    count: stats.laporanMenunggu,
                                    label: 'Menunggu',
                                    background: AppColors.warningBg,
                                    foreground: AppColors.warningFg,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: _ReportCountBox(
                                    count: stats.laporanDiproses,
                                    label: 'Diproses',
                                    background: AppColors.infoBg,
                                    foreground: AppColors.infoFg,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: _ReportCountBox(
                                    count: stats.laporanSelesai,
                                    label: 'Selesai',
                                    background: AppColors.successBg,
                                    foreground: AppColors.successFg,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.x4),

                            // Fasilitas paling sering rusak
                            const Text(
                              'Fasilitas paling sering rusak',
                              style: AppTextStyles.section,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppCard(
                              padding: const EdgeInsets.all(AppSpacing.x3),
                              child: stats.fasilitasSeringRusak.isEmpty
                                  ? const Text(
                                      'Belum ada laporan kerusakan.',
                                      style: AppTextStyles.bodyMuted,
                                    )
                                  : Column(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < stats.fasilitasSeringRusak.length;
                                          i++
                                        ) ...[
                                          if (i > 0)
                                            const SizedBox(
                                              height: AppSpacing.xxl,
                                            ),
                                          _BrokenBarRow(
                                            item: stats.fasilitasSeringRusak[i],
                                            max: maxBroken,
                                          ),
                                        ],
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.onTap,
    this.iconBg = AppColors.primaryLight,
    this.iconFg = AppColors.primary,
  });

  final IconData icon;
  final int count;
  final String label;
  final VoidCallback onTap;
  final Color iconBg;
  final Color iconFg;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevated: true,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      onTap: onTap,
      child: Row(
        children: [
          IconBox(
            icon: icon,
            background: iconBg,
            foreground: iconFg,
            size: AppSizes.minTouch,
            iconSize: 22,
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: AppTextStyles.h1.copyWith(fontSize: 24, height: 1.2),
                ),
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCountBox extends StatelessWidget {
  const _ReportCountBox({
    required this.count,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final int count;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: AppTextStyles.h1.copyWith(color: foreground, height: 1.1),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.chip.copyWith(color: foreground)),
        ],
      ),
    );
  }
}

class _BrokenBarRow extends StatelessWidget {
  const _BrokenBarRow({required this.item, required this.max});

  final FasilitasRusakStat item;
  final int max;

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : (item.jumlah / max).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(
            item.namaFasilitas,
            style: AppTextStyles.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.chip),
            child: Container(
              height: 10,
              color: AppColors.cardBorder,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: ratio,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        SizedBox(
          width: 24,
          child: Text(
            '${item.jumlah}',
            textAlign: TextAlign.right,
            style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
