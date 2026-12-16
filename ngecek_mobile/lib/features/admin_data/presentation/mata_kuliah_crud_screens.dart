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
import '../../../shared/widgets/status_chip.dart';
import '../../admin_dashboard/data/admin_dashboard_repository.dart';
import '../data/admin_data_repository.dart';

/// Daftar Mata Kuliah Admin — menggunakan [CrudListScaffold] generik.
class AdminMataKuliahListScreen extends ConsumerWidget {
  const AdminMataKuliahListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, MataKuliah m) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus ${m.namaMk}?',
      message: 'Mata kuliah yang masih digunakan jadwal tidak bisa dihapus.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(adminDataRepositoryProvider).deleteMataKuliah(m.id);
      ref.invalidate(adminMataKuliahListProvider);
      ref.invalidate(adminDashboardStatsProvider);
      if (context.mounted) {
        showAppSnackBar(context, '${m.namaMk} dihapus.');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, errorMessage(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CrudListScaffold<MataKuliah>(
      title: 'Mata Kuliah',
      searchHint: 'Cari kode atau nama mata kuliah',
      addButtonLabel: 'Tambah Mata Kuliah',
      asyncItems: ref.watch(adminMataKuliahListProvider),
      matchesQuery: (m, q) =>
          m.kodeMk.toLowerCase().contains(q) ||
          m.namaMk.toLowerCase().contains(q),
      onRefresh: () async {
        ref.invalidate(adminMataKuliahListProvider);
        await ref.read(adminMataKuliahListProvider.future);
      },
      onAdd: () => context.push(AppRoutes.adminMataKuliahCreate),
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.adminData);
        }
      },
      itemBuilder: (context, m) => CrudEntityCard(
        title: m.namaMk,
        chipLabel: m.kodeMk,
        chipTone: StatusTone.info,
        subtitleLines: ['Kode MK: ${m.kodeMk}'],
        onEdit: () => context.push(AppRoutes.adminMataKuliahEdit(m.id)),
        onDelete: () => _delete(context, ref, m),
      ),
    );
  }
}

/// Form Tambah / Ubah Mata Kuliah — menggunakan [CrudFormScaffold] generik.
class AdminMataKuliahFormScreen extends ConsumerStatefulWidget {
  const AdminMataKuliahFormScreen({super.key, this.editId});
  final int? editId;

  @override
  ConsumerState<AdminMataKuliahFormScreen> createState() =>
      _AdminMataKuliahFormScreenState();
}

class _AdminMataKuliahFormScreenState
    extends ConsumerState<AdminMataKuliahFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kodeCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _namaCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminMataKuliah);
    }
  }

  void _tryPrefill(List<MataKuliah> list) {
    if (_prefilled || widget.editId == null || list.isEmpty) return;
    _prefilled = true;
    final found = list.where((m) => m.id == widget.editId).firstOrNull;
    if (found != null) {
      _kodeCtrl.text = found.kodeMk;
      _namaCtrl.text = found.namaMk;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(adminDataRepositoryProvider).saveMataKuliah(
        id: widget.editId,
        kodeMk: _kodeCtrl.text,
        namaMk: _namaCtrl.text,
      );
      ref.invalidate(adminMataKuliahListProvider);
      ref.invalidate(adminDashboardStatsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Mata kuliah berhasil disimpan.');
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
    final list =
        ref.watch(adminMataKuliahListProvider).asData?.value ?? const [];
    _tryPrefill(list);

    return CrudFormScaffold(
      title: widget.editId != null ? 'Ubah Mata Kuliah' : 'Tambah Mata Kuliah',
      formKey: _formKey,
      submitLabel: 'Simpan Mata Kuliah',
      saving: _saving,
      onSubmit: _submit,
      onBack: _back,
      fields: [
        AppTextField(
          label: 'Kode mata kuliah',
          controller: _kodeCtrl,
          hint: 'Contoh: SI206',
          textInputAction: TextInputAction.next,
          validator: Validators.combine([
            (v) => Validators.required(v, field: 'Kode mata kuliah'),
            (v) => Validators.maxLength(v, 30, field: 'Kode mata kuliah'),
          ]),
        ),
        AppTextField(
          label: 'Nama mata kuliah',
          controller: _namaCtrl,
          hint: 'Contoh: Analisis & Perancangan Sistem',
          textInputAction: TextInputAction.done,
          validator: Validators.combine([
            (v) => Validators.required(v, field: 'Nama mata kuliah'),
            (v) => Validators.maxLength(v, 150, field: 'Nama mata kuliah'),
          ]),
        ),
      ],
    );
  }
}
