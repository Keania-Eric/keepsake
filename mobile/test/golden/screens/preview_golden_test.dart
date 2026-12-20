import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/cover_design.dart';
import 'package:keepsake/features/preview/preview_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/golden.dart';
import '../../helpers/screen.dart';

typedef _Steps = Future<void> Function(WidgetTester tester);

/// 11, 11a, 11b, with the photo-wrap cover Figma previews.
void main() {
  final cases = <(String, PreviewScreen, _Steps?)>[
    ('11_flip_book_preview', const PreviewScreen(), null),
    (
      '11a_leave_the_preview',
      const PreviewScreen(),
      (t) async {
        await t.tap(find.byKey(const Key('navBar.leading')));
        await t.pumpAndSettle();
      },
    ),
    ('11b_sneak_peek_shared_link', const PreviewScreen(peek: true), null),
  ];
  for (final (name, screen, steps) in cases) {
    testWidgets(name, (tester) async {
      await pumpScreen(
        tester,
        screen,
        books: await figmaDraftRepo(
          tester,
          edit: (b) => b.copyWith(
            cover: b.cover.copyWith(
              template: CoverTemplate.photoWrap,
              wrapMode: PhotoWrapMode.aboveTitle,
              wrapPhoto: b.coverPhoto,
            ),
          ),
        ),
        reduceMotion: true,
      );
      await steps?.call(tester);
      await precacheImages(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
