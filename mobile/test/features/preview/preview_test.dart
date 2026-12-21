import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/preview/preview_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/flaky_repo.dart';
import '../../helpers/screen.dart';

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('opens on the closed front cover with a dot per leaf', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    expect(find.text('Tap or swipe to open the book'), findsOneWidget);
    // Cover, endpaper, 16 spreads, colophon, back.
    final dots = tester.widget<Row>(find.byKey(const Key('preview.dots')));
    expect(dots.children, hasLength(20));
  });

  testWidgets('tap turns a leaf; Cover jumps back', (tester) async {
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    final r = tester.getRect(find.byKey(const Key('preview.book')));
    for (var i = 0; i < 3; i++) {
      await tester.tapAt(Offset(r.right - 20, r.center.dy));
      await tester.pumpAndSettle();
    }
    expect(find.text('Pages 3–4'), findsOneWidget);
    await tester.tapAt(Offset(r.left + 20, r.center.dy));
    await tester.pumpAndSettle();
    expect(find.text('Pages 1–2'), findsOneWidget);
    await _tap(tester, 'preview.cover');
    expect(find.text('Tap or swipe to open the book'), findsOneWidget);
  });

  testWidgets('swiping turns a leaf', (tester) async {
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    await tester.drag(
      find.byKey(const Key('preview.book')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Endpaper · half-title'), findsOneWidget);
  });

  testWidgets('the consent switch toggles but never blocks', (tester) async {
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    await _tap(tester, 'preview.confirm');
    await _tap(tester, 'preview.continue');
    expect(find.text('stub:delivery'), findsOneWidget);
  });

  testWidgets('an empty photo frame stops the order and shows the page', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    await emptyPage(tester, books, 6);
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: books,
      reduceMotion: true,
    );
    expect(find.text('Page 6 has an empty photo frame'), findsOneWidget);
    expect(find.text('100% print-ready'), findsNothing);
    await _tap(tester, 'preview.continue');
    expect(find.text('stub:delivery'), findsNothing);
    await tester.tap(find.text('Show me'));
    await tester.pumpAndSettle();
    expect(find.text('stub:pages'), findsOneWidget);
  });

  testWidgets('the empty-frame card fits every size and 1.3× text', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    await emptyPage(tester, books, 6);
    await expectScreenFits(
      tester,
      const PreviewScreen(),
      books: books,
      reduceMotion: true,
    );
  });

  testWidgets('Go back and edit opens the editor', (tester) async {
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    await _tap(tester, 'preview.edit');
    expect(find.text('stub:edit'), findsOneWidget);
  });

  testWidgets('X asks first: Continue stays, Save as draft goes home', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    await _tap(tester, 'navBar.leading');
    expect(find.text('Leave the preview?'), findsOneWidget);
    await _tap(tester, 'draft.leave.continue');
    expect(find.text('Leave the preview?'), findsNothing);
    await _tap(tester, 'navBar.leading');
    await _tap(tester, 'draft.leave.save');
    expect(find.text('stub:home'), findsOneWidget);
  });

  testWidgets('the sneak peek is read-only and invites the friend in', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const PreviewScreen(peek: true),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
    expect(find.text('SNEAK PEEK'), findsOneWidget);
    expect(find.text('32 pages'), findsOneWidget);
    expect(find.byKey(const Key('preview.continue')), findsNothing);
    expect(find.byKey(const Key('navBar.leading')), findsNothing);
    expect(find.textContaining('₦'), findsNothing);
    await _tap(tester, 'preview.makeOwn');
    expect(find.text('stub:welcome'), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    final books = FlakyRepo(failures: 1);
    await tester.runAsync(() => books.startDraft(MockData.figmaSelection()));
    await pumpScreen(
      tester,
      const PreviewScreen(),
      books: books,
      reduceMotion: true,
    );
    await _tap(tester, 'preview.retry');
    expect(find.byKey(const Key('preview.continue')), findsOneWidget);
  });

  for (final peek in [false, true]) {
    testWidgets('fits every size and 1.3× text (peek: $peek)', (tester) async {
      await expectScreenFits(
        tester,
        PreviewScreen(peek: peek),
        books: await figmaDraftRepo(tester),
        reduceMotion: true,
      );
    });
  }

  testWidgets('a shelf book is read-only and can be ordered again', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    late String id;
    await tester.runAsync(() async => id = (await books.currentDraft())!.id);
    await pumpScreen(
      tester,
      PreviewScreen(bookId: id),
      books: books,
      reduceMotion: true,
    );
    expect(find.text('Detty December'), findsWidgets);
    expect(find.byKey(const Key('preview.cover')), findsNothing);
    expect(find.text('Order another copy'), findsOneWidget);

    final shelfBefore = await tester.runAsync(books.shelf);
    await tester.ensureVisible(find.byKey(const Key('preview.orderCopy')));
    await _tap(tester, 'preview.orderCopy');
    expect(find.text('stub:yourBook'), findsOneWidget);
    final shelfAfter = await tester.runAsync(books.shelf);
    expect(shelfAfter!.length, shelfBefore!.length + 1);
  });
}
