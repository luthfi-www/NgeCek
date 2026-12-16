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
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../data/report_repository.dart';

/// Layar 7 — Riwayat Laporan Mahasiswa + tombol kuning "Buat Laporan Baru".
class ReportHistoryScreen extends ConsumerStatefulWidget {
  const ReportHistoryScreen({super.key});

  @override
  ConsumerState<ReportHistoryScreen> createState() =>
      _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends ConsumerState<ReportHistoryScreen> {
  StatusLaporan? _filter;
  int? _expandedId;

  static const List<StatusLaporan?> _filterOptions = [
    null,
    StatusLaporan.menunggu,
    StatusLaporan.diproses,
    StatusLaporan.selesai,
    StatusLaporan.diverifikasi,
    StatusLaporan.ditolak,
  ];

  @override
  Widget build(BuildContext context) {
    final reportsAsync = ref.watch(myReportsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(myReportsProvider);
                await ref.read(myReportsProvider.future);
              },
              child: CustomScrollView(
                physics: kHeaderScrollPhysics,
                slivers: [
                  const SliverToBoxAdapter(
                    child: ScrollableBlueHeader(
                      title: 'Riwayat Laporan',
                      large: false,
                      decorCircles: [
                        HeaderDecorCircle(size: 190, top: -80, right: 40),
                      ],
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.x3,
                        bottom: AppSpacing.xl,
                      ),
                      child: FilterChipBar<StatusLaporan?>(
                        options: _filterOptions,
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
                          onRetry: () => ref.invalidate(myReportsProvider),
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
                              icon: Icons.assignment_outlined,
                              title: _filter == null
                                  ? 'Belum ada laporan'
                                  : 'Tidak ada laporan ${_filter!.label.toLowerCase()}',
                              message:
                                  'Jika menemukan fasilitas kampus yang rusak, laporkan lewat tombol di bawah.',
                            ),
                          ),
                        ];
                      }

                      final activeId = _expandedId ?? items.firstOrNull?.id;
                      return [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.page,
                            AppSpacing.xs,
                            AppSpacing.page,
                            AppSpacing.x4,
                          ),
                          sliver: SliverList.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.xl),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final expanded = item.id == activeId;
                              return ResponsiveCenter(
                                child: _ReportCard(
                                  laporan: item,
                                  expanded: expanded,
                                  onTap: () => setState(() {
                                    _expandedId = expanded ? -1 : item.id;
                                  }),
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
          ),
          BottomActionBar(
            child: ResponsiveCenter(
              child: PrimaryButton(
                label: 'Buat Laporan Baru',
                icon: Icons.add_rounded,
                variant: ButtonVariant.accent,
                onPressed: () => context.push(AppRoutes.createReport),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.laporan,
    required this.expanded,
    required this.onTap,
  });

  final LaporanKerusakan laporan;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadius.cardLarge,
      borderColor: expanded ? AppColors.activeCardBorder : AppColors.cardBorder,
      borderWidth: expanded ? 1.5 : 1,
      padding: const EdgeInsets.all(AppSpacing.x3),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  laporan.judul,
                  style: expanded
                      ? AppTextStyles.cardTitle
                      : AppTextStyles.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              StatusChip(
                label: laporan.status.label,
                tone: laporan.status.tone,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${laporan.namaFasilitas} · ${laporan.kodeRuangan} · Dikirim ${Fmt.dateShort(laporan.createdAt)}',
            style: AppTextStyles.bodySmall,
          ),
          if (expanded && laporan.riwayat.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            for (var i = 0; i < laporan.riwayat.length; i++)
              _TimelineStep(
                step: laporan.riwayat[i],
                isLast: i == laporan.riwayat.length - 1,
              ),
          ],
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.step, required this.isLast});

  final RiwayatLaporanItem step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                if (isLast)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.warningSurface,
                        width: 3,
                      ),
                    ),
                  )
                else
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.inputBorder,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: AppTextStyles.label.copyWith(
                        fontWeight: isLast ? FontWeight.w800 : FontWeight.w700,
                      ),
                      children: [
                        TextSpan(text: step.status.label),
                        TextSpan(
                          text: ' · ${Fmt.dateTime(step.createdAt)}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (step.catatan != null && step.catatan!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(step.catatan!, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
