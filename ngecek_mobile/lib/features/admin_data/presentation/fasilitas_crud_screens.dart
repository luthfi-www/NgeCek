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

/// Daftar Fasilitas Admin — menggunakan [CrudListScaffold] generik.
class AdminFasilitasListScreen extends ConsumerWidget {
  const AdminFasilitasListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Fasilitas f) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus ${f.namaFasilitas} (${f.kodeRuangan})?',
      message: 'Fasilitas yang sudah pernah dilaporkan tidak bisa dihapus.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(adminDataRepositoryProvider).deleteFasilitas(f.id);
      ref.invalidate(adminFasilitasListProvider);
      ref.invalidate(allFasilitasProvider);
      ref.invalidate(adminDashboardStatsProvider);
      if (context.mounted) {
        showAppSnackBar(context, 'Fasilitas dihapus.');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, errorMessage(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CrudListScaffold<Fasilitas>(
      title: 'Fasilitas',
      searchHint: 'Cari fasilitas atau kode ruangan',
      addButtonLabel: 'Tambah Fasilitas',
      asyncItems: ref.watch(adminFasilitasListProvider),
      matchesQuery: (f, q) =>
          f.namaFasilitas.toLowerCase().contains(q) ||
          f.kodeRuangan.toLowerCase().contains(q) ||
          f.namaGedung.toLowerCase().contains(q),
      onRefresh: () async {
        ref.invalidate(adminFasilitasListProvider);
        await ref.read(adminFasilitasListProvider.future);
      },
      onAdd: () => context.push(AppRoutes.adminFasilitasCreate),
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.adminData);
        }
      },
      itemBuilder: (context, f) => CrudEntityCard(
        title: f.namaFasilitas,
        chipLabel: f.kondisi.label,
        chipTone: f.kondisi.tone,
        subtitleLines: [
          '${f.kodeRuangan} · ${f.namaGedung}',
          if (f.keterangan != null && f.keterangan!.isNotEmpty) f.keterangan!,
        ],
        onEdit: () => context.push(AppRoutes.adminFasilitasEdit(f.id)),
        onDelete: () => _delete(context, ref, f),
      ),
    );
  }
}

/// Form Tambah / Ubah Fasilitas — menggunakan [CrudFormScaffold] generik.
class AdminFasilitasFormScreen extends ConsumerStatefulWidget {
  const AdminFasilitasFormScreen({super.key, this.editId});
  final int? editId;

  @override
  ConsumerState<AdminFasilitasFormScreen> createState() =>
      _AdminFasilitasFormScreenState();
}

class _AdminFasilitasFormScreenState
    extends ConsumerState<AdminFasilitasFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _ketCtrl = TextEditingController();

  Ruangan? _selectedRuangan;
  KondisiItem _kondisi = KondisiItem.baik;
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _ketCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminFasilitas);
    }
  }

  void _tryPrefill(List<Ruangan> ruanganList, List<Fasilitas> fasilitasList) {
    if (_prefilled || ruanganList.isEmpty) return;
    _prefilled = true;

    if (widget.editId != null) {
      final found = fasilitasList
          .where((f) => f.id == widget.editId)
          .firstOrNull;
      if (found != null) {
        _selectedRuangan = ruanganList
            .where((r) => r.id == found.ruanganId)
            .firstOrNull;
        _namaCtrl.text = found.namaFasilitas;
        _kondisi = found.kondisi;
        _ketCtrl.text = found.keterangan ?? '';
      }
    }
    _selectedRuangan ??= ruanganList.first;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final room = _selectedRuangan;
    if (room == null) {
      showAppSnackBar(context, 'Pilih ruangan terlebih dahulu.', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(adminDataRepositoryProvider).saveFasilitas(
        id: widget.editId,
        ruanganId: room.id,
        namaFasilitas: _namaCtrl.text,
        kondisi: _kondisi,
        keterangan: _ketCtrl.text,
      );
      ref.invalidate(adminFasilitasListProvider);
      ref.invalidate(allFasilitasProvider);
      ref.invalidate(adminDashboardStatsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Data fasilitas berhasil disimpan.');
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
    final ruanganList =
        ref.watch(adminRuanganListProvider).asData?.value ?? const [];
    final fasilitasList =
        ref.watch(adminFasilitasListProvider).asData?.value ?? const [];
    _tryPrefill(ruanganList, fasilitasList);

    return CrudFormScaffold(
      title: widget.editId != null ? 'Ubah Fasilitas' : 'Tambah Fasilitas',
      formKey: _formKey,
      submitLabel: 'Simpan Fasilitas',
      saving: _saving,
      onSubmit: _submit,
      onBack: _back,
      fields: [
        AppDropdownField<Ruangan>(
          label: 'Ruangan',
          items: ruanganList,
          value: _selectedRuangan,
          itemLabel: (r) => '${r.kodeRuangan} · ${r.namaGedung}',
          onChanged: (r) => setState(() => _selectedRuangan = r),
          validator: (r) => r == null ? 'Ruangan wajib dipilih.' : null,
        ),
        AppTextField(
          label: 'Nama fasilitas',
          controller: _namaCtrl,
          hint: 'Contoh: Proyektor, AC, Papan tulis',
          textInputAction: TextInputAction.next,
          validator: Validators.combine([
            (v) => Validators.required(v, field: 'Nama fasilitas'),
            (v) => Validators.maxLength(v, 100, field: 'Nama fasilitas'),
          ]),
        ),
        SegmentedChoice<KondisiItem>(
          label: 'Kondisi',
          options: KondisiItem.values,
          value: _kondisi,
          labelOf: (k) => k.label,
          onChanged: (k) => setState(() => _kondisi = k),
        ),
        AppTextField(
          label: 'Keterangan (opsional)',
          controller: _ketCtrl,
          hint: 'Catatan kondisi fasilitas',
          minLines: 3,
          maxLines: 4,
        ),
      ],
    );
  }
}
