import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/state_views.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/notification_repository.dart';

/// Layar 9 — Notifikasi Mahasiswa.
class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    try {
      await ref
          .read(notificationRepositoryProvider)
          .markAllAsRead(userId: user.id);
      ref.invalidate(notificationsProvider);
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, errorMessage(e), error: true);
      }
    }
  }

  Future<void> _openNotification(
    BuildContext context,
    WidgetRef ref,
    NotifikasiItem item,
  ) async {
    if (!item.dibaca) {
      try {
        await ref.read(notificationRepositoryProvider).markAsRead(item.id);
        ref.invalidate(notificationsProvider);
      } catch (_) {}
    }
    if (context.mounted) {
      context.go(AppRoutes.reports);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Notifikasi',
            showBack: true,
            backLabel: 'Kembali',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.profile);
              }
            },
          ),
          Expanded(
            child: AsyncValueView<List<NotifikasiItem>>(
              value: notifsAsync,
              onRetry: () => ref.invalidate(notificationsProvider),
              isEmpty: (l) => l.isEmpty,
              empty: const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'Belum ada notifikasi',
                message: 'Pembaruan status laporan Anda akan muncul di sini.',
              ),
              data: (items) {
                final unread = items.where((n) => !n.dibaca).toList();
                final read = items.where((n) => n.dibaca).toList();

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(notificationsProvider);
                    await ref.read(notificationsProvider.future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.xl,
                      AppSpacing.page,
                      AppSpacing.x6,
                    ),
                    children: [
                      ResponsiveCenter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (unread.isNotEmpty) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Baru',
                                    style: AppTextStyles.titleSmall,
                                  ),
                                  TextButton(
                                    onPressed: () => _markAll(context, ref),
                                    child: const Text(
                                      'Tandai semua dibaca',
                                      style: AppTextStyles.link,
                                    ),
                                  ),
                                ],
                              ),
                              for (var i = 0; i < unread.length; i++) ...[
                                if (i > 0)
                                  const SizedBox(height: AppSpacing.lg),
                                _NotificationTile(
                                  item: unread[i],
                                  onTap: () => _openNotification(
                                    context,
                                    ref,
                                    unread[i],
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.x3),
                            ],
                            if (read.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: AppSpacing.md,
                                ),
                                child: Text(
                                  'Sebelumnya',
                                  style: AppTextStyles.titleSmall,
                                ),
                              ),
                              for (var i = 0; i < read.length; i++) ...[
                                if (i > 0)
                                  const SizedBox(height: AppSpacing.lg),
                                _NotificationTile(
                                  item: read[i],
                                  onTap: () =>
                                      _openNotification(context, ref, read[i]),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final NotifikasiItem item;
  final VoidCallback onTap;

  (IconData, Color, Color) _visuals() {
    final lower = item.judul.toLowerCase();
    if (!item.dibaca) {
      return (
        Icons.warning_amber_rounded,
        AppColors.accent,
        AppColors.onAccent,
      );
    }
    if (lower.contains('selesai')) {
      return (
        Icons.check_circle_outline_rounded,
        AppColors.successBg,
        AppColors.successFg,
      );
    }
    if (lower.contains('verifikasi')) {
      return (Icons.check_rounded, AppColors.primaryLight, AppColors.primary);
    }
    return (
      Icons.arrow_forward_rounded,
      AppColors.primaryLight,
      AppColors.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (icon, boxBg, boxFg) = _visuals();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      borderColor: item.dibaca
          ? AppColors.cardBorder
          : AppColors.activeCardBorder,
      borderWidth: item.dibaca ? 1 : 1.5,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(
            icon: icon,
            background: boxBg,
            foreground: boxFg,
            size: AppSizes.minTouch,
            iconSize: 22,
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.judul,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.pesan,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Fmt.relative(item.createdAt),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          if (!item.dibaca) ...[
            const SizedBox(width: AppSpacing.md),
            Semantics(
              label: 'Belum dibaca',
              child: Container(
                margin: const EdgeInsets.only(top: 4),
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
