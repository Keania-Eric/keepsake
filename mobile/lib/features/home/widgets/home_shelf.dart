import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/book/app_shelf_spine.dart';
import '../../../data/models/book.dart';

/// "Your shelf" (02): spines standing on a 2 pt ink line. Scrolls sideways
/// once there are more books than fit.
class HomeShelf extends StatelessWidget {
  const HomeShelf({super.key, required this.books, required this.onOpen});

  final List<Book> books;
  final ValueChanged<Book> onOpen;

  static const _line = 2.0;
  static const _gap = 5.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: _gap,
            children: [
              for (final b in books)
                Semantics(
                  button: true,
                  label: 'Open ${b.title}',
                  excludeSemantics: true,
                  child: GestureDetector(
                    key: Key('home.spine.${b.id}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onOpen(b),
                    child: AppShelfSpine(
                      title: b.title,
                      board: b.spine.board,
                      ink: b.spine.ink,
                      width: b.spine.width,
                      height: b.spine.height,
                      pattern: b.spine.pattern,
                      motif: b.spine.motif,
                      largeTitle: b.spine.largeTitle,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: _line,
          child: ColoredBox(color: context.colors.ink),
        ),
      ],
    );
  }
}
