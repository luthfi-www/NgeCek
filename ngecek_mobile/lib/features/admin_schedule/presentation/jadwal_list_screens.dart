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
import '../../../shared/widgets/crud_scaffolds.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../room/data/room_repository.dart';
import '../data/admin_schedule_repository.dart';

/// Switcher tab Reguler / Khusus di dalam header biru (desain A5 & A6).
class _JadwalTabSwitcher extends StatelessWidget {
  const _JadwalTabSwitcher({required this.isKhusus});
  final bool isKhusus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.headerCircle,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SwitchTabButton(
              label: 'Reguler',
              selected: !isKhusus,
              onTap: () {
                if (isKhusus) context.go(AppRoutes.adminJadwalReguler);
              },
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _SwitchTabButton(
              label: 'Khusus',
              selected: isKhusus,
              onTap: () {
                if (!isKhusus) context.go(AppRoutes.adminJadwalKhusus);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchTabButton extends StatelessWidget {
  const _SwitchTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.xl);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.white : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: AppSizes.minTouch,
            child: Center(
              child: Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected ? AppColors.primary : AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Layar A5 — Daftar Jadwal Reguler Admin.
class AdminJadwalRegulerListScreen extends ConsumerWidget {
  const AdminJadwalRegulerListScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    JadwalReguler j,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus jadwal ${j.namaMk}?',
      message: '${j.namaKelas} · ${Fmt.hari(j.hari)}, ${Fmt.timeRange(j.jamMulai, j.jamSelesai)}',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(adminScheduleRepositoryProvider).deleteJadwalReguler(j.id);
      ref.invalidate(adminJadwalRegulerListProvider);
      ref.invalidate(availableNowRoomsProvider);
      if (context.mounted) {
        showAppSnackBar(context, 'Jadwal reguler dihapus.');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, errorMessage(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(adminJadwalRegulerListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(adminJadwalRegulerListProvider);
                await ref.read(adminJadwalRegulerListProvider.future);
              },
              child: CustomScrollView(
                physics: kHeaderScrollPhysics,
                slivers: [
                  const SliverToBoxAdapter(
                    child: ScrollableBlueHeader(
                      title: 'Jadwal',
                      large: true,
                      bottom: _JadwalTabSwitcher(isKhusus: false),
                    ),
                  ),
                  ...listAsync.when(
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
                          onRetry: () =>
                              ref.invalidate(adminJadwalRegulerListProvider),
                        ),
                      ),
                    ],
                    data: (items) {
                      if (items.isEmpty) {
                        return const [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyState(
                              icon: Icons.calendar_today_outlined,
                              title: 'Belum ada jadwal reguler',
                              message:
                                  'Tambahkan jadwal perkuliahan mingguan lewat tombol di bawah.',
                            ),
                          ),
                        ];
                      }

                      return [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.page,
                            AppSpacing.x3,
                            AppSpacing.page,
                            AppSpacing.x4,
                          ),
                          sliver: SliverList.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.lg),
                            itemBuilder: (context, index) {
                              final j = items[index];
                              return ResponsiveCenter(
                                child: CrudEntityCard(
                                  title: j.namaMk,
                                  chipLabel: j.aktif ? 'Aktif' : 'Nonaktif',
                                  chipTone: j.aktif
                                      ? StatusTone.success
                                      : StatusTone.neutral,
                                  subtitleLines: [
                                    '${j.namaKelas} · ${Fmt.hari(j.hari)}, ${Fmt.apiTime(j.jamMulai)}–${Fmt.apiTime(j.jamSelesai)}',
                                    '${j.kodeRuangan} · ${j.dosen}',
                                  ],
                                  onEdit: () => context.push(
                                    AppRoutes.adminJadwalRegulerEdit(j.id),
                                  ),
                                  onDelete: () => _delete(context, ref, j),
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
                label: 'Tambah Jadwal Reguler',
                icon: Icons.add_rounded,
                variant: ButtonVariant.accent,
                onPressed: () =>
                    context.push(AppRoutes.adminJadwalRegulerCreate),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Layar A6 — Daftar Jadwal Khusus Admin.
class AdminJadwalKhususListScreen extends ConsumerWidget {
  const AdminJadwalKhususListScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    JadwalKhusus j,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus jadwal khusus ${j.namaMk}?',
      message: '${j.jenis.label} pada ${Fmt.date(j.tanggal)} akan dihapus.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(adminScheduleRepositoryProvider).deleteJadwalKhusus(j.id);
      ref.invalidate(adminJadwalKhususListProvider);
      ref.invalidate(availableNowRoomsProvider);
      if (context.mounted) {
        showAppSnackBar(context, 'Jadwal khusus dihapus.');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, errorMessage(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(adminJadwalKhususListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(adminJadwalKhususListProvider);
                await ref.read(adminJadwalKhususListProvider.future);
              },
              child: CustomScrollView(
                physics: kHeaderScrollPhysics,
                slivers: [
                  const SliverToBoxAdapter(
                    child: ScrollableBlueHeader(
                      title: 'Jadwal',
                      large: true,
                      bottom: _JadwalTabSwitcher(isKhusus: true),
                    ),
                  ),
                  ...listAsync.when(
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
                          onRetry: () =>
                              ref.invalidate(adminJadwalKhususListProvider),
                        ),
                      ),
                    ],
                    data: (items) {
                      if (items.isEmpty) {
                        return const [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyState(
                              icon: Icons.event_note_outlined,
                              title: 'Belum ada jadwal khusus',
                              message:
                                  'Perubahan ruangan, pembatalan, atau kelas pengganti akan muncul di sini.',
                            ),
                          ),
                        ];
                      }

                      return [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.page,
                            AppSpacing.x3,
                            AppSpacing.page,
                            AppSpacing.x4,
                          ),
                          sliver: SliverList.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.lg),
                            itemBuilder: (context, index) {
                              final j = items[index];
                              final timeText =
                                  (j.jamMulai != null && j.jamSelesai != null)
                                  ? ' · ${Fmt.apiTime(j.jamMulai!)}–${Fmt.apiTime(j.jamSelesai!)}'
                                  : '';
                              final secondLine = [
                                if (j.kodeRuangan != null &&
                                    j.kodeRuangan!.isNotEmpty)
                                  j.kodeRuangan!,
                                if (j.keterangan != null &&
                                    j.keterangan!.isNotEmpty)
                                  j.keterangan!,
                              ].join(' · ');

                              return ResponsiveCenter(
                                child: CrudEntityCard(
                                  title: j.namaMk,
                                  chipLabel: j.jenis.label,
                                  chipTone: j.jenis.tone,
                                  subtitleLines: [
                                    '${Fmt.date(j.tanggal)}$timeText',
                                    if (secondLine.isNotEmpty) secondLine,
                                  ],
                                  onEdit: () => context.push(
                                    AppRoutes.adminJadwalKhususEdit(j.id),
                                  ),
                                  onDelete: () => _delete(context, ref, j),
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
                label: 'Tambah Jadwal Khusus',
                icon: Icons.add_rounded,
                variant: ButtonVariant.accent,
                onPressed: () =>
                    context.push(AppRoutes.adminJadwalKhususCreate),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
