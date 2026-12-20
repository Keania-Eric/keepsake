import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/assets.dart';
import '../../utils/context_ext.dart';
import '../app_pressable.dart';

/// One row of the print-ready checklist.
@immutable
class AppChecklistItem {
  const AppChecklistItem({
    required this.label,
    required this.done,
    this.actionLabel,
    this.onAction,
  });

  final String label;

  /// Done shows an ink check; otherwise a terracotta alert.
  final bool done;
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// Checklist rows (06 Your book, 06a More menu): 20 pt icon, 15 pt label,
/// optional terracotta action ("Swap", "Add") on the right. Rows are 42 apart.
class AppChecklist extends StatelessWidget {
  const AppChecklist({super.key, required this.items});

  final List<AppChecklistItem> items;

  static const _icon = 20.0;
  static const _rowHeight = 42.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          MergeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _rowHeight),
              child: Row(
                spacing: AppSpacing.s10,
                children: [
                  SvgPicture.asset(
                    item.done ? AppIcons.checkFilledSmall : AppIcons.alert,
                    width: _icon,
                    height: _icon,
                    semanticsLabel: item.done ? 'Done' : 'Needs attention',
                  ),
                  Expanded(
                    child: Text(
                      item.label,
                      style: text.body.copyWith(color: colors.textMuted),
                    ),
                  ),
                  if (item.actionLabel case final String action)
                    AppPressable(
                      key: Key('checklist.action.$action'),
                      onTap: item.onAction,
                      // Fills the 42 pt row; Figma rows are 42 apart.
                      child: SizedBox(
                        height: _rowHeight,
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            action,
                            style: text.bodySMedium.copyWith(
                              color: colors.accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
