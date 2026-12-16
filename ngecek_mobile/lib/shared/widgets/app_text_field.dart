import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Label di atas input (setiap input wajib punya label).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: AppTextStyles.label);
}

/// Input teks dengan label di atas. Tinggi 50, radius 14.
/// Set [isPassword] untuk menampilkan tombol tampil/sembunyikan.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.onChanged,
    this.isPassword = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.helperText,
    this.prefixIcon,
    this.suffix,
    this.fillColor,
    this.inputFormatters,
    this.autofillHints,
    this.errorText,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final bool isPassword;
  final bool enabled;
  final bool readOnly;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final Color? fillColor;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  /// Error dari server (mis. validasi 422) yang ditampilkan di bawah input.
  final String? errorText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final disabledLook = !widget.enabled || widget.readOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(widget.label),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          onChanged: widget.onChanged,
          obscureText: _obscure,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          autofillHints: widget.autofillHints,
          style: AppTextStyles.input.copyWith(
            color: disabledLook ? AppColors.textMuted : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.helperText,
            helperStyle: AppTextStyles.caption,
            helperMaxLines: 2,
            errorText: widget.errorText,
            errorMaxLines: 2,
            fillColor:
                widget.fillColor ??
                (disabledLook ? AppColors.primaryLight : AppColors.surface),
            constraints: widget.maxLines == 1
                ? const BoxConstraints(minHeight: AppSizes.inputHeight)
                : null,
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon, color: AppColors.primary, size: 20)
                : null,
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: _obscure
                        ? 'Tampilkan kata sandi'
                        : 'Sembunyikan kata sandi',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.iconInactive,
                    ),
                  )
                : widget.suffix,
          ),
        ),
      ],
    );
  }
}

/// Dropdown dengan label, gaya sama seperti [AppTextField].
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.value,
    this.hint,
    this.validator,
    this.enabled = true,
  });

  final String label;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final T? value;
  final String? hint;
  final String? Function(T?)? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<T>(
          // Key ikut nilai supaya dropdown ter-update bila nilai diubah dari luar.
          key: ValueKey<Object?>(value),
          initialValue: items.contains(value) ? value : null,
          isExpanded: true,
          validator: validator,
          onChanged: enabled ? onChanged : null,
          style: AppTextStyles.input,
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.input),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.iconInactive,
          ),
          hint: hint != null
              ? Text(
                  hint!,
                  style: AppTextStyles.input.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : null,
          decoration: const InputDecoration(
            constraints: BoxConstraints(minHeight: AppSizes.inputHeight),
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item,
                child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
      ],
    );
  }
}

/// Field yang tampil seperti input tetapi membuka picker saat diketuk
/// (tanggal, jam, gedung). Label opsional karena di kartu Beranda
/// labelnya diwakili ikon + [semanticLabel].
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.text,
    required this.onTap,
    required this.semanticLabel,
    this.label,
    this.icon,
    this.showChevron = false,
    this.isPlaceholder = false,
    this.fillColor = AppColors.background,
    this.errorText,
  });

  final String text;
  final VoidCallback? onTap;
  final String semanticLabel;
  final String? label;
  final IconData? icon;
  final bool showChevron;
  final bool isPlaceholder;
  final Color fillColor;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.input);
    final hasError = errorText != null;
    final field = Semantics(
      button: true,
      label: '$semanticLabel: $text',
      excludeSemantics: true,
      child: Material(
        color: fillColor,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: hasError ? AppColors.dangerFg : AppColors.inputBorder,
            width: 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.primary, size: 20),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isPlaceholder
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (showChevron)
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.iconInactive,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (label == null && !hasError) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          FieldLabel(label!),
          const SizedBox(height: AppSpacing.sm),
        ],
        field,
        if (hasError) ...[
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xl),
            child: Text(
              errorText!,
              style: AppTextStyles.caption.copyWith(color: AppColors.dangerFg),
            ),
          ),
        ],
      ],
    );
  }
}

/// Pilihan tombol berjajar (mis. Kondisi: Baik / Perbaikan / Rusak).
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final List<T> options;
  final T? value;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          container: true,
          label: label,
          child: Row(
            children: [
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _ChoiceButton(
                    label: labelOf(options[i]),
                    selected: options[i] == value,
                    onTap: () => onChanged(options[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.input);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide.none
              : const BorderSide(color: AppColors.inputBorder, width: 1.5),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: 46,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kolom pencarian dengan ikon kaca pembesar (daftar admin).
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      textField: true,
      label: hint,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.input,
        decoration: InputDecoration(
          hintText: hint,
          constraints: const BoxConstraints(minHeight: AppSizes.inputHeight),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.iconInactive,
          ),
        ),
      ),
    );
  }
}

/// Deretan chip filter yang bisa digeser horizontal (Semua / Menunggu / ...).
class FilterChipBar<T> extends StatelessWidget {
  const FilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.page),
  });

  final List<T> options;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.minTouch,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
        itemBuilder: (context, i) {
          final option = options[i];
          final isSelected = option == selected;
          final radius = BorderRadius.circular(AppRadius.chip);
          return Semantics(
            button: true,
            selected: isSelected,
            child: Material(
              color: isSelected ? AppColors.primary : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: isSelected
                    ? BorderSide.none
                    : const BorderSide(
                        color: AppColors.inputBorder,
                        width: 1.5,
                      ),
              ),
              child: InkWell(
                borderRadius: radius,
                onTap: () => onSelected(option),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x5,
                  ),
                  child: Center(
                    child: Text(
                      labelOf(option),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppColors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
