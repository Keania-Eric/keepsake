import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/features/edit/edit_screen.dart';
import 'package:keepsake/features/edit/edit_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/golden.dart';
import '../../helpers/screen.dart';

typedef _Steps = Future<void> Function(WidgetTester tester);

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

/// 09–09l: each state reached the way a person would get there.
void main() {
  final cases = <(String, EditScreen, _Steps?, double)>[
    ('09_edit_a_spread_layout', const EditScreen(), null, 0),
    ('09a_grid_page_one_photo_selected', const EditScreen(spread: 6), null, 0),
    (
      '09b_adjust_a_photo',
      const EditScreen(tab: EditTab.adjust),
      (t) async {
        final r = t.getRect(find.byKey(const Key('edit.zoom')));
        await t.tapAt(Offset(r.left + r.width * 0.15, r.center.dy));
        await t.pumpAndSettle();
      },
      0,
    ),
    (
      '09c_caption',
      const EditScreen(tab: EditTab.caption, autofocusCaption: false),
      null,
      301,
    ),
    (
      '09d_grid_with_empty_slots',
      const EditScreen(),
      (t) => _tap(t, 'edit.layout.grid'),
      0,
    ),
    (
      '09e_add_a_photo_sheet',
      const EditScreen(),
      (t) async {
        await _tap(t, 'edit.layout.grid');
        await _tap(t, 'edit.slot.r1');
      },
      0,
    ),
    (
      '09f_pair_with_an_empty_slot',
      const EditScreen(),
      (t) => _tap(t, 'edit.layout.pair'),
      0,
    ),
    ('09g_photo_may_print_soft', const EditScreen(), null, 0),
    (
      '09h_text_layout',
      const EditScreen(),
      (t) => _tap(t, 'edit.layout.text'),
      0,
    ),
    (
      '09i_text_page_caption_tab',
      const EditScreen(autofocusCaption: false),
      (t) async {
        await _tap(t, 'edit.layout.text');
        await _tap(t, 'segmented.Caption');
      },
      301,
    ),
    (
      '09j_page_1_title_selected',
      const EditScreen(),
      (t) async {
        final r = t.getRect(find.byKey(const Key('edit.spreads')));
        await t.tapAt(Offset(r.left + r.width * 0.25, r.top + 20));
        await t.pumpAndSettle();
      },
      0,
    ),
    (
      '09k_page_1_photo_added',
      const EditScreen(),
      (t) async {
        final r = t.getRect(find.byKey(const Key('edit.spreads')));
        await t.tapAt(Offset(r.left + r.width * 0.25, r.top + 20));
        await t.pumpAndSettle();
        await _tap(t, 'edit.layout.gallery');
      },
      0,
    ),
    (
      '09l_page_1_grid_empty_slots',
      const EditScreen(),
      (t) async {
        final r = t.getRect(find.byKey(const Key('edit.spreads')));
        await t.tapAt(Offset(r.left + r.width * 0.25, r.top + 20));
        await t.pumpAndSettle();
        await _tap(t, 'edit.layout.grid');
      },
      0,
    ),
  ];
  for (final (name, screen, steps, keyboard) in cases) {
    testWidgets(name, (tester) async {
      await pumpScreen(
        tester,
        screen,
        books: await figmaDraftRepo(tester),
        reduceMotion: true,
        keyboard: keyboard,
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
