import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/spread.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';

import 'screen.dart';

/// A repository whose current draft is Figma's "Detty December" book,
/// optionally edited by [edit] (cover, format…).
Future<MockBookRepository> figmaDraftRepo(
  WidgetTester tester, {
  Book Function(Book draft)? edit,
}) async {
  final books = MockBookRepository(clock: fixedClock);
  await tester.runAsync(() async {
    final draft = await books.startDraft(MockData.figmaSelection());
    final named = await books.saveTitle(
      draft,
      title: 'Detty December',
      subtitle: 'Lagos · 2026',
    );
    if (edit != null) await books.save(edit(named));
  });
  return books;
}

/// [books]' current draft with page [page]'s photos taken out (an even
/// page empties the right side of its spread).
Future<void> emptyPage(
  WidgetTester tester,
  MockBookRepository books,
  int page,
) async {
  await tester.runAsync(() async {
    final draft = await books.currentDraft();
    if (draft == null) return;
    final spreads = [...await books.spreads(draft)];
    final i = (page - 1) ~/ 2;
    final s = spreads[i];
    BookPage blank(BookPage p) =>
        p.copyWith(slots: [for (final _ in p.slots) null]);
    spreads[i] = Spread(
      number: s.number,
      chapter: s.chapter,
      left: page.isOdd ? blank(s.left) : s.left,
      right: page.isOdd ? s.right : blank(s.right),
    );
    await books.saveSpreads(draft, spreads);
  });
}
