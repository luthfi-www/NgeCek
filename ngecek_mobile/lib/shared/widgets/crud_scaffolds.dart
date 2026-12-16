import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_header.dart';
import 'app_text_field.dart';
import 'primary_button.dart';
import 'state_views.dart';
import 'status_chip.dart';

/// Kartu baris item generik untuk daftar CRUD Admin (mengikuti desain A3 — Daftar Ruangan).
class CrudEntityCard extends StatelessWidget {
  const CrudEntityCard({
    super.key,
    required this.title,
    required this.subtitleLines,
    required this.onEdit,
    required this.onDelete,
    this.chipLabel,
    this.chipTone,
  });

  final String title;
  final List<String> subtitleLines;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String? chipLabel;
  final StatusTone? chipTone;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x3,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(title, style: AppTextStyles.cardTitle),
                    if (chipLabel != null && chipTone != null)
                      StatusChip(label: chipLabel!, tone: chipTone!),
                  ],
                ),
                for (final line in subtitleLines) ...[
                  const SizedBox(height: 3),
                  Text(
                    line,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          SquareIconButton(
            icon: Icons.edit_outlined,
            semanticLabel: 'Ubah $title',
            onPressed: onEdit,
          ),
          const SizedBox(width: AppSpacing.md),
          SquareIconButton(
            icon: Icons.delete_outline_rounded,
            semanticLabel: 'Hapus $title',
            danger: true,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// Kerangka layar daftar CRUD generik (pencarian + state async + kartu + tombol tambah kuning).
/// Dipakai ulang oleh Gedung, Ruangan, Fasilitas, dan Mata Kuliah tanpa duplikasi kode.
class CrudListScaffold<T> extends StatefulWidget {
  const CrudListScaffold({
    super.key,
    required this.title,
    required this.searchHint,
    required this.addButtonLabel,
    required this.asyncItems,
    required this.matchesQuery,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onAdd,
    required this.onBack,
    this.emptyTitle = 'Belum ada data',
    this.emptyMessage = 'Tambahkan data baru lewat tombol di bawah.',
  });

  final String title;
  final String searchHint;
  final String addButtonLabel;
  final AsyncValue<List<T>> asyncItems;
  final bool Function(T item, String query) matchesQuery;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onAdd;
  final VoidCallback onBack;
  final String emptyTitle;
  final String emptyMessage;

  @override
  State<CrudListScaffold<T>> createState() => _CrudListScaffoldState<T>();
}

class _CrudListScaffoldState<T> extends State<CrudListScaffold<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: widget.title,
            showBack: true,
            backLabel: 'Kembali ke kelola data',
            onBack: widget.onBack,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.x3,
              AppSpacing.page,
              AppSpacing.lg,
            ),
            child: ResponsiveCenter(
              child: AppSearchField(
                hint: widget.searchHint,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          ),
          Expanded(
            child: AsyncValueView<List<T>>(
              value: widget.asyncItems,
              onRetry: widget.onRefresh,
              isEmpty: (all) =>
                  all.where((i) => widget.matchesQuery(i, q)).isEmpty,
              empty: EmptyState(
                title: q.isEmpty
                    ? widget.emptyTitle
                    : 'Tidak ada hasil pencarian',
                message: q.isEmpty
                    ? widget.emptyMessage
                    : 'Coba kata kunci lain.',
              ),
              data: (all) {
                final filtered = q.isEmpty
                    ? all
                    : all.where((i) => widget.matchesQuery(i, q)).toList();
                return RefreshIndicator(
                  onRefresh: widget.onRefresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      AppSpacing.xs,
                      AppSpacing.page,
                      AppSpacing.x4,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.lg),
                    itemBuilder: (context, index) => ResponsiveCenter(
                      child: widget.itemBuilder(context, filtered[index]),
                    ),
                  ),
                );
              },
            ),
          ),
          BottomActionBar(
            child: ResponsiveCenter(
              child: PrimaryButton(
                label: widget.addButtonLabel,
                icon: Icons.add_rounded,
                variant: ButtonVariant.accent,
                onPressed: widget.onAdd,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kerangka layar form tambah/ubah CRUD generik (mengikuti desain A4 — Form Ruangan).
class CrudFormScaffold extends StatelessWidget {
  const CrudFormScaffold({
    super.key,
    required this.title,
    required this.formKey,
    required this.submitLabel,
    required this.saving,
    required this.onSubmit,
    required this.onBack,
    required this.fields,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final String submitLabel;
  final bool saving;
  final VoidCallback onSubmit;
  final VoidCallback onBack;
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader(
            title: title,
            showBack: true,
            backLabel: 'Kembali',
            onBack: onBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.x4,
                AppSpacing.page,
                AppSpacing.x4,
              ),
              child: ResponsiveCenter(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < fields.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.xxl),
                        fields[i],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          BottomActionBar(
            child: ResponsiveCenter(
              child: PrimaryButton(
                label: submitLabel,
                loading: saving,
                onPressed: onSubmit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
