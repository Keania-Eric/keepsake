import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/name/name_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

/// 05 with Figma's 34 photos and the 301 pt keyboard up (the keyboard
/// itself is the OS's and is not drawn).
void main() {
  testWidgets('05_name_your_book', (tester) async {
    final books = MockBookRepository(clock: fixedClock);
    await tester.runAsync(() => books.startDraft(MockData.figmaSelection()));
    await pumpScreen(
      tester,
      const NameScreen(autofocus: false),
      books: books,
      keyboard: 301,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05_name_your_book.png'),
    );
  });
}
