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
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import 'search_filter_provider.dart';

/// Layar 4 — Hasil Pencarian Ruangan.
class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(searchFilterProvider);
    final resultsAsync = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Hasil Pencarian',
            showBack: true,
            backLabel: 'Kembali ke pencarian',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.search);
              }
            },
            bottom: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                HeaderPill(
                  label: Fmt.dayShort(filter.tanggal),
                  onTap: () => context.go(AppRoutes.search),
                ),
                HeaderPill(
                  label: Fmt.timeRange(filter.jamMulai, filter.jamSelesai),
                  onTap: () => context.go(AppRoutes.search),
                ),
                HeaderPill(
                  label: filter.gedung?.namaGedung ?? 'Semua gedung',
                  onTap: () => context.go(AppRoutes.search),
                ),
                if (filter.kapasitasMin != null)
                  HeaderPill(
                    label: 'Min. ${filter.kapasitasMin} kursi',
                    onTap: () => context.go(AppRoutes.search),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncValueView<List<RuanganKetersediaan>>(
              value: resultsAsync,
              onRetry: () => ref.invalidate(searchResultsProvider),
              isEmpty: (list) => list.isEmpty,
              empty: EmptyState(
                icon: Icons.meeting_room_outlined,
                title: 'Tidak ada ruangan tersedia',
                message:
                    'Semua ruangan yang sesuai filter sedang terjadwal pada waktu tersebut.',
                actionLabel: 'Ubah Filter',
                onAction: () => context.go(AppRoutes.search),
              ),
              data: (rooms) => RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(searchResultsProvider);
                  await ref.read(searchResultsProvider.future);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.x4,
                    AppSpacing.page,
                    AppSpacing.x6,
                  ),
                  children: [
                    ResponsiveCenter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${rooms.length} ruangan tersedia',
                            style: AppTextStyles.section,
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Dihitung dari jadwal kuliah yang tersimpan.',
                            style: AppTextStyles.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          for (var i = 0; i < rooms.length; i++) ...[
                            if (i > 0) const SizedBox(height: AppSpacing.xl),
                            _SearchResultCard(
                              item: rooms[i],
                              onTap: () => context.push(
                                AppRoutes.roomDetail(rooms[i].ruangan.id),
                              ),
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
        ],
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.item, required this.onTap});

  final RuanganKetersediaan item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = item.ruangan;
    final conditionColor = item.kondisiPerluPerhatian
        ? AppColors.warningFg
        : AppColors.successFg;

    return AppCard(
      radius: AppRadius.cardLarge,
      padding: const EdgeInsets.all(AppSpacing.x3),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(r.kodeRuangan, style: AppTextStyles.roomCode),
              StatusChip(label: item.labelStatus, tone: item.status.tone),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${r.namaGedung} · ${r.jenisRuangan} · ${r.kapasitas} kursi',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(
                item.kondisiPerluPerhatian
                    ? Icons.error_outline_rounded
                    : Icons.check_rounded,
                size: 16,
                color: conditionColor,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                item.catatanKondisi ?? 'Kondisi baik',
                style: AppTextStyles.chip.copyWith(color: conditionColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  item.jadwalBerikutnyaText ?? 'Tidak ada jadwal lagi',
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
