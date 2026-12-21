import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/utils/formatters.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/cover_design.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/format/format_screen.dart';
import 'package:keepsake/features/format/format_view_model.dart';
import 'package:keepsake/features/tour/tour_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/flaky_repo.dart';
import '../../helpers/screen.dart';

Future<void> _pump(
  WidgetTester tester,
  BookRepository books, {
  TourController? tour,
}) => pumpScreen(
  tester,
  const FormatScreen(),
  books: books,
  tour: tour,
  reduceMotion: true,
);

void main() {
  test('naira formats with commas', () {
    expect(Formatters.naira(45000), '₦45,000');
    expect(Formatters.naira(1234567), '₦1,234,567');
    expect(Formatters.naira(500), '₦500');
  });

  test('spine suggestion takes the year from the subtitle', () {
    final b = MockData.newDraft(
      MockData.figmaSelection(),
      fixedClock(),
    ).copyWith(title: 'Detty December', subtitle: 'Lagos · 2026');
    expect(FormatViewModel.suggestedSpine(b), 'Detty December · 2026');
  });

  testWidgets('format choice updates the footer price', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    expect(find.byKey(const Key('format.price')), findsOneWidget);
    expect(find.text('₦45,000'), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('format.softcover')));
    await tester.pump();
    final price = tester.widget<Text>(find.byKey(const Key('format.price')));
    expect(price.data, '₦28,500');
  });

  testWidgets('shade picks update the shade name', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    expect(find.text('Espresso'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('Sage')).first);
    await tester.pump();
    expect(find.text('Sage'), findsOneWidget);
  });

  testWidgets('blank title disables Continue', (tester) async {
    await _pump(tester, await figmaDraftRepo(tester));
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('format.title')),
        matching: find.byType(TextField),
      ),
      '   ',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('format.continue')));
    await tester.pumpAndSettle();
    expect(find.text('stub:edit'), findsNothing);
  });

  testWidgets('Continue saves format, type and spine, opens all pages', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    await _pump(tester, books);
    await tester.tap(find.byKey(const Key('format.softcover')));
    await tester.tap(find.text('Quiet'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('format.continue')));
    await tester.pumpAndSettle();
    expect(find.text('stub:pages'), findsOneWidget);
    final saved = await tester.runAsync(books.currentDraft);
    expect(saved?.format, BookFormat.softcover);
    expect(saved?.cover.type, CoverType.quiet);
    expect(saved?.spineText, 'Detty December · 2026');
  });

  testWidgets('the tour still opens the editor, where its marks start', (
    tester,
  ) async {
    await _pump(
      tester,
      await figmaDraftRepo(tester),
      tour: TourController()..start(),
    );
    await tester.tap(find.byKey(const Key('format.continue')));
    await tester.pumpAndSettle();
    expect(find.text('stub:edit'), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    final books = FlakyRepo(failures: 1);
    await tester.runAsync(() => books.startDraft(MockData.figmaSelection()));
    await _pump(tester, books);
    await tester.tap(find.byKey(const Key('format.retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('format.continue')), findsOneWidget);
  });

  testWidgets('fits every size and 1.3× text', (tester) async {
    await expectScreenFits(
      tester,
      const FormatScreen(),
      books: await figmaDraftRepo(tester),
      reduceMotion: true,
    );
  });
}
