import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';

/// Labelled field with a hairline underline (13 Payment: Card number,
/// Expiry, CVV).
class AppUnderlineField extends StatelessWidget {
  const AppUnderlineField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s2,
      children: [
        Text(label, style: text.label.copyWith(color: colors.textSecondary)),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          obscureText: obscureText,
          onChanged: onChanged,
          style: text.input,
          cursorColor: colors.ink,
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: text.input.copyWith(color: colors.textDisabled),
            // Figma: value 21 below the label top, underline 6 below it.
            contentPadding: const EdgeInsets.only(
              top: AppSpacing.s2,
              bottom: AppSpacing.s6,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colors.lineDefault),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colors.ink),
            ),
          ),
        ),
      ],
    );
  }
}
