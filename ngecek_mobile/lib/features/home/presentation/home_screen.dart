import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notification/data/notification_repository.dart';
import '../../report/data/report_repository.dart';
import '../../room/data/room_repository.dart';
import '../../search/presentation/search_filter_provider.dart';

/// Layar 2 — Beranda Mahasiswa.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    SearchFilter filter,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: filter.tanggal,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028),
    );
    if (picked != null) {
      ref
          .read(searchFilterProvider.notifier)
          .update(filter.copyWith(tanggal: picked));
    }
  }

  Future<void> _pickTimeRange(
    BuildContext context,
    WidgetRef ref,
    SearchFilter filter,
  ) async {
    final start = await showTimePicker(
      context: context,
      initialTime: filter.jamMulai,
      helpText: 'Pilih Jam Mulai',
    );
    if (start == null || !context.mounted) return;

    final end = await showTimePicker(
      context: context,
      initialTime: filter.jamSelesai,
      helpText: 'Pilih Jam Selesai',
    );
    if (end == null || !context.mounted) return;

    if (end.minutes <= start.minutes) {
      showAppSnackBar(
        context,
        'Jam selesai harus lebih besar dari jam mulai.',
        error: true,
      );
      return;
    }
    ref
        .read(searchFilterProvider.notifier)
        .update(filter.copyWith(jamMulai: start, jamSelesai: end));
  }

  Future<void> _pickGedung(
    BuildContext context,
    WidgetRef ref,
    SearchFilter filter,
    List<Gedung> gedungList,
  ) async {
    final options = <Gedung?>[null, ...gedungList];
    final chosen = await showModalBottomSheet<(bool, Gedung?)>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.md,
              ),
              child: Text('Pilih Gedung', style: AppTextStyles.section),
            ),
            for (final opt in options)
              ListTile(
                minTileHeight: 52,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                title: Text(
                  opt?.namaGedung ?? 'Semua gedung',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: opt?.id == filter.gedung?.id
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(ctx).pop((true, opt)),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && chosen.$1) {
      ref.read(searchFilterProvider.notifier).update(
        chosen.$2 == null
            ? filter.copyWith(clearGedung: true)
            : filter.copyWith(gedung: chosen.$2),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final filter = ref.watch(searchFilterProvider);
    final gedungAsync = ref.watch(gedungListProvider);
    final availableAsync = ref.watch(availableNowRoomsProvider);
    final notifsAsync = ref.watch(notificationsProvider);
    final myReportsAsync = ref.watch(myReportsProvider);

    final unreadCount =
        notifsAsync.asData?.value.where((n) => !n.dibaca).length ?? 0;
    final latestReport = myReportsAsync.asData?.value.firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(availableNowRoomsProvider);
          ref.invalidate(notificationsProvider);
          ref.invalidate(myReportsProvider);
          await ref.read(availableNowRoomsProvider.future);
        },
        child: CustomScrollView(
          physics: kHeaderScrollPhysics,
          slivers: [
            SliverToBoxAdapter(
              child: ScrollableBlueHeader(
                title: 'Halo, ${user?.firstName ?? 'Mahasiswa'}!',
                subtitle: 'Mau cari ruangan di mana hari ini?',
                large: true,
                overlapFraction: 0.45,
                trailing: HeaderIconButton(
                  icon: Icons.notifications_none_rounded,
                  semanticLabel: unreadCount > 0
                      ? 'Notifikasi, ada $unreadCount baru'
                      : 'Notifikasi',
                  showBadge: unreadCount > 0,
                  onPressed: () => context.push(AppRoutes.notifications),
                ),
                overlapChild: AppCard(
                  elevated: true,
                  radius: AppRadius.panel,
                  padding: const EdgeInsets.all(AppSpacing.x4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Cari ruangan kosong',
                        style: AppTextStyles.cardTitle,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        children: [
                          Expanded(
                            child: PickerField(
                              text: Fmt.dayShort(filter.tanggal),
                              icon: Icons.calendar_today_outlined,
                              semanticLabel: 'Pilih tanggal',
                              onTap: () => _pickDate(context, ref, filter),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: PickerField(
                              text: Fmt.timeRange(
                                filter.jamMulai,
                                filter.jamSelesai,
                              ),
                              icon: Icons.access_time_rounded,
                              semanticLabel: 'Pilih jam',
                              onTap: () => _pickTimeRange(context, ref, filter),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PickerField(
                        text: filter.gedung?.namaGedung ?? 'Semua gedung',
                        icon: Icons.apartment_rounded,
                        showChevron: true,
                        semanticLabel: 'Pilih gedung',
                        onTap: () => _pickGedung(
                          context,
                          ref,
                          filter,
                          gedungAsync.asData?.value ?? const [],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: 'Cari Ruangan',
                        variant: ButtonVariant.accent,
                        onPressed: () => context.go(AppRoutes.searchResults),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.x4,
                AppSpacing.page,
                AppSpacing.x6,
              ),
              sliver: SliverToBoxAdapter(
                child: ResponsiveCenter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Seksi ruangan tersedia sekarang
                      SectionHeader(
                        title: 'Ruangan tersedia sekarang',
                        actionLabel: 'Lihat semua',
                        onAction: () => context.go(AppRoutes.search),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AsyncValueView<List<RuanganKetersediaan>>(
                        value: availableAsync,
                        onRetry: () =>
                            ref.invalidate(availableNowRoomsProvider),
                        isEmpty: (list) => list.isEmpty,
                        empty: const AppCard(
                          child: Text(
                            'Belum ada ruangan yang kosong saat ini.',
                            style: AppTextStyles.bodyMuted,
                          ),
                        ),
                        data: (rooms) => Column(
                          children: [
                            for (var i = 0; i < rooms.length; i++) ...[
                              if (i > 0) const SizedBox(height: AppSpacing.lg),
                              _AvailableRoomTile(
                                item: rooms[i],
                                onTap: () => context.push(
                                  AppRoutes.roomDetail(rooms[i].ruangan.id),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x4),

                      // Banner lapor kerusakan
                      AppCard(
                        color: AppColors.warningSurface,
                        borderColor: AppColors.warningBorder,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl,
                          vertical: AppSpacing.xxl,
                        ),
                        onTap: () => context.go(AppRoutes.createReport),
                        child: Row(
                          children: [
                            const IconBox(
                              icon: Icons.warning_amber_rounded,
                              background: AppColors.accent,
                              foreground: AppColors.onAccent,
                            ),
                            const SizedBox(width: AppSpacing.xl),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Ada fasilitas rusak?',
                                    style: AppTextStyles.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Laporkan, kami teruskan ke admin.',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.warningText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.onAccent,
                            ),
                          ],
                        ),
                      ),

                      if (latestReport != null) ...[
                        const SizedBox(height: AppSpacing.xxl),
                        AppCard(
                          radius: AppRadius.tile,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl,
                            vertical: AppSpacing.xxl,
                          ),
                          onTap: () => context.go(AppRoutes.reports),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Text(
                                  'Laporan ${latestReport.namaFasilitas.toLowerCase()} ${latestReport.kodeRuangan} ${_statusPhrase(latestReport.status)}',
                                  style: AppTextStyles.bodySmallStrong,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Text(
                                Fmt.relative(latestReport.createdAt),
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusPhrase(StatusLaporan status) => switch (status) {
    StatusLaporan.menunggu => 'menunggu verifikasi',
    StatusLaporan.diverifikasi => 'sudah diverifikasi',
    StatusLaporan.diproses => 'sedang diproses',
    StatusLaporan.selesai => 'sudah selesai',
    StatusLaporan.ditolak => 'ditolak',
  };
}

class _AvailableRoomTile extends StatelessWidget {
  const _AvailableRoomTile({required this.item, required this.onTap});

  final RuanganKetersediaan item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = item.ruangan;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxl,
      ),
      onTap: onTap,
      child: Row(
        children: [
          const IconBox(icon: Icons.apartment_rounded),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.kodeRuangan, style: AppTextStyles.cardTitle),
                const SizedBox(height: 2),
                Text(
                  '${r.namaGedung} · ${r.kapasitas} kursi',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          StatusChip(label: item.labelStatus, tone: item.status.tone),
        ],
      ),
    );
  }
}
