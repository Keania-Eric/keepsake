import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/spread.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/edit/edit_screen.dart';
import 'package:keepsake/features/edit/edit_view_model.dart';
import 'package:keepsake/features/edit/widgets/crop_overlay.dart';
import 'package:keepsake/features/edit/widgets/page_blocks.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/flaky_repo.dart';
import '../../helpers/screen.dart';

Future<void> _pump(
  WidgetTester tester,
  BookRepository books, {
  EditScreen screen = const EditScreen(autofocusCaption: false),
}) => pumpScreen(tester, screen, books: books, reduceMotion: true);

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

Future<Spread> _spread(WidgetTester t, BookRepository books, int i) async {
  final draft = await t.runAsync(books.currentDraft);
  final spreads = await t.runAsync(() => books.spreads(draft!));
  return spreads![i];
}

void main() {
  testWidgets('opens on pages 1–2 with the print warning', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    expect(find.text('Pages 1–2'), findsOneWidget);
    expect(find.text('OPENING SPREAD · TITLE PAGE'), findsOneWidget);
    expect(find.byKey(const Key('edit.warning')), findsOneWidget);
  });

  testWidgets('Keep anyway hides the warning and the badge', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.tap(find.text('Keep anyway'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit.warning')), findsNothing);
    expect(find.text('May print soft'), findsNothing);
  });

  testWidgets('Swap photo opens Adjust on the selected photo', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.tap(find.text('Swap photo'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit.swapRow')), findsOneWidget);
    expect(find.byKey(const Key('edit.crop')), findsOneWidget);
  });

  testWidgets('a layout change is saved and leaves empty slots', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    await _tap(tester, 'edit.layout.grid');
    final right = (await _spread(tester, books, 0)).right;
    expect(right.layout, PageLayout.grid);
    expect(right.slots.whereType<PlacedPhoto>(), hasLength(1));
    expect(find.byKey(const Key('edit.slot.r3')), findsOneWidget);
  });

  testWidgets('tapping + adds a photo from the sheet', (tester) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    await _tap(tester, 'edit.layout.pair');
    await _tap(tester, 'edit.slot.r1');
    expect(find.text('Add a photo'), findsOneWidget);
    await _tap(tester, 'edit.add.0');
    final right = (await _spread(tester, books, 0)).right;
    expect(right.slots[1], isNotNull);
  });

  testWidgets('Adjust tools rotate, flip and reset the photo', (tester) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books, screen: const EditScreen(tab: EditTab.adjust));
    await _tap(tester, 'edit.tool.Rotate');
    await _tap(tester, 'edit.tool.Flip');
    var a = (await _spread(tester, books, 0)).right.slots.first!.adjust;
    expect(a.quarterTurns, 1);
    expect(a.flipped, isTrue);
    await _tap(tester, 'edit.tool.Reset');
    a = (await _spread(tester, books, 0)).right.slots.first!.adjust;
    expect(a, const PhotoAdjust());
    await _tap(tester, 'edit.adjustDone');
    expect(find.byKey(const Key('edit.warning')), findsOneWidget);
  });

  testWidgets('zoomed photo stays inside its slot', (tester) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books, screen: const EditScreen(tab: EditTab.adjust));
    final crop = find.byType(CropOverlay);
    final photo = find.descendant(
      of: crop,
      matching: find.byType(AdjustedPhoto),
    );
    final clip = find.descendant(of: photo, matching: find.byType(ClipRect));
    expect(clip, findsOneWidget);
    final slot = tester.getRect(photo);
    expect(tester.getRect(clip), slot);
    // Pan to the edge at 2×, then zoom out: the pan is pulled back in.
    final vm = EditViewModel(books: books, initialTab: EditTab.adjust);
    addTearDown(vm.dispose);
    await tester.runAsync(vm.load);
    vm
      ..setZoom(2)
      ..pan(1, 1);
    expect(vm.photo?.adjust.offset, const Offset(0.5, 0.5));
    vm.setZoom(1.2);
    final o = vm.photo?.adjust.offset ?? Offset.zero;
    expect(o.dx, closeTo(0.1, 1e-9));
    expect(o.dy, closeTo(0.1, 1e-9));
  });

  testWidgets('captions edit live and keep their place and style', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    await _tap(tester, 'edit.captionRow');
    await tester.enterText(find.byKey(const Key('edit.captionField')), 'Eko');
    await _tap(tester, 'edit.place.onPhoto');
    await _tap(tester, 'edit.style.handwritten');
    final right = (await _spread(tester, books, 0)).right;
    expect(right.caption, 'Eko');
    expect(right.place, CaptionPlace.onPhoto);
    expect(right.style, CaptionStyle.handwritten);
  });

  testWidgets('page 1 offers the Title tile', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    expect(find.byKey(const Key('edit.layout.title')), findsNothing);
    final r = tester.getRect(find.byKey(const Key('edit.spreads')));
    await tester.tapAt(Offset(r.left + r.width * 0.25, r.top + 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit.layout.title')), findsOneWidget);
    expect(find.text('Full'), findsOneWidget);
  });

  testWidgets('swiping moves to the next spread', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.drag(
      find.byKey(const Key('edit.spreads')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pages 3–4'), findsOneWidget);
  });

  testWidgets('Done saves and opens /pages', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await _tap(tester, 'edit.done');
    expect(find.text('stub:pages'), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    final books = FlakyRepo(failures: 1);
    await tester.runAsync(() => books.startDraft(MockData.figmaSelection()));
    await _pump(tester, books);
    await _tap(tester, 'edit.retry');
    expect(find.byKey(const Key('edit.done')), findsOneWidget);
  });

  testWidgets('fits every size and 1.3× text', (tester) async {
    await expectScreenFits(
      tester,
      const EditScreen(autofocusCaption: false),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
  });
}
