import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/spread.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/pages/pages_screen.dart';
import 'package:keepsake/features/pages/pages_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/flaky_repo.dart';
import '../../helpers/screen.dart';

Future<void> _pump(WidgetTester t, BookRepository books) =>
    pumpScreen(t, const PagesScreen(), books: books, reduceMotion: true);

Future<TestGesture> _lift(WidgetTester t, int i) async {
  final g = await t.startGesture(
    t.getCenter(find.byKey(Key('pages.spread.$i'))),
  );
  await t.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  await g.moveBy(const Offset(0, 20));
  await t.pump();
  return g;
}

Future<void> _dropOnBin(WidgetTester t, int i) async {
  final g = await _lift(t, i);
  await g.moveTo(t.getCenter(find.byKey(const Key('pages.bin'))));
  await t.pump();
  await g.up();
  await t.pumpAndSettle();
}

Future<List<Spread>> _saved(WidgetTester t, BookRepository books) async {
  final d = await t.runAsync(books.currentDraft);
  return (await t.runAsync(() => books.spreads(d!)))!;
}

void main() {
  testWidgets('lists 16 spreads in chapter sections', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    expect(find.text('32 pages'), findsOneWidget);
    expect(find.text('LANDMARK BEACH, 20 DEC'), findsOneWidget);
    expect(find.text('FRIENDSMAS, IKOYI'), findsOneWidget);
    expect(find.byKey(const Key('pages.count')), findsOneWidget);
    expect(find.textContaining('32 of 60 pages'), findsOneWidget);
  });

  testWidgets('tapping a spread opens it in the editor', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.tap(find.byKey(const Key('pages.spread.2')));
    await tester.pumpAndSettle();
    expect(find.text('stub:edit'), findsOneWidget);
  });

  testWidgets('the bin shows only while a spread is lifted', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    expect(find.byKey(const Key('pages.bin')), findsNothing);
    final g = await _lift(tester, 2);
    expect(find.byKey(const Key('pages.bin')), findsOneWidget);
    await g.up();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pages.bin')), findsNothing);
  });

  testWidgets('dropping on another spread reorders', (tester) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    final before = await _saved(tester, books);
    final g = await _lift(tester, 2);
    await g.moveTo(tester.getCenter(find.byKey(const Key('pages.spread.1'))));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    final after = await _saved(tester, books);
    expect(after[1].left, before[2].left);
    expect(after[1].number, 3);
  });

  testWidgets('removing a spread shortens the book and undo restores it', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    await _dropOnBin(tester, 2);
    expect(find.text('Remove pages 5–6?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pages.remove.both')));
    await tester.pumpAndSettle();
    expect(find.text('30 pages'), findsOneWidget);
    expect(find.text('Pages 5–6 removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('32 pages'), findsOneWidget);
  });

  testWidgets('removing one page keeps the count and shifts pages', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    final before = await _saved(tester, books);
    await _dropOnBin(tester, 2);
    await tester.tap(find.byKey(const Key('pages.remove.left')));
    await tester.pumpAndSettle();
    expect(find.text('32 pages'), findsOneWidget);
    expect(find.text('Page 5 removed'), findsOneWidget);
    final after = await _saved(tester, books);
    expect(after[2].left, before[2].right);
    expect(after.last.right.layout, PageLayout.text);
  });

  testWidgets('at 24 pages the whole-spread option is off', (tester) async {
    await _pump(
      tester,
      await figmaDraftRepo(tester, edit: (b) => b.copyWith(pageCount: 24)),
    );
    await _dropOnBin(tester, 2);
    expect(find.text('Books need at least 24 pages'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pages.remove.both')));
    await tester.pumpAndSettle();
    expect(find.text('Remove pages 5–6?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pages.remove.cancel')));
    await tester.pumpAndSettle();
    expect(find.text('24 pages'), findsOneWidget);
  });

  testWidgets('the title spread cannot be lifted', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    final g = await _lift(tester, 0);
    expect(find.byKey(const Key('pages.bin')), findsNothing);
    await g.up();
  });

  testWidgets('+ Add 2 pages adds one blank spread at the end', (tester) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    await tester.scrollUntilVisible(
      find.byKey(const Key('pages.add')),
      300,
      scrollable: find.descendant(
        of: find.byKey(const Key('pages.grid')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.byKey(const Key('pages.add')));
    await tester.pumpAndSettle();
    expect(find.text('34 pages'), findsOneWidget);
    expect(PagesViewModel.maxPages, 60);

    final saved = await tester.runAsync(() async {
      final draft = await books.currentDraft();
      return draft == null ? null : books.spreads(draft);
    });
    final added = saved?.last;
    expect(added?.number, 33, reason: 'one blank spread, at the end');
    expect(added?.left.slots, [null]);
    expect(added?.right.slots, [null]);
    expect(saved?[saved.length - 2].left.slots.whereType<Object>(), isNotEmpty);
  });

  testWidgets('Done saves and opens the preview', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.tap(find.byKey(const Key('pages.done')));
    await tester.pumpAndSettle();
    expect(find.text('stub:preview'), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    final books = FlakyRepo(failures: 1);
    await tester.runAsync(() => books.startDraft(MockData.figmaSelection()));
    await _pump(tester, books);
    await tester.tap(find.byKey(const Key('pages.retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pages.done')), findsOneWidget);
  });

  testWidgets('fits every size and 1.3× text', (tester) async {
    await expectScreenFits(
      tester,
      const PagesScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
  });
}
