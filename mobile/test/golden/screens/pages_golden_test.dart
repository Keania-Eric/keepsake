import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/features/pages/pages_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/golden.dart';
import '../../helpers/screen.dart';

typedef _Steps = Future<void> Function(WidgetTester tester);

Future<TestGesture> _lift(WidgetTester t, int i) async {
  final g = await t.startGesture(
    t.getCenter(find.byKey(Key('pages.spread.$i'))),
  );
  await t.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  await g.moveBy(const Offset(0, 20));
  await t.pump();
  return g;
}

Future<void> _openSheet(WidgetTester t) async {
  final g = await _lift(t, 2);
  final bin = t.getCenter(find.byKey(const Key('pages.bin')));
  await g.moveTo(bin);
  await t.pump();
  await g.up();
  await t.pumpAndSettle();
}

/// 10–10f.
void main() {
  final cases = <(String, _Steps?, bool)>[
    ('10_all_pages', null, false),
    (
      '10a_dragging_a_spread_bin_appears',
      (t) async {
        final g = await _lift(t, 6);
        await g.moveTo(const Offset(204, 606)); // Figma 10a: ghost at 113,594
        await t.pump();
      },
      false,
    ),
    (
      '10b_over_the_bin_release_to_remove',
      (t) async {
        final g = await _lift(t, 6);
        await g.moveTo(t.getCenter(find.byKey(const Key('pages.bin'))));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      },
      false,
    ),
    ('10c_remove_sheet_page_or_spread', _openSheet, false),
    (
      '10d_one_page_removed_undo',
      (t) async {
        await _openSheet(t);
        await t.tap(find.byKey(const Key('pages.remove.right')));
        await t.pumpAndSettle();
      },
      false,
    ),
    (
      '10e_spread_removed_undo',
      (t) async {
        await _openSheet(t);
        await t.tap(find.byKey(const Key('pages.remove.both')));
        await t.pumpAndSettle();
      },
      false,
    ),
    ('10f_at_24_pages_spread_removal_off', _openSheet, true),
  ];
  for (final (name, steps, short) in cases) {
    testWidgets(name, (tester) async {
      await pumpScreen(
        tester,
        const PagesScreen(),
        books: await figmaDraftRepo(
          tester,
          edit: short ? (b) => b.copyWith(pageCount: 24) : null,
        ),
        reduceMotion: true,
      );
      await steps?.call(tester);
      await precacheImages(tester, settle: false);
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
