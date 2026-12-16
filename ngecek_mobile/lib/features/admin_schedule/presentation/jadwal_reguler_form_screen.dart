import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/crud_scaffolds.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../admin_data/data/admin_data_repository.dart';
import '../../room/data/room_repository.dart';
import '../data/admin_schedule_repository.dart';

/// Layar A7 — Form Tambah / Ubah Jadwal Reguler.
class AdminJadwalRegulerFormScreen extends ConsumerStatefulWidget {
  const AdminJadwalRegulerFormScreen({super.key, this.editId});
  final int? editId;

  @override
  ConsumerState<AdminJadwalRegulerFormScreen> createState() =>
      _AdminJadwalRegulerFormScreenState();
}

class _AdminJadwalRegulerFormScreenState
    extends ConsumerState<AdminJadwalRegulerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kelasCtrl = TextEditingController();
  final _dosenCtrl = TextEditingController();

  MataKuliah? _selectedMk;
  Ruangan? _selectedRuangan;
  int _hari = 1; // 1=Senin..7=Minggu
  TimeOfDay _jamMulai = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _jamSelesai = const TimeOfDay(hour: 10, minute: 30);
  DateTime _tanggalMulai = DateTime(2026, 8, 1);
  DateTime _tanggalSelesai = DateTime(2027, 1, 31);
  bool _aktif = true;
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _kelasCtrl.dispose();
    _dosenCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminJadwalReguler);
    }
  }

  void _tryPrefill(
    List<MataKuliah> mkList,
    List<Ruangan> ruanganList,
    List<JadwalReguler> jadwalList,
  ) {
    if (_prefilled || mkList.isEmpty || ruanganList.isEmpty) return;
    _prefilled = true;

    if (widget.editId != null) {
      final found = jadwalList
          .where((j) => j.id == widget.editId)
          .firstOrNull;
      if (found != null) {
        _selectedMk = mkList
            .where((m) => m.id == found.mataKuliahId)
            .firstOrNull;
        _selectedRuangan = ruanganList
            .where((r) => r.id == found.ruanganId)
            .firstOrNull;
        _kelasCtrl.text = found.namaKelas;
        _dosenCtrl.text = found.dosen;
        _hari = found.hari;
        _jamMulai = found.jamMulai;
        _jamSelesai = found.jamSelesai;
        _tanggalMulai = found.tanggalMulai;
        _tanggalSelesai = found.tanggalSelesai;
        _aktif = found.aktif;
      }
    }
    _selectedMk ??= mkList.first;
    _selectedRuangan ??= ruanganList.first;
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _jamMulai : _jamSelesai,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _jamMulai = picked;
        } else {
          _jamSelesai = picked;
        }
      });
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _tanggalMulai : _tanggalSelesai,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _tanggalMulai = picked;
        } else {
          _tanggalSelesai = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMk == null || _selectedRuangan == null) {
      showAppSnackBar(
        context,
        'Pilih mata kuliah dan ruangan terlebih dahulu.',
        error: true,
      );
      return;
    }
    if (_jamSelesai.minutes <= _jamMulai.minutes) {
      showAppSnackBar(
        context,
        'Jam selesai harus lebih besar dari jam mulai.',
        error: true,
      );
      return;
    }
    if (_tanggalSelesai.dateOnly.isBefore(_tanggalMulai.dateOnly)) {
      showAppSnackBar(
        context,
        'Tanggal selesai tidak boleh sebelum tanggal mulai.',
        error: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(adminScheduleRepositoryProvider).saveJadwalReguler(
        id: widget.editId,
        ruanganId: _selectedRuangan!.id,
        mataKuliahId: _selectedMk!.id,
        namaKelas: _kelasCtrl.text,
        dosen: _dosenCtrl.text,
        hari: _hari,
        jamMulai: _jamMulai,
        jamSelesai: _jamSelesai,
        tanggalMulai: _tanggalMulai,
        tanggalSelesai: _tanggalSelesai,
        aktif: _aktif,
      );
      ref.invalidate(adminJadwalRegulerListProvider);
      ref.invalidate(availableNowRoomsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Jadwal reguler berhasil disimpan.');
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
    final mkList =
        ref.watch(adminMataKuliahListProvider).asData?.value ?? const [];
    final ruanganList =
        ref.watch(adminRuanganListProvider).asData?.value ?? const [];
    final jadwalList =
        ref.watch(adminJadwalRegulerListProvider).asData?.value ?? const [];
    _tryPrefill(mkList, ruanganList, jadwalList);

    return CrudFormScaffold(
      title: widget.editId != null
          ? 'Ubah Jadwal Reguler'
          : 'Tambah Jadwal Reguler',
      formKey: _formKey,
      submitLabel: 'Simpan Jadwal',
      saving: _saving,
      onSubmit: _submit,
      onBack: _back,
      fields: [
        AppDropdownField<MataKuliah>(
          label: 'Mata kuliah',
          items: mkList,
          value: _selectedMk,
          itemLabel: (m) => m.namaMk,
          onChanged: (m) => setState(() => _selectedMk = m),
          validator: (m) => m == null ? 'Pilih mata kuliah.' : null,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: 'Nama kelas',
                controller: _kelasCtrl,
                hint: 'Contoh: Kelas A',
                textInputAction: TextInputAction.next,
                validator: Validators.combine([
                  (v) => Validators.required(v, field: 'Nama kelas'),
                  (v) => Validators.maxLength(v, 50, field: 'Nama kelas'),
                ]),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: AppDropdownField<int>(
                label: 'Hari',
                items: const [1, 2, 3, 4, 5, 6, 7],
                value: _hari,
                itemLabel: Fmt.hari,
                onChanged: (h) {
                  if (h != null) setState(() => _hari = h);
                },
              ),
            ),
          ],
        ),
        AppTextField(
          label: 'Dosen',
          controller: _dosenCtrl,
          hint: 'Nama dosen pengampu',
          textInputAction: TextInputAction.done,
          validator: Validators.combine([
            (v) => Validators.required(v, field: 'Dosen'),
            (v) => Validators.maxLength(v, 100, field: 'Dosen'),
          ]),
        ),
        AppDropdownField<Ruangan>(
          label: 'Ruangan',
          items: ruanganList,
          value: _selectedRuangan,
          itemLabel: (r) => r.kodeRuangan,
          onChanged: (r) => setState(() => _selectedRuangan = r),
          validator: (r) => r == null ? 'Pilih ruangan.' : null,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: PickerField(
                    label: 'Jam mulai',
                    text: Fmt.apiTime(_jamMulai),
                    fillColor: AppColors.surface,
                    semanticLabel: 'Jam mulai',
                    onTap: () => _pickTime(isStart: true),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: PickerField(
                    label: 'Jam selesai',
                    text: Fmt.apiTime(_jamSelesai),
                    fillColor: AppColors.surface,
                    semanticLabel: 'Jam selesai',
                    onTap: () => _pickTime(isStart: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Bentrok ruangan dan jam dicek otomatis saat disimpan.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: PickerField(
                label: 'Tanggal mulai',
                text: Fmt.date(_tanggalMulai),
                fillColor: AppColors.surface,
                semanticLabel: 'Tanggal mulai',
                onTap: () => _pickDate(isStart: true),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: PickerField(
                label: 'Tanggal selesai',
                text: Fmt.date(_tanggalSelesai),
                fillColor: AppColors.surface,
                semanticLabel: 'Tanggal selesai',
                onTap: () => _pickDate(isStart: false),
              ),
            ),
          ],
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Jadwal aktif',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
              Switch(
                value: _aktif,
                activeThumbColor: AppColors.white,
                activeTrackColor: AppColors.primary,
                onChanged: (v) => setState(() => _aktif = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
