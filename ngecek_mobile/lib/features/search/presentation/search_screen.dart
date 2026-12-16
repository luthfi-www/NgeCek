import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scrollable_blue_header.dart';
import '../../room/data/room_repository.dart';
import 'search_filter_provider.dart';

/// Layar 3 — Cari Ruangan (form pencarian lengkap di tab Cari).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kapasitasCtrl;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final current = ref.read(searchFilterProvider);
    _kapasitasCtrl = TextEditingController(
      text: current.kapasitasMin?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _kapasitasCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(SearchFilter filter) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: filter.tanggal,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028),
    );
    if (picked != null) {
      ref
          .read(searchFilterProvider.notifier)
          .update(filter.copyWith(tanggal: picked));
    }
  }

  Future<void> _pickTime(SearchFilter filter, {required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? filter.jamMulai : filter.jamSelesai,
    );
    if (picked == null) return;

    final next = isStart
        ? filter.copyWith(jamMulai: picked)
        : filter.copyWith(jamSelesai: picked);

    setState(() {
      _timeError = next.jamSelesai.minutes <= next.jamMulai.minutes
          ? 'Jam selesai harus lebih besar dari jam mulai.'
          : null;
    });
    ref.read(searchFilterProvider.notifier).update(next);
  }

  void _submit(SearchFilter filter) {
    if (!_formKey.currentState!.validate()) return;
    if (filter.jamSelesai.minutes <= filter.jamMulai.minutes) {
      setState(() {
        _timeError = 'Jam selesai harus lebih besar dari jam mulai.';
      });
      return;
    }

    final rawKap = _kapasitasCtrl.text.trim();
    final kap = rawKap.isEmpty ? null : int.tryParse(rawKap);
    ref.read(searchFilterProvider.notifier).update(
      kap == null
          ? filter.copyWith(clearKapasitas: true)
          : filter.copyWith(kapasitasMin: kap),
    );
    context.push(AppRoutes.searchResults);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(searchFilterProvider);
    final gedungList = ref.watch(gedungListProvider).asData?.value ?? const [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: kHeaderScrollPhysics,
        slivers: [
          SliverToBoxAdapter(
            child: ScrollableBlueHeader(
              title: 'Cari Ruangan',
              subtitle: 'Pilih waktu dan gedung, kami cek jadwal ruangannya.',
              large: true,
              overlapFraction: 0.24,
              decorCircles: const [
                HeaderDecorCircle(size: 190, top: -70, right: -40),
                HeaderDecorCircle(
                  size: 30,
                  top: 86,
                  right: 34,
                  color: AppColors.accent,
                ),
              ],
              overlapChild: Form(
                key: _formKey,
                child: AppCard(
                  elevated: true,
                  radius: AppRadius.panel,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                    vertical: AppSpacing.x5,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PickerField(
                        label: 'Tanggal',
                        text: Fmt.dayLong(filter.tanggal),
                        icon: Icons.calendar_today_outlined,
                        semanticLabel: 'Tanggal pencarian',
                        onTap: () => _pickDate(filter),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: PickerField(
                              label: 'Jam mulai',
                              text: Fmt.time(filter.jamMulai),
                              icon: Icons.access_time_rounded,
                              semanticLabel: 'Jam mulai',
                              onTap: () => _pickTime(filter, isStart: true),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: PickerField(
                              label: 'Jam selesai',
                              text: Fmt.time(filter.jamSelesai),
                              icon: Icons.access_time_rounded,
                              semanticLabel: 'Jam selesai',
                              errorText: _timeError,
                              onTap: () => _pickTime(filter, isStart: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppDropdownField<Gedung?>(
                        label: 'Gedung',
                        items: <Gedung?>[null, ...gedungList],
                        value: gedungList
                            .where((g) => g.id == filter.gedung?.id)
                            .firstOrNull,
                        itemLabel: (g) => g?.namaGedung ?? 'Semua gedung',
                        onChanged: (g) {
                          ref
                              .read(searchFilterProvider.notifier)
                              .update(
                                g == null
                                    ? filter.copyWith(clearGedung: true)
                                    : filter.copyWith(gedung: g),
                              );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppTextField(
                        label: 'Kapasitas minimum (opsional)',
                        controller: _kapasitasCtrl,
                        hint: 'Contoh: 30',
                        keyboardType: TextInputType.number,
                        fillColor: AppColors.background,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        suffix: const Padding(
                          padding: EdgeInsets.only(
                            right: AppSpacing.x3,
                            top: 14,
                          ),
                          child: Text('kursi', style: AppTextStyles.bodyMuted),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return null;
                          }
                          final n = int.tryParse(v.trim());
                          if (n == null || n <= 0) {
                            return 'Kapasitas harus lebih dari 0.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      PrimaryButton(
                        label: 'Cari Ruangan',
                        icon: Icons.search_rounded,
                        variant: ButtonVariant.accent,
                        onPressed: () => _submit(filter),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page + AppSpacing.sm,
              AppSpacing.xxl,
              AppSpacing.page + AppSpacing.sm,
              AppSpacing.x6,
            ),
            sliver: SliverToBoxAdapter(
              child: ResponsiveCenter(
                child: Text(
                  'Status ruangan dihitung dari jadwal kuliah yang tersimpan di sistem.',
                  style: AppTextStyles.bodySmall,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
