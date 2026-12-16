import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/report_photo_image.dart';
import '../../../shared/widgets/state_views.dart';
import '../../admin_dashboard/data/admin_dashboard_repository.dart';
import '../../admin_report/data/admin_report_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notification/data/notification_repository.dart';
import '../../room/data/room_repository.dart';
import '../data/report_repository.dart';

/// Layar 6 — Lapor Kerusakan Fasilitas.
class CreateReportScreen extends ConsumerStatefulWidget {
  const CreateReportScreen({
    super.key,
    this.initialFasilitasId,
    this.initialRuanganId,
  });

  final int? initialFasilitasId;
  final int? initialRuanganId;

  @override
  ConsumerState<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends ConsumerState<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _picker = ImagePicker();

  Fasilitas? _selectedFasilitas;
  bool _initializedSelection = false;
  final List<ReportPhotoDraft> _photos = [];
  bool _submitting = false;

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  void _initDefaultFasilitas(List<Fasilitas> list) {
    if (_initializedSelection || list.isEmpty) return;
    _initializedSelection = true;

    if (widget.initialFasilitasId != null) {
      _selectedFasilitas = list
          .where((f) => f.id == widget.initialFasilitasId)
          .firstOrNull;
    }
    if (_selectedFasilitas == null && widget.initialRuanganId != null) {
      _selectedFasilitas = list
          .where((f) => f.ruanganId == widget.initialRuanganId)
          .firstOrNull;
    }
    _selectedFasilitas ??= list.first;
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= 4) {
      showAppSnackBar(context, 'Maksimal 4 foto per laporan.', error: true);
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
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
              child: Text('Tambah Foto Kerusakan', style: AppTextStyles.section),
            ),
            ListTile(
              minTileHeight: 52,
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Ambil dari Kamera'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              minTileHeight: 52,
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1440,
        imageQuality: 82,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        if (!mounted) return;
        setState(() {
          _photos.add(
            ReportPhotoDraft(
              path: picked.path,
              bytes: bytes,
              filename: picked.name,
              mimeType: picked.mimeType,
            ),
          );
        });
      }
    } catch (_) {
      // Fallback di lingkungan pengujian tanpa kamera fisik
      if (!mounted) return;
      setState(
        () => _photos.add(
          ReportPhotoDraft(path: 'mock://foto_${_photos.length + 1}.jpg'),
        ),
      );
      showAppSnackBar(
        context,
        'Kamera tidak tersedia di perangkat ini; contoh foto ditambahkan.',
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final fas = _selectedFasilitas;
    if (fas == null) {
      showAppSnackBar(context, 'Pilih fasilitas yang rusak.', error: true);
      return;
    }
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    setState(() => _submitting = true);
    try {
      await ref.read(reportRepositoryProvider).createReport(
        userId: user.id,
        pelaporNama: user.nama,
        fasilitasId: fas.id,
        judul: _judulCtrl.text,
        deskripsi: _deskripsiCtrl.text,
        photos: _photos,
      );
      ref.invalidate(myReportsProvider);
      ref.invalidate(notificationsProvider);
      ref.invalidate(adminAllReportsProvider);
      ref.invalidate(adminDashboardStatsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Laporan kerusakan berhasil dikirim.');
      context.go(AppRoutes.reports);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fasilitasAsync = ref.watch(allFasilitasProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: 'Lapor Kerusakan',
            showBack: true,
            backLabel: 'Kembali',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.reports);
              }
            },
          ),
          Expanded(
            child: AsyncValueView<List<Fasilitas>>(
              value: fasilitasAsync,
              onRetry: () => ref.invalidate(allFasilitasProvider),
              isEmpty: (l) => l.isEmpty,
              empty: const EmptyState(
                title: 'Belum ada data fasilitas',
                message: 'Admin belum menambahkan daftar fasilitas ruangan.',
              ),
              data: (fasilitasList) {
                _initDefaultFasilitas(fasilitasList);
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: ResponsiveCenter(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppDropdownField<Fasilitas>(
                            label: 'Fasilitas yang rusak',
                            items: fasilitasList,
                            value: _selectedFasilitas,
                            itemLabel: (f) => f.labelLengkap,
                            onChanged: (f) =>
                                setState(() => _selectedFasilitas = f),
                            validator: (f) =>
                                f == null ? 'Pilih fasilitas yang rusak.' : null,
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          AppTextField(
                            label: 'Judul laporan',
                            controller: _judulCtrl,
                            hint: 'Contoh: Proyektor tidak menyala',
                            textInputAction: TextInputAction.next,
                            validator: Validators.combine([
                              (v) => Validators.required(
                                v,
                                field: 'Judul laporan',
                              ),
                              (v) => Validators.maxLength(
                                v,
                                150,
                                field: 'Judul laporan',
                              ),
                            ]),
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          AppTextField(
                            label: 'Deskripsi',
                            controller: _deskripsiCtrl,
                            hint: 'Ceritakan kondisi kerusakannya',
                            minLines: 4,
                            maxLines: 5,
                            validator: (v) =>
                                Validators.required(v, field: 'Deskripsi'),
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          const FieldLabel('Foto kerusakan'),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.lg,
                            runSpacing: AppSpacing.lg,
                            children: [
                              for (var i = 0; i < _photos.length; i++)
                                _PhotoPreviewTile(
                                  path: _photos[i].path,
                                  index: i,
                                  onRemove: () =>
                                      setState(() => _photos.removeAt(i)),
                                ),
                              _AddPhotoButton(onTap: _addPhoto),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.x6),
                          PrimaryButton(
                            label: 'Kirim Laporan',
                            loading: _submitting,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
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

class _PhotoPreviewTile extends StatelessWidget {
  const _PhotoPreviewTile({
    required this.path,
    required this.index,
    required this.onRemove,
  });

  final String path;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: Container(
            width: 88,
            height: 88,
            color: AppColors.photoPlaceholder,
            child: ReportPhotoImage(path: path, iconSize: 32),
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: Semantics(
            button: true,
            label: 'Hapus foto ${index + 1}',
            child: InkResponse(
              onTap: onRemove,
              radius: 22,
              child: Container(
                width: AppSizes.minTouch,
                height: AppSizes.minTouch,
                alignment: Alignment.topRight,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.dangerFg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddPhotoButton extends StatelessWidget {
  const _AddPhotoButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.button);
    return Semantics(
      button: true,
      label: 'Tambah foto kerusakan',
      child: CustomPaint(
        painter: _DashedRRectPainter(
          color: AppColors.dashedBorder,
          radius: AppRadius.button,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: SizedBox(
              width: 88,
              height: 88,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.photo_camera_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Tambah',
                    style: AppTextStyles.chip.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + 6).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += 11;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
