import 'package:material_ui/material_ui.dart';

import '../../theme/app_radii.dart';
import '../../theme/app_spacing.dart';
import '../../utils/context_ext.dart';
import 'app_choice_surface.dart';

/// One type option: label and the "Aa" sample style.
typedef AppTypeOption = ({String label, TextStyle sample});

/// Type choice (08): a row of equal tiles, each an "Aa" sample over a
/// caption.
class AppTypeChoice extends StatelessWidget {
  const AppTypeChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<AppTypeOption> options;
  final int selected;
  final ValueChanged<int> onChanged;

  static const _tileHeight = 62.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Row(
      spacing: AppSpacing.s8,
      children: [
        for (final (i, o) in options.indexed)
          Expanded(
            child: AppChoiceSurface(
              key: Key('typeChoice.${o.label}'),
              selected: i == selected,
              onTap: () => onChanged(i),
              radius: AppRadii.md,
              semanticLabel: o.label,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _tileHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Aa', style: o.sample),
                        Text(
                          o.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
