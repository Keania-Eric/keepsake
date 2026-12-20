import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/context_ext.dart';
import '../app_pressable.dart';

/// One colour option.
typedef AppSwatch = ({String name, Color color});

/// Cover shade swatches (08): label with the chosen name on the right, then
/// 38 pt circles; the selected one gets an ink ring with a 3 pt paper gap.
class AppSwatchPicker extends StatelessWidget {
  const AppSwatchPicker({
    super.key,
    required this.label,
    required this.swatches,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<AppSwatch> swatches;
  final int selected;
  final ValueChanged<int> onChanged;

  static const _size = 38.0;
  static const _gap = 3.0;
  static const _ring = 2.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: text.fieldLabel.copyWith(color: colors.textSecondary),
              ),
            ),
            Text(
              swatches[selected].name,
              style: AppTypography.weight(text.fieldLabel, 500),
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.s16,
          runSpacing: AppSpacing.s12,
          children: [
            for (final (i, s) in swatches.indexed)
              AppPressable(
                key: Key('swatch.${s.name}'),
                selected: i == selected,
                onTap: () => onChanged(i),
                semanticLabel: s.name,
                child: Container(
                  width: _size,
                  height: _size,
                  decoration: BoxDecoration(
                    color: s.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.swatchEdge),
                    boxShadow: i == selected
                        ? [
                            BoxShadow(
                              color: colors.ink,
                              spreadRadius: _gap + _ring,
                            ),
                            BoxShadow(
                              color: colors.surfacePaper,
                              spreadRadius: _gap,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
