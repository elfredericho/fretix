import 'package:flutter/services.dart';
import 'package:fretix/core/theme/index.dart';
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
