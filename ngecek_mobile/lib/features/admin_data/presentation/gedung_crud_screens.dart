import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/crud_scaffolds.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../admin_dashboard/data/admin_dashboard_repository.dart';
import '../../room/data/room_repository.dart';
import '../data/admin_data_repository.dart';

/// Daftar Gedung Admin — menggunakan [CrudListScaffold] generik.
class AdminGedungListScreen extends ConsumerWidget {
  const AdminGedungListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Gedung g) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus ${g.namaGedung}?',
      message: 'Gedung yang masih memiliki ruangan tidak bisa dihapus.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(adminDataRepositoryProvider).deleteGedung(g.id);
      ref.invalidate(adminGedungListProvider);
      ref.invalidate(gedungListProvider);
      ref.invalidate(adminDashboardStatsProvider);
      if (context.mounted) {
        showAppSnackBar(context, '${g.namaGedung} dihapus.');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, errorMessage(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CrudListScaffold<Gedung>(
      title: 'Gedung',
      searchHint: 'Cari nama atau lokasi gedung',
      addButtonLabel: 'Tambah Gedung',
      asyncItems: ref.watch(adminGedungListProvider),
      matchesQuery: (g, q) =>
          g.namaGedung.toLowerCase().contains(q) ||
          (g.lokasi?.toLowerCase().contains(q) ?? false),
      onRefresh: () async {
        ref.invalidate(adminGedungListProvider);
        await ref.read(adminGedungListProvider.future);
      },
      onAdd: () => context.push(AppRoutes.adminGedungCreate),
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.adminData);
        }
      },
      itemBuilder: (context, g) => CrudEntityCard(
        title: g.namaGedung,
        subtitleLines: [g.lokasi ?? 'Lokasi belum diisi'],
        onEdit: () => context.push(AppRoutes.adminGedungEdit(g.id)),
        onDelete: () => _delete(context, ref, g),
      ),
    );
  }
}

/// Form Tambah / Ubah Gedung — menggunakan [CrudFormScaffold] generik.
class AdminGedungFormScreen extends ConsumerStatefulWidget {
  const AdminGedungFormScreen({super.key, this.editId});
  final int? editId;

  @override
  ConsumerState<AdminGedungFormScreen> createState() =>
      _AdminGedungFormScreenState();
}

class _AdminGedungFormScreenState extends ConsumerState<AdminGedungFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _lokasiCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminGedung);
    }
  }

  void _tryPrefill(List<Gedung> list) {
    if (_prefilled || widget.editId == null || list.isEmpty) return;
    _prefilled = true;
    final found = list.where((g) => g.id == widget.editId).firstOrNull;
    if (found != null) {
      _namaCtrl.text = found.namaGedung;
      _lokasiCtrl.text = found.lokasi ?? '';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(adminDataRepositoryProvider).saveGedung(
        id: widget.editId,
        namaGedung: _namaCtrl.text,
        lokasi: _lokasiCtrl.text,
      );
      ref.invalidate(adminGedungListProvider);
      ref.invalidate(gedungListProvider);
      ref.invalidate(adminDashboardStatsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Data gedung berhasil disimpan.');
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
    final list = ref.watch(adminGedungListProvider).asData?.value ?? const [];
    _tryPrefill(list);

    return CrudFormScaffold(
      title: widget.editId != null ? 'Ubah Gedung' : 'Tambah Gedung',
      formKey: _formKey,
      submitLabel: 'Simpan Gedung',
      saving: _saving,
      onSubmit: _submit,
      onBack: _back,
      fields: [
        AppTextField(
          label: 'Nama gedung',
          controller: _namaCtrl,
          hint: 'Contoh: Gedung E',
          textInputAction: TextInputAction.next,
          validator: Validators.combine([
            (v) => Validators.required(v, field: 'Nama gedung'),
            (v) => Validators.maxLength(v, 100, field: 'Nama gedung'),
          ]),
        ),
        AppTextField(
          label: 'Lokasi (opsional)',
          controller: _lokasiCtrl,
          hint: 'Contoh: Kampus Ketintang, Sayap Barat',
          minLines: 3,
          maxLines: 4,
        ),
      ],
    );
  }
}
