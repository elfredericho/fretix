import 'package:forui/forui.dart';
import 'package:flutter/services.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

/// Kolom isian dengan label di atas, pesan error, dan teks bantuan.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.textController,
    this.errorText,
    this.helperText,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.prefix,
    this.textStyle,
    this.obscureText = false,
    this.suffix,
    this.maxLines = 1,
    this.minLines,
  });

  final String label;
  final TextEditingController textController;
  final String? errorText;
  final String? helperText;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final Widget? prefix;
  final TextStyle? textStyle;
  final bool obscureText;
  final Widget? suffix;
  final int maxLines;
  final int? minLines;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final hasError = errorText != null;
    final borderRadius = BorderRadius.circular(12);

    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontWeight: FontWeight.w500,
            color: hasError ? fColors.destructive : fColors.foreground,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: textController,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          maxLength: maxLength,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: textStyle ?? fTypography.body.xs,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: hasError
                ? fColors.destructive.withValues(alpha: 0.06)
                : fColors.background,
            hintText: hintText,
            hintStyle: fTypography.body.xs.copyWith(
              color: fColors.mutedForeground,
            ),
            counterText: '',
            prefixIcon: prefix,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: border(hasError ? fColors.destructive : fColors.border),
            enabledBorder: border(
              hasError ? fColors.destructive : fColors.border,
            ),
            focusedBorder: border(
              hasError ? fColors.destructive : fColors.primary,
              width: 1.5,
            ),
            suffixIcon: suffix,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
          ),
          obscureText: obscureText,
          autocorrect: !obscureText,
          enableSuggestions: !obscureText,
          maxLines: obscureText ? 1 : maxLines,
          minLines: obscureText ? null : minLines,
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.destructive,
              ),
            ),
          )
        else if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              helperText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}

/// Satu pilihan di dropdown.
class DropdownOption<T> {
  const DropdownOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Dropdown dengan label opsional di atasnya.
class LabeledDropdown<T> extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.label,
    this.height = 48,
    this.isEnabled = true,
    this.helperText,
    this.errorText,
  });

  final T value;
  final List<DropdownOption<T>> options;
  final ValueChanged<T> onChanged;
  final String? label;
  final double height;
  final bool isEnabled;
  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: fTypography.body.xs2.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: fColors.background,
            border: Border.all(color: fColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              borderRadius: BorderRadius.circular(12),
              dropdownColor: fColors.background,
              icon: Icon(
                FLucideIcons.chevronDown,
                size: 18,
                color: fColors.mutedForeground,
              ),
              style: fTypography.body.xs,
              items: [
                for (final option in options)
                  DropdownMenuItem<T>(
                    value: option.value,
                    child: Text(option.label),
                  ),
              ],
              onChanged: isEnabled
                  ? (selected) {
                      if (selected != null) onChanged(selected);
                    }
                  : null,
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.destructive,
              ),
            ),
          )
        else if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              helperText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}

/// Kolom tanggal: ketuk untuk memilih lewat kalender, silang untuk mengosongkan.
class LabeledDateField extends StatelessWidget {
  const LabeledDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
    this.errorText,
    this.isEnabled = true,
    this.isClearable = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? helperText;
  final String? errorText;
  final bool isEnabled;
  final bool isClearable;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final hasError = errorText != null;
    final selected = value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontWeight: FontWeight.w500,
            color: hasError ? fColors.destructive : fColors.foreground,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: isEnabled ? () => _pickDate(context) : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: hasError
                  ? fColors.destructive.withValues(alpha: 0.06)
                  : (isEnabled ? fColors.background : fColors.secondary),
              border: Border.all(
                color: hasError ? fColors.destructive : fColors.border,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected == null
                        ? 'Pilih tanggal'
                        : tanggalDenganTahun(selected),
                    style: fTypography.body.xs.copyWith(
                      color: selected == null
                          ? fColors.mutedForeground
                          : fColors.foreground,
                    ),
                  ),
                ),
                if (selected != null && isClearable && isEnabled)
                  GestureDetector(
                    onTap: () => onChanged(null),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(
                        FLucideIcons.x,
                        size: 16,
                        color: fColors.mutedForeground,
                      ),
                    ),
                  )
                else
                  Icon(
                    FLucideIcons.calendar,
                    size: 18,
                    color: fColors.mutedForeground,
                  ),
              ],
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.destructive,
              ),
            ),
          )
        else if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              helperText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}

/// Saklar dengan label dan keterangan di kirinya.
class LabeledSwitch extends StatelessWidget {
  const LabeledSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Semantics(
      label: label,
      toggled: value,
      button: true,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: fTypography.body.xs2.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (description != null)
                    Text(
                      description!,
                      style: fTypography.body.xs2.copyWith(
                        fontSize: 11,
                        color: fColors.mutedForeground,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44,
              height: 24,
              padding: const EdgeInsets.all(2),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: value ? fColors.primary : fColors.muted,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kolom cari dengan ikon kaca pembesar (dipakai juga di halaman admin lain).
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.textController,
    required this.onChanged,
    this.hintText = 'Cari...',
    this.height = 48,
    this.fillColor,
  });

  final TextEditingController textController;
  final ValueChanged<String> onChanged;
  final String hintText;
  final double height;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final borderRadius = BorderRadius.circular(12);

    OutlineInputBorder border(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return SizedBox(
      height: height,
      child: TextField(
        controller: textController,
        onChanged: onChanged,
        style: fTypography.body.xs,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: fillColor ?? fColors.background,
          hintText: hintText,
          hintStyle: fTypography.body.xs.copyWith(
            color: fColors.mutedForeground,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 8),
            child: Icon(
              FLucideIcons.search,
              size: 18,
              color: fColors.mutedForeground,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: (height - 20) / 2,
          ),
          border: border(fColors.border),
          enabledBorder: border(fColors.border),
          focusedBorder: border(fColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Kolom jam (24 jam): ketuk untuk memilih lewat pemilih jam.
class LabeledTimeField extends StatelessWidget {
  const LabeledTimeField({
    super.key,
    required this.label,
    required this.minutesOfDay,
    required this.onChanged,
    this.helperText,
    this.errorText,
    this.isEnabled = true,
  });

  final String label;

  /// Menit sejak tengah malam (17:30 = 1050), kosong = belum dipilih.
  final int? minutesOfDay;
  final ValueChanged<int> onChanged;
  final String? helperText;
  final String? errorText;
  final bool isEnabled;

  Future<void> _pickTime(BuildContext context) async {
    final current = minutesOfDay ?? 10 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) onChanged(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final hasError = errorText != null;
    final selected = minutesOfDay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontWeight: FontWeight.w500,
            color: hasError ? fColors.destructive : fColors.foreground,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: isEnabled ? () => _pickTime(context) : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: hasError
                  ? fColors.destructive.withValues(alpha: 0.06)
                  : (isEnabled ? fColors.background : fColors.secondary),
              border: Border.all(
                color: hasError ? fColors.destructive : fColors.border,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected == null
                        ? 'Pilih jam'
                        : formatJamDariMenit(selected),
                    style: fTypography.body.xs.copyWith(
                      color: selected == null
                          ? fColors.mutedForeground
                          : fColors.foreground,
                    ),
                  ),
                ),
                Icon(
                  FLucideIcons.clock4,
                  size: 18,
                  color: fColors.mutedForeground,
                ),
              ],
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.destructive,
              ),
            ),
          )
        else if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              helperText!,
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}
