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
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../data/admin_report_repository.dart';

/// Layar A9 — Daftar Laporan Masuk Admin (dengan filter status).
class AdminReportListScreen extends ConsumerStatefulWidget {
  const AdminReportListScreen({super.key});

  @override
  ConsumerState<AdminReportListScreen> createState() =>
      _AdminReportListScreenState();
}

class _AdminReportListScreenState extends ConsumerState<AdminReportListScreen> {
  StatusLaporan? _filter;

  static const List<StatusLaporan?> _options = [
    null,
    StatusLaporan.menunggu,
    StatusLaporan.diverifikasi,
    StatusLaporan.diproses,
    StatusLaporan.selesai,
    StatusLaporan.ditolak,
  ];

  @override
  Widget build(BuildContext context) {
    final reportsAsync = ref.watch(adminAllReportsProvider);
    final total = reportsAsync.asData?.value.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(adminAllReportsProvider);
          await ref.read(adminAllReportsProvider.future);
        },
        child: CustomScrollView(
          physics: kHeaderScrollPhysics,
          slivers: [
            SliverToBoxAdapter(
              child: ScrollableBlueHeader(
                title: 'Laporan Masuk',
                subtitle: total != null
                    ? '$total laporan dari mahasiswa.'
                    : 'Memuat daftar laporan...',
                large: true,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.xxl,
                  bottom: AppSpacing.lg,
                ),
                child: FilterChipBar<StatusLaporan?>(
                  options: _options,
                  selected: _filter,
                  labelOf: (s) => s?.label ?? 'Semua',
                  onSelected: (s) => setState(() => _filter = s),
                ),
              ),
            ),
            ...reportsAsync.when(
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
                    onRetry: () => ref.invalidate(adminAllReportsProvider),
                  ),
                ),
              ],
              data: (all) {
                final items = _filter == null
                    ? all
                    : all.where((l) => l.status == _filter).toList();
                if (items.isEmpty) {
                  return [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.inbox_outlined,
                        title: _filter == null
                            ? 'Belum ada laporan masuk'
                            : 'Tidak ada laporan ${_filter!.label.toLowerCase()}',
                      ),
                    ),
                  ];
                }

                return [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.xs,
                      AppSpacing.page,
                      AppSpacing.x6,
                    ),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.lg),
                      itemBuilder: (context, index) {
                        final l = items[index];
                        return ResponsiveCenter(
                          child: AppCard(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.x3,
                              AppSpacing.xxl,
                              AppSpacing.xl,
                              AppSpacing.xxl,
                            ),
                            onTap: () => context.push(
                              AppRoutes.adminLaporanDetail(l.id),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              l.judul,
                                              style: AppTextStyles.titleSmall,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.md),
                                          StatusChip(
                                            label: l.status.label,
                                            tone: l.status.tone,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        '${l.kodeRuangan} · ${l.namaGedung} · ${l.namaFasilitas}',
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${l.pelaporNama} · ${Fmt.relative(l.createdAt)}',
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.iconInactive,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
