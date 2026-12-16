import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notification/data/notification_repository.dart';

/// Layar 8 — Profil Mahasiswa.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: 'Anda perlu masuk kembali untuk mengecek ruangan atau melapor.',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (confirmed) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final notifsAsync = ref.watch(notificationsProvider);
    final unreadCount =
        notifsAsync.asData?.value.where((n) => !n.dibaca).length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: kHeaderScrollPhysics,
        slivers: [
          SliverToBoxAdapter(
            child: ScrollableBlueHeader(
              overlapFraction: 0.36,
              decorCircles: const [
                HeaderDecorCircle(size: 200, top: -80, left: -60),
                HeaderDecorCircle(size: 110, top: 40, right: -30),
              ],
              customHeader: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 4),
                      ),
                      child: Text(
                        user?.initial ?? 'M',
                        style: AppTextStyles.display,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Semantics(
                      header: true,
                      child: Text(
                        user?.nama ?? '-',
                        style: AppTextStyles.headerTitle.copyWith(fontSize: 22),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? '-',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxl,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        user?.role.label ?? 'Mahasiswa',
                        style: AppTextStyles.chip.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              overlapChild: AppCard(
                elevated: true,
                radius: AppRadius.panel,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x4,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    _ProfileInfoRow(
                      label: 'Nama',
                      value: user?.nama ?? '-',
                      showBorder: true,
                    ),
                    _ProfileInfoRow(
                      label: 'Email',
                      value: user?.email ?? '-',
                      showBorder: true,
                    ),
                    _ProfileInfoRow(
                      label: 'NIM',
                      value: user?.nim ?? '-',
                      showBorder: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.xxl,
              AppSpacing.page,
              AppSpacing.x6,
            ),
            sliver: SliverToBoxAdapter(
              child: ResponsiveCenter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Kartu menu aksi
                    AppCard(
                      radius: AppRadius.panel,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          _ProfileMenuTile(
                            icon: Icons.person_outline_rounded,
                            label: 'Ubah profil',
                            onTap: () => context.push(AppRoutes.editProfile),
                          ),
                          _ProfileMenuTile(
                            icon: Icons.lock_outline_rounded,
                            label: 'Ubah kata sandi',
                            onTap: () => context.push(AppRoutes.changePassword),
                          ),
                          _ProfileMenuTile(
                            icon: Icons.notifications_none_rounded,
                            label: 'Notifikasi',
                            badgeCount: unreadCount,
                            onTap: () => context.push(AppRoutes.notifications),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Tombol keluar bergaris merah sesuai desain
                    Material(
                      color: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        side: const BorderSide(
                          color: AppColors.logoutBorder,
                          width: 2,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        onTap: () => _confirmLogout(context, ref),
                        child: SizedBox(
                          height: AppSizes.buttonHeight,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.logout_rounded,
                                color: AppColors.dangerFg,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Text(
                                'Keluar',
                                style: AppTextStyles.buttonStrong.copyWith(
                                  color: AppColors.dangerFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.label,
    required this.value,
    required this.showBorder,
  });

  final String label;
  final String value;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      width: double.infinity,
      decoration: BoxDecoration(
        border: showBorder
            ? const Border(bottom: BorderSide(color: AppColors.cardBorder))
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.input.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.button),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppSpacing.xl),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.input.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (badgeCount > 0) ...[
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 22,
                    minHeight: 22,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTextStyles.chip.copyWith(color: AppColors.white),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.iconInactive,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
