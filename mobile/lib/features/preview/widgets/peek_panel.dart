import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/book.dart';

/// 11b's lower half: the book's name, a line about the peek, three facts
/// and the way in for the friend. No editing, no price. [PeekPanel.shelf]
/// reuses it for the owner's own printed book (DECISIONS 2026-12-22).
class PeekPanel extends StatelessWidget {
  const PeekPanel({super.key, required this.book, required this.onMakeOwn})
    : _line =
          'A friend shared this sneak peek of their printed photo book. '
          'Swipe or tap the book to flip through it.',
      _action = 'Make your own book',
      _actionKey = const Key('preview.makeOwn'),
      busy = false;

  const PeekPanel.shelf({
    super.key,
    required this.book,
    required VoidCallback onOrderCopy,
    this.busy = false,
  }) : onMakeOwn = onOrderCopy,
       _line = 'Swipe or tap the book to flip through it.',
       _action = 'Order another copy',
       _actionKey = const Key('preview.orderCopy');

  final Book book;
  final VoidCallback onMakeOwn;
  final bool busy;
  final String _line;
  final String _action;
  final Key _actionKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final format = switch (book.format) {
      BookFormat.hardcover => 'Linen hardcover',
      BookFormat.softcover => 'Everyday softcover',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(book.title, style: text.displayPeek),
        const SizedBox(height: AppSpacing.s8),
        Text(
          _line,
          style: text.bodyLoose.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s16),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final f in ['${book.pageCount} pages', format, _status])
              _Fact(f),
          ],
        ),
        const SizedBox(height: AppSpacing.s32 + 3),
        AppButton(
          key: _actionKey,
          label: _action,
          onPressed: busy ? null : onMakeOwn,
        ),
        const SizedBox(height: AppSpacing.minTouch),
      ],
    );
  }
}

extension on PeekPanel {
  String get _status => switch (book.status) {
    BookStatus.delivered => 'Delivered',
    _ => 'Printing now',
  };
}

class _Fact extends StatelessWidget {
  const _Fact(this.label);

  final String label;

  static const _height = 28.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10 + 1),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border.all(color: colors.lineSubtle),
        borderRadius: BorderRadius.circular(_height / 2),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(label, style: context.text.label),
      ),
    );
  }
}
