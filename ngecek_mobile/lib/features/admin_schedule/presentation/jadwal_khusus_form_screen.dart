import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/crud_scaffolds.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../admin_data/data/admin_data_repository.dart';
import '../../room/data/room_repository.dart';
import '../data/admin_schedule_repository.dart';

/// Layar A8 — Form Tambah / Ubah Jadwal Khusus.
///
/// Menyesuaikan field secara dinamis sesuai aturan bisnis:
/// - Perubahan: wajib `jadwal_reguler_id`, ruangan & jam baru wajib diisi.
/// - Pembatalan: wajib `jadwal_reguler_id` + tanggal + keterangan.
/// - Pengganti: `jadwal_reguler_id` kosong; mata kuliah, kelas, dosen, ruangan & jam wajib.
class AdminJadwalKhususFormScreen extends ConsumerStatefulWidget {
  const AdminJadwalKhususFormScreen({super.key, this.editId});
  final int? editId;

  @override
  ConsumerState<AdminJadwalKhususFormScreen> createState() =>
      _AdminJadwalKhususFormScreenState();
}

class _AdminJadwalKhususFormScreenState
    extends ConsumerState<AdminJadwalKhususFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kelasCtrl = TextEditingController();
  final _dosenCtrl = TextEditingController();
  final _ketCtrl = TextEditingController();

  JenisJadwalKhusus _jenis = JenisJadwalKhusus.perubahan;
  JadwalReguler? _selectedReguler;
  MataKuliah? _selectedMk;
  Ruangan? _selectedRuangan;
  DateTime _tanggal = DateTime(2026, 12, 12);
  TimeOfDay _jamMulai = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _jamSelesai = const TimeOfDay(hour: 12, minute: 30);
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _kelasCtrl.dispose();
    _dosenCtrl.dispose();
    _ketCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.adminJadwalKhusus);
    }
  }

  void _tryPrefill(
    List<JadwalReguler> regulerList,
    List<MataKuliah> mkList,
    List<Ruangan> ruanganList,
    List<JadwalKhusus> khususList,
  ) {
    if (_prefilled || ruanganList.isEmpty) return;
    _prefilled = true;

    if (widget.editId != null) {
      final found = khususList
          .where((k) => k.id == widget.editId)
          .firstOrNull;
      if (found != null) {
        _jenis = found.jenis;
        _selectedReguler = regulerList
            .where((r) => r.id == found.jadwalRegulerId)
            .firstOrNull;
        _selectedMk = mkList
            .where((m) => m.id == found.mataKuliahId)
            .firstOrNull;
        _selectedRuangan = ruanganList
            .where((r) => r.id == found.ruanganId)
            .firstOrNull;
        _kelasCtrl.text = found.namaKelas;
        _dosenCtrl.text = found.dosen;
        _tanggal = found.tanggal;
        if (found.jamMulai != null) _jamMulai = found.jamMulai!;
        if (found.jamSelesai != null) _jamSelesai = found.jamSelesai!;
        _ketCtrl.text = found.keterangan ?? '';
      }
    }
    _selectedReguler ??= regulerList.firstOrNull;
    _selectedMk ??= mkList.firstOrNull;
    _selectedRuangan ??= ruanganList.firstOrNull;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _tanggal = picked);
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final needsRoomAndTime = _jenis != JenisJadwalKhusus.pembatalan;
    if (needsRoomAndTime && _jamSelesai.minutes <= _jamMulai.minutes) {
      showAppSnackBar(
        context,
        'Jam selesai harus lebih besar dari jam mulai.',
        error: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(adminScheduleRepositoryProvider).saveJadwalKhusus(
        id: widget.editId,
        jenis: _jenis,
        jadwalRegulerId: _jenis == JenisJadwalKhusus.pengganti
            ? null
            : _selectedReguler?.id,
        ruanganId: needsRoomAndTime ? _selectedRuangan?.id : null,
        mataKuliahId: _jenis == JenisJadwalKhusus.pengganti
            ? _selectedMk?.id
            : _selectedReguler?.mataKuliahId,
        namaKelas: _jenis == JenisJadwalKhusus.pengganti
            ? _kelasCtrl.text
            : _selectedReguler?.namaKelas,
        dosen: _jenis == JenisJadwalKhusus.pengganti
            ? _dosenCtrl.text
            : _selectedReguler?.dosen,
        tanggal: _tanggal,
        jamMulai: needsRoomAndTime ? _jamMulai : null,
        jamSelesai: needsRoomAndTime ? _jamSelesai : null,
        keterangan: _ketCtrl.text,
      );
      ref.invalidate(adminJadwalKhususListProvider);
      ref.invalidate(availableNowRoomsProvider);
      if (!mounted) return;
      showAppSnackBar(context, 'Jadwal khusus berhasil disimpan.');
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
    final regulerList =
        ref.watch(adminJadwalRegulerListProvider).asData?.value ?? const [];
    final mkList =
        ref.watch(adminMataKuliahListProvider).asData?.value ?? const [];
    final ruanganList =
        ref.watch(adminRuanganListProvider).asData?.value ?? const [];
    final khususList =
        ref.watch(adminJadwalKhususListProvider).asData?.value ?? const [];
    _tryPrefill(regulerList, mkList, ruanganList, khususList);

    final isPengganti = _jenis == JenisJadwalKhusus.pengganti;
    final needsRoomAndTime = _jenis != JenisJadwalKhusus.pembatalan;

    return CrudFormScaffold(
      title: widget.editId != null
          ? 'Ubah Jadwal Khusus'
          : 'Tambah Jadwal Khusus',
      formKey: _formKey,
      submitLabel: 'Simpan Jadwal Khusus',
      saving: _saving,
      onSubmit: _submit,
      onBack: _back,
      fields: [
        SegmentedChoice<JenisJadwalKhusus>(
          label: 'Jenis',
          options: JenisJadwalKhusus.values,
          value: _jenis,
          labelOf: (j) => j.label,
          onChanged: (j) => setState(() => _jenis = j),
        ),
        if (!isPengganti)
          AppDropdownField<JadwalReguler>(
            label: 'Jadwal reguler terkait',
            items: regulerList,
            value: _selectedReguler,
            itemLabel: (r) => r.labelDropdown,
            onChanged: (r) => setState(() => _selectedReguler = r),
            validator: (r) =>
                r == null ? 'Jadwal reguler terkait wajib dipilih.' : null,
          )
        else ...[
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
                  validator: (v) =>
                      Validators.required(v, field: 'Nama kelas'),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: AppTextField(
                  label: 'Dosen',
                  controller: _dosenCtrl,
                  hint: 'Nama dosen',
                  validator: (v) => Validators.required(v, field: 'Dosen'),
                ),
              ),
            ],
          ),
        ],
        PickerField(
          label: 'Tanggal',
          text: Fmt.dayLong(_tanggal),
          icon: Icons.calendar_today_outlined,
          fillColor: AppColors.surface,
          semanticLabel: 'Tanggal jadwal khusus',
          onTap: _pickDate,
        ),
        if (needsRoomAndTime) ...[
          AppDropdownField<Ruangan>(
            label: 'Ruangan',
            items: ruanganList,
            value: _selectedRuangan,
            itemLabel: (r) => r.kodeRuangan,
            onChanged: (r) => setState(() => _selectedRuangan = r),
            validator: (r) => r == null ? 'Pilih ruangan.' : null,
          ),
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
        ],
        AppTextField(
          label: 'Keterangan',
          controller: _ketCtrl,
          hint: 'Contoh: Pindah ruangan karena AC rusak',
          minLines: 3,
          maxLines: 4,
        ),
      ],
    );
  }
}
