import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/cover_design.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/cover/cover_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/flaky_repo.dart';
import '../../helpers/screen.dart';

Future<void> _pump(
  WidgetTester tester,
  BookRepository books, {
  CoverScreen screen = const CoverScreen(),
}) => pumpScreen(tester, screen, books: books, reduceMotion: true);

void main() {
  testWidgets('opens on the draft template with its finish chips', (
    tester,
  ) async {
    await _pump(tester, await figmaDraftRepo(tester));
    expect(find.text('Use Linen'), findsOneWidget);
    expect(find.text('Linen cloth'), findsOneWidget);
  });

  testWidgets('swiping moves to the next template', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.drag(
      find.byKey(const Key('cover.carousel')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Use Petal'), findsOneWidget);
    expect(find.text('Smooth finish'), findsOneWidget);
  });

  testWidgets('tapping a thumb jumps to its template', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.tap(find.byKey(const Key('cover.thumb.pressedBloom')));
    await tester.pumpAndSettle();
    expect(find.text('Use Pressed bloom'), findsOneWidget);
  });

  testWidgets('Photo wrap swaps chips for the mode switch', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.tap(find.byKey(const Key('cover.thumb.photoWrap')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cover.wrapMode')), findsOneWidget);
    expect(find.text('Smooth finish'), findsNothing);
    await tester.tap(find.byKey(const Key('segmented.Above title')));
    await tester.pumpAndSettle();
    expect(find.text('Above title'), findsOneWidget);
  });

  testWidgets('Use saves the template and opens /format', (tester) async {
    final books = await figmaDraftRepo(tester);
    await _pump(
      tester,
      books,
      screen: const CoverScreen(
        initial: CoverTemplate.photoWrap,
        initialMode: PhotoWrapMode.aboveTitle,
      ),
    );
    await tester.tap(find.byKey(const Key('cover.use')));
    await tester.pumpAndSettle();
    expect(find.text('stub:format'), findsOneWidget);
    final saved = await tester.runAsync(books.currentDraft);
    expect(saved?.cover.template, CoverTemplate.photoWrap);
    expect(saved?.cover.wrapMode, PhotoWrapMode.aboveTitle);
  });

  testWidgets('no draft shows the pick-photos message', (tester) async {
    await _pump(tester, MockBookRepository(clock: fixedClock));
    await tester.tap(find.byKey(const Key('cover.empty.action')));
    await tester.pumpAndSettle();
    expect(find.text('stub:pick'), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    final books = FlakyRepo(failures: 1);
    await tester.runAsync(() => books.startDraft(MockData.figmaSelection()));
    await _pump(tester, books);
    expect(find.byKey(const Key('cover.retry')), findsOneWidget);
    await tester.tap(find.byKey(const Key('cover.retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cover.retry')), findsNothing);
  });

  testWidgets('fits every size and 1.3× text', (tester) async {
    await expectScreenFits(
      tester,
      const CoverScreen(initial: CoverTemplate.petal),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
  });
}
