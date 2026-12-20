import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_sheet_option.dart';
import '../../../data/models/book.dart';
import '../../../data/models/spread.dart';
import '../pages_view_model.dart';
import 'spread_thumb.dart';

/// 10c / 10f · Remove pages n–m?: one page or the whole spread. Returns the
/// choice, or null on Cancel.
Future<RemovePart?> showRemoveSheet(
  BuildContext context, {
  required Spread spread,
  required Book book,
  required bool canRemoveSpread,
}) => showAppSheet<RemovePart>(
  context: context,
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.s24,
    AppSpacing.s14,
    AppSpacing.s24,
    AppSpacing.s8,
  ),
  builder: (context) =>
      RemoveSheet(spread: spread, book: book, canRemoveSpread: canRemoveSpread),
);

class RemoveSheet extends StatelessWidget {
  const RemoveSheet({
    super.key,
    required this.spread,
    required this.book,
    required this.canRemoveSpread,
  });

  final Spread spread;
  final Book book;
  final bool canRemoveSpread;

  static const _thumb = 86.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final a = spread.number;
    final b = a + 1;
    void pick(RemovePart p) => Navigator.of(context).pop(p);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: _thumb,
              child: SpreadThumb(spread: spread, book: book, small: true),
            ),
            const SizedBox(width: AppSpacing.s14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Remove pages $a–$b?', style: text.titleL),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Remove one page or the whole spread',
                    style: text.label.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        AppSheetOption(
          key: const Key('pages.remove.left'),
          title: 'Only page $a',
          subtitle:
              'Left page. Later pages move back one, and a blank page is '
              'added at the end.',
          onTap: () => pick(RemovePart.left),
        ),
        AppSheetOption(
          key: const Key('pages.remove.right'),
          title: 'Only page $b',
          subtitle:
              'Right page. Later pages move back one, and a blank page is '
              'added at the end.',
          onTap: () => pick(RemovePart.right),
        ),
        AppSheetOption(
          key: const Key('pages.remove.both'),
          title: 'Both pages $a–$b',
          destructive: true,
          subtitle: canRemoveSpread
              ? 'Removes the spread. Your book gets 2 pages shorter.'
              : 'Books need at least ${PagesViewModel.minPages} pages',
          onTap: canRemoveSpread ? () => pick(RemovePart.both) : null,
        ),
        const SizedBox(height: AppSpacing.s8),
        AppButton(
          key: const Key('pages.remove.cancel'),
          label: 'Cancel',
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.compact,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}
