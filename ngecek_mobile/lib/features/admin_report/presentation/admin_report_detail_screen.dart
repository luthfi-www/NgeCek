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
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/report_photo_image.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../admin_dashboard/data/admin_dashboard_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notification/data/notification_repository.dart';
import '../../report/data/report_repository.dart';
import '../data/admin_report_repository.dart';

/// Layar A10 — Detail Laporan Admin (riwayat status, ubah status + catatan admin).
class AdminReportDetailScreen extends ConsumerStatefulWidget {
  const AdminReportDetailScreen({super.key, required this.reportId});
  final int reportId;

  @override
  ConsumerState<AdminReportDetailScreen> createState() =>
      _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState
    extends ConsumerState<AdminReportDetailScreen> {
  final _catatanCtrl = TextEditingController();
  StatusLaporan? _selectedStatus;
  bool _saving = false;

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminLaporan);
    }
  }

  Future<void> _submit(LaporanKerusakan current) async {
    final targetStatus = _selectedStatus ?? current.status;
    final admin = ref.read(authControllerProvider).user;

    setState(() => _saving = true);
    try {
      await ref.read(adminReportRepositoryProvider).updateStatus(
        laporanId: current.id,
        status: targetStatus,
        adminNama: admin?.nama ?? 'Admin',
        catatan: _catatanCtrl.text,
      );
      ref.invalidate(adminReportDetailProvider(widget.reportId));
      ref.invalidate(adminAllReportsProvider);
      ref.invalidate(adminDashboardStatsProvider);
      ref.invalidate(myReportsProvider);
      ref.invalidate(notificationsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Status laporan berhasil diperbarui.');
      _back();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(adminReportDetailProvider(widget.reportId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Detail Laporan',
            showBack: true,
            backLabel: 'Kembali ke laporan masuk',
            onBack: _back,
          ),
          Expanded(
            child: AsyncValueView<LaporanKerusakan>(
              value: detailAsync,
              onRetry: () =>
                  ref.invalidate(adminReportDetailProvider(widget.reportId)),
              data: (laporan) {
                final statusValue = _selectedStatus ?? laporan.status;

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.xxl,
                          AppSpacing.page,
                          AppSpacing.md,
                        ),
                        child: ResponsiveCenter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Kartu informasi laporan & foto
                              AppCard(
                                padding: const EdgeInsets.all(AppSpacing.x3),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            laporan.judul,
                                            style: AppTextStyles.cardTitle,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        StatusChip(
                                          label: laporan.status.label,
                                          tone: laporan.status.tone,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      '${laporan.kodeRuangan} · ${laporan.namaGedung} · ${laporan.namaFasilitas}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Dilaporkan oleh ${laporan.pelaporNama} · ${Fmt.date(laporan.createdAt)}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      laporan.deskripsi,
                                      style: AppTextStyles.body,
                                    ),
                                    if (laporan.fotoPaths.isNotEmpty) ...[
                                      const SizedBox(height: AppSpacing.lg),
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: laporan.fotoPaths.length,
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              mainAxisSpacing: AppSpacing.md,
                                              crossAxisSpacing: AppSpacing.md,
                                              mainAxisExtent: 84,
                                            ),
                                        itemBuilder: (context, i) =>
                                            _ReportPhotoBox(
                                              path: laporan.fotoPaths[i],
                                              index: i,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Kartu riwayat status
                              AppCard(
                                padding: const EdgeInsets.all(AppSpacing.x3),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Riwayat status',
                                      style: AppTextStyles.body.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    for (
                                      var i = 0;
                                      i < laporan.riwayat.length;
                                      i++
                                    )
                                      _AdminHistoryRow(
                                        step: laporan.riwayat[i],
                                        isLast: i == laporan.riwayat.length - 1,
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Form ubah status + catatan admin
                              AppDropdownField<StatusLaporan>(
                                label: 'Ubah status',
                                items: StatusLaporan.values,
                                value: statusValue,
                                itemLabel: (s) => s.label,
                                onChanged: (s) {
                                  if (s != null) {
                                    setState(() => _selectedStatus = s);
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              AppTextField(
                                label: 'Catatan admin',
                                controller: _catatanCtrl,
                                hint: 'Contoh: Teknisi datang Senin pagi',
                                minLines: 3,
                                maxLines: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    BottomActionBar(
                      child: ResponsiveCenter(
                        child: PrimaryButton(
                          label: 'Simpan Status',
                          loading: _saving,
                          onPressed: () => _submit(laporan),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportPhotoBox extends StatelessWidget {
  const _ReportPhotoBox({required this.path, required this.index});

  final String path;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Foto laporan ${index + 1}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.input),
        child: Container(
          color: AppColors.primaryLight,
          alignment: Alignment.center,
          child: ReportPhotoImage(path: path, iconSize: 28),
        ),
      ),
    );
  }
}

class _AdminHistoryRow extends StatelessWidget {
  const _AdminHistoryRow({required this.step, required this.isLast});

  final RiwayatLaporanItem step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 16,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: step.status.tone.foreground,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 2),
                      color: AppColors.inputBorder,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.status.label, style: AppTextStyles.label),
                  const SizedBox(height: 1),
                  Text(
                    '${Fmt.dateShort(step.createdAt)} · ${step.catatan ?? step.olehNama}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
