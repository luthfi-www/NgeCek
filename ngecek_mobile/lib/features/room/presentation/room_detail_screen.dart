import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/data_source.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/mock_store.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../search/presentation/search_filter_provider.dart';
import '../data/room_repository.dart';

final roomDetailProvider = FutureProvider.autoDispose
    .family<DetailRuanganData, int>((ref, roomId) {
      final filter = ref.watch(searchFilterProvider);
      final useMock = ref.watch(useMockDataProvider);
      final refTime = useMock
          ? MockStore.referenceTime
          : TimeOfDay.fromDateTime(DateTime.now());
      return ref
          .watch(roomRepositoryProvider)
          .getRoomDetail(roomId, tanggal: filter.tanggal, jam: refTime);
    });

/// Layar 5 — Detail Ruangan (info ringkas, daftar fasilitas, jadwal hari ini).
class RoomDetailScreen extends ConsumerWidget {
  const RoomDetailScreen({super.key, required this.roomId});

  final int roomId;

  IconData _facilityIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('proyektor') || lower.contains('monitor')) {
      return Icons.tv_rounded;
    }
    if (lower.contains('ac') || lower.contains('pendingin')) {
      return Icons.ac_unit_rounded;
    }
    if (lower.contains('papan')) {
      return Icons.dashboard_customize_outlined;
    }
    if (lower.contains('kursi') || lower.contains('meja')) {
      return Icons.chair_alt_rounded;
    }
    if (lower.contains('stop') || lower.contains('listrik')) {
      return Icons.power_outlined;
    }
    return Icons.widgets_outlined;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(roomDetailProvider(roomId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Detail Ruangan',
            showBack: true,
            backLabel: 'Kembali',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.search);
              }
            },
          ),
          Expanded(
            child: AsyncValueView<DetailRuanganData>(
              value: detailAsync,
              onRetry: () => ref.invalidate(roomDetailProvider(roomId)),
              data: (detail) {
                final r = detail.ketersediaan.ruangan;
                final kondisiColor = switch (r.kondisi) {
                  KondisiItem.baik => AppColors.successFg,
                  KondisiItem.perbaikan => AppColors.warningFg,
                  KondisiItem.rusak => AppColors.dangerFg,
                };

                // Tentukan indeks jadwal berikutnya (pertama setelah jam referensi).
                final refMinutes = detail.referensiJam.minutes;
                final nextIndex = detail.jadwalHariIni.indexWhere(
                  (s) => s.jamMulai.minutes > refMinutes,
                );

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(roomDetailProvider(roomId));
                    await ref.read(roomDetailProvider(roomId).future);
                  },
                  child: CustomScrollView(
                    physics: kHeaderScrollPhysics,
                    slivers: [
                      SliverToBoxAdapter(
                        child: ScrollableBlueHeader.overlapOnly(
                          overlapFraction: 0.36,
                          overlapChild: AppCard(
                            elevated: true,
                            radius: AppRadius.panel,
                            padding: const EdgeInsets.all(AppSpacing.x4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      r.kodeRuangan,
                                      style: AppTextStyles.display.copyWith(
                                        fontSize: 32,
                                      ),
                                    ),
                                    StatusChip(
                                      label: detail.ketersediaan.labelStatus,
                                      tone: detail.ketersediaan.status.tone,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r.namaGedung,
                                  style: AppTextStyles.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _InfoMiniBox(
                                        label: 'Kapasitas',
                                        value: '${r.kapasitas} kursi',
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: _InfoMiniBox(
                                        label: 'Jenis',
                                        value: r.jenisRuangan,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: _InfoMiniBox(
                                        label: 'Kondisi',
                                        value: r.kondisi.label,
                                        valueColor: kondisiColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.x3,
                          AppSpacing.page,
                          AppSpacing.x6,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: ResponsiveCenter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Fasilitas
                                SectionHeader(
                                  title: 'Fasilitas',
                                  actionLabel: 'Laporkan kerusakan',
                                  onAction: () => context.push(
                                    '${AppRoutes.createReport}?ruanganId=${r.id}',
                                  ),
                                ),
                                if (detail.fasilitas.isEmpty)
                                  const AppCard(
                                    child: Text(
                                      'Belum ada fasilitas tercatat di ruangan ini.',
                                      style: AppTextStyles.bodyMuted,
                                    ),
                                  )
                                else
                                  Column(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < detail.fasilitas.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          const SizedBox(height: AppSpacing.sm),
                                        _FacilityTile(
                                          item: detail.fasilitas[i],
                                          icon: _facilityIcon(
                                            detail.fasilitas[i].namaFasilitas,
                                          ),
                                          onTap: () => context.push(
                                            '${AppRoutes.createReport}?fasilitasId=${detail.fasilitas[i].id}',
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                const SizedBox(height: AppSpacing.x4),

                                // Jadwal hari ini
                                const Text(
                                  'Jadwal hari ini',
                                  style: AppTextStyles.section,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                if (detail.jadwalHariIni.isEmpty)
                                  const AppCard(
                                    child: Text(
                                      'Tidak ada jadwal kuliah pada tanggal ini.',
                                      style: AppTextStyles.bodyMuted,
                                    ),
                                  )
                                else
                                  Column(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < detail.jadwalHariIni.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          const SizedBox(height: AppSpacing.sm),
                                        _ScheduleSlotTile(
                                          slot: detail.jadwalHariIni[i],
                                          refMinutes: refMinutes,
                                          isNext: i == nextIndex,
                                        ),
                                      ],
                                    ],
                                  ),
                              ],
                            ),
                          ),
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

class _InfoMiniBox extends StatelessWidget {
  const _InfoMiniBox({
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleSmall.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}

class _FacilityTile extends StatelessWidget {
  const _FacilityTile({
    required this.item,
    required this.icon,
    required this.onTap,
  });

  final Fasilitas item;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.button,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xl,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Text(
              item.namaFasilitas,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          StatusChip(label: item.kondisi.label, tone: item.kondisi.tone),
        ],
      ),
    );
  }
}

class _ScheduleSlotTile extends StatelessWidget {
  const _ScheduleSlotTile({
    required this.slot,
    required this.refMinutes,
    required this.isNext,
  });

  final SlotJadwalRuangan slot;
  final int refMinutes;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final isOngoing =
        slot.jamMulai.minutes <= refMinutes &&
        slot.jamSelesai.minutes > refMinutes;
    final isDone = slot.jamSelesai.minutes <= refMinutes;

    final bg = isOngoing ? AppColors.ongoingSurface : AppColors.surface;
    final border = isOngoing ? AppColors.ongoingBorder : AppColors.cardBorder;
    final timeColor = isOngoing
        ? AppColors.dangerFg
        : isNext
        ? AppColors.warningFg
        : AppColors.textMuted;

    return AppCard(
      radius: AppRadius.button,
      color: bg,
      borderColor: border,
      borderWidth: isOngoing ? 1.5 : 1,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xl,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              Fmt.timeRange(slot.jamMulai, slot.jamSelesai),
              style: AppTextStyles.label.copyWith(
                color: timeColor,
                fontWeight: isOngoing ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              slot.namaMk,
              style: AppTextStyles.body.copyWith(
                fontWeight: isDone ? FontWeight.w600 : FontWeight.w700,
                color: isDone ? AppColors.textMuted : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          if (isOngoing)
            const StatusChip(label: 'Sekarang', tone: StatusTone.danger)
          else if (isNext)
            const StatusChip(label: 'Berikutnya', tone: StatusTone.warning)
          else if (isDone)
            Text(
              'Selesai',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            )
          else if (slot.jenisKhusus != null)
            StatusChip(
              label: slot.jenisKhusus!.label,
              tone: slot.jenisKhusus!.tone,
            ),
        ],
      ),
    );
  }
}
