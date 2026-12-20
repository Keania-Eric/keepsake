import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/book.dart';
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
