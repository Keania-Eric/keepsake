import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../edit_view_model.dart';

/// Caption preview under the layout tiles: serif italic, counter right,
/// hairline below. Tap to edit it on the Caption tab.
class CaptionRow extends StatelessWidget {
  const CaptionRow({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  static const minHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.text;
    final empty = text.isEmpty;
    return AppPressable(
      key: const Key('edit.captionRow'),
      onTap: onTap,
      semanticLabel: empty ? 'Add a caption' : 'Caption: $text',
      child: Container(
        constraints: const BoxConstraints(minHeight: minHeight),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.lineSoft)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                empty ? 'Add a caption' : text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.captionInput.copyWith(
                  color: empty ? colors.textFaint : colors.ink,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Text(
              '${text.characters.length}/${EditViewModel.maxCaption}',
              style: t.counter.copyWith(color: colors.textFaint),
            ),
          ],
        ),
      ),
    );
  }
}
