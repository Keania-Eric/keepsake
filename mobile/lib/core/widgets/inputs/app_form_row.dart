import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';

/// Form row (12): label over value, hairline under. 61 pt tall with one
/// line. Also the address and report sheets from 15b.
class AppFormRow extends StatelessWidget {
  const AppFormRow({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.hint,
    this.maxLines = 1,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;

  /// Shown while empty; the label when null.
  final String? hint;
  final int maxLines;
  final int? maxLength;

  static const _labelGap = 3.0;
  static const _bottom = AppSpacing.s20;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.lineSoft)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: _bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: text.fieldLabel.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: _labelGap),
            TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              minLines: 1,
              maxLines: maxLines,
              maxLength: maxLength,
              style: text.rowValue,
              cursorColor: colors.ink,
              decoration: InputDecoration.collapsed(
                hintText: hint ?? label,
                hintStyle: text.rowValue.copyWith(color: colors.textDisabled),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
