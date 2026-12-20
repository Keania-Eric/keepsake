import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/book/book_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

/// 06 with Figma's named draft, and 06a with the More menu open.
void main() {
  Future<MockBookRepository> repo(WidgetTester tester) async {
    final books = MockBookRepository(clock: fixedClock);
    await tester.runAsync(() async {
      final draft = await books.startDraft(MockData.figmaSelection());
      await books.saveTitle(
        draft,
        title: 'Detty December',
        subtitle: 'Lagos · 2026',
      );
    });
    return books;
  }

  testWidgets('06_your_book_print_ready_score', (tester) async {
    await pumpScreen(
      tester,
      const BookScreen(),
      books: await repo(tester),
      reduceMotion: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06_your_book_print_ready_score.png'),
    );
  });

  testWidgets('06a_more_menu', (tester) async {
    await pumpScreen(
      tester,
      const BookScreen(),
      books: await repo(tester),
      reduceMotion: true,
    );
    await tester.tap(find.byKey(const Key('book.more')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06a_more_menu.png'),
    );
  });
}
