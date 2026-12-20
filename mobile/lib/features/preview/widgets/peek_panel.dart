import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/book.dart';

/// 11b's lower half: the book's name, a line about the peek, three facts
/// and the way in for the friend. No editing, no price.
class PeekPanel extends StatelessWidget {
  const PeekPanel({super.key, required this.book, required this.onMakeOwn});

  final Book book;
  final VoidCallback onMakeOwn;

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
          'A friend shared this sneak peek of their printed photo book. '
          'Swipe or tap the book to flip through it.',
          style: text.bodyLoose.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s16),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final f in ['${book.pageCount} pages', format, 'Printing now'])
              _Fact(f),
          ],
        ),
        const SizedBox(height: AppSpacing.s32 + 3),
        AppButton(
          key: const Key('preview.makeOwn'),
          label: 'Make your own book',
          onPressed: onMakeOwn,
        ),
        const SizedBox(height: AppSpacing.minTouch),
      ],
    );
  }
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
