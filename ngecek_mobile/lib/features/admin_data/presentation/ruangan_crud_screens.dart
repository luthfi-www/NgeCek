import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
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

/// Layar A3 — Daftar Ruangan Admin (menggunakan [CrudListScaffold] generik).
class AdminRuanganListScreen extends ConsumerWidget {
  const AdminRuanganListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Ruangan r) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus ruangan ${r.kodeRuangan}?',
      message: 'Ruangan yang masih memiliki fasilitas atau jadwal tidak bisa dihapus.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(adminDataRepositoryProvider).deleteRuangan(r.id);
      ref.invalidate(adminRuanganListProvider);
      ref.invalidate(adminDashboardStatsProvider);
      ref.invalidate(availableNowRoomsProvider);
      if (context.mounted) {
        showAppSnackBar(context, 'Ruangan ${r.kodeRuangan} dihapus.');
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, errorMessage(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CrudListScaffold<Ruangan>(
      title: 'Ruangan',
      searchHint: 'Cari kode atau nama ruangan',
      addButtonLabel: 'Tambah Ruangan',
      asyncItems: ref.watch(adminRuanganListProvider),
      matchesQuery: (r, q) =>
          r.kodeRuangan.toLowerCase().contains(q) ||
          r.namaRuangan.toLowerCase().contains(q) ||
          r.namaGedung.toLowerCase().contains(q),
      onRefresh: () async {
        ref.invalidate(adminRuanganListProvider);
        await ref.read(adminRuanganListProvider.future);
      },
      onAdd: () => context.push(AppRoutes.adminRuanganCreate),
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.adminData);
        }
      },
      itemBuilder: (context, r) => CrudEntityCard(
        title: r.kodeRuangan,
        chipLabel: r.kondisi.label,
        chipTone: r.kondisi.tone,
        subtitleLines: [
          '${r.namaGedung} · ${r.jenisRuangan}',
          '${r.kapasitas} kursi',
        ],
        onEdit: () => context.push(AppRoutes.adminRuanganEdit(r.id)),
        onDelete: () => _delete(context, ref, r),
      ),
    );
  }
}

/// Layar A4 — Form Tambah / Ubah Ruangan.
class AdminRuanganFormScreen extends ConsumerStatefulWidget {
  const AdminRuanganFormScreen({super.key, this.editId});
  final int? editId;

  @override
  ConsumerState<AdminRuanganFormScreen> createState() =>
      _AdminRuanganFormScreenState();
}

class _AdminRuanganFormScreenState
    extends ConsumerState<AdminRuanganFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kodeCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _kapasitasCtrl = TextEditingController();

  static const _jenisOptions = ['Ruang kelas', 'Laboratorium', 'Aula'];

  Gedung? _selectedGedung;
  String _selectedJenis = _jenisOptions.first;
  KondisiItem _kondisi = KondisiItem.baik;
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _namaCtrl.dispose();
    _kapasitasCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminRuangan);
    }
  }

  void _tryPrefill(List<Gedung> gedungList, List<Ruangan> ruanganList) {
    if (_prefilled || gedungList.isEmpty) return;
    _prefilled = true;

    if (widget.editId != null) {
      final existing = ruanganList
          .where((r) => r.id == widget.editId)
          .firstOrNull;
      if (existing != null) {
        _selectedGedung = gedungList
            .where((g) => g.id == existing.gedungId)
            .firstOrNull;
        _kodeCtrl.text = existing.kodeRuangan;
        _namaCtrl.text = existing.namaRuangan;
        _kapasitasCtrl.text = existing.kapasitas.toString();
        _selectedJenis = _jenisOptions.contains(existing.jenisRuangan)
            ? existing.jenisRuangan
            : _jenisOptions.first;
        _kondisi = existing.kondisi;
      }
    }
    _selectedGedung ??= gedungList.first;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final gedung = _selectedGedung;
    if (gedung == null) {
      showAppSnackBar(context, 'Pilih gedung terlebih dahulu.', error: true);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(adminDataRepositoryProvider).saveRuangan(
        id: widget.editId,
        gedungId: gedung.id,
        kodeRuangan: _kodeCtrl.text,
        namaRuangan: _namaCtrl.text,
        kapasitas: int.parse(_kapasitasCtrl.text.trim()),
        jenisRuangan: _selectedJenis,
        kondisi: _kondisi,
      );
      ref.invalidate(adminRuanganListProvider);
      ref.invalidate(adminDashboardStatsProvider);
      ref.invalidate(availableNowRoomsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Data ruangan berhasil disimpan.');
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
    final gedungList =
        ref.watch(adminGedungListProvider).asData?.value ?? const [];
    final ruanganList =
        ref.watch(adminRuanganListProvider).asData?.value ?? const [];
    _tryPrefill(gedungList, ruanganList);

    final isEdit = widget.editId != null;

    return CrudFormScaffold(
      title: isEdit ? 'Ubah Ruangan' : 'Tambah Ruangan',
      formKey: _formKey,
      submitLabel: 'Simpan Ruangan',
      saving: _saving,
      onSubmit: _submit,
      onBack: _back,
      fields: [
        AppDropdownField<Gedung>(
          label: 'Gedung',
          items: gedungList,
          value: _selectedGedung,
          itemLabel: (g) => g.namaGedung,
          onChanged: (g) => setState(() => _selectedGedung = g),
          validator: (g) => g == null ? 'Gedung wajib dipilih.' : null,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: 'Kode ruangan',
                controller: _kodeCtrl,
                hint: 'Contoh: A.207',
                textInputAction: TextInputAction.next,
                validator: Validators.combine([
                  (v) => Validators.required(v, field: 'Kode ruangan'),
                  (v) => Validators.maxLength(v, 30, field: 'Kode ruangan'),
                ]),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: AppTextField(
                label: 'Kapasitas',
                controller: _kapasitasCtrl,
                hint: 'Jumlah kursi',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) =>
                    Validators.positiveInt(v, field: 'Kapasitas'),
              ),
            ),
          ],
        ),
        AppTextField(
          label: 'Nama ruangan',
          controller: _namaCtrl,
          hint: 'Contoh: Ruang Kelas A.207',
          textInputAction: TextInputAction.next,
          validator: Validators.combine([
            (v) => Validators.required(v, field: 'Nama ruangan'),
            (v) => Validators.maxLength(v, 100, field: 'Nama ruangan'),
          ]),
        ),
        AppDropdownField<String>(
          label: 'Jenis ruangan',
          items: _jenisOptions,
          value: _selectedJenis,
          itemLabel: (s) => s,
          onChanged: (s) {
            if (s != null) setState(() => _selectedJenis = s);
          },
        ),
        SegmentedChoice<KondisiItem>(
          label: 'Kondisi',
          options: KondisiItem.values,
          value: _kondisi,
          labelOf: (k) => k.label,
          onChanged: (k) => setState(() => _kondisi = k),
        ),
      ],
    );
  }
}
