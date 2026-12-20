import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/utils/view_state.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/name/name_screen.dart';
import 'package:keepsake/features/name/name_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

/// 05's keyboard height in the 390×844 frame.
const _keyboard = 301.0;

Future<MockBookRepository> _draftRepo() async {
  final repo = MockBookRepository(clock: fixedClock);
  await repo.startDraft(MockData.figmaSelection());
  return repo;
}

/// Fails [failures] times, then behaves like the mock.
class _FlakyRepo extends MockBookRepository {
  _FlakyRepo({required this.failures}) : super(clock: fixedClock);

  int failures;

  @override
  Future<Book?> currentDraft() async {
    if (failures > 0) {
      failures--;
      throw StateError('offline');
    }
    return super.currentDraft();
  }
}

Text _coverTitle(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('book.coverTitle')));

void main() {
  group('NameViewModel', () {
    test('loads the draft and its ideas', () async {
      final vm = NameViewModel(books: await _draftRepo());
      addTearDown(vm.dispose);
      await vm.load();
      final plan = (vm.state as Ready<NamePlan>).data;
      expect(plan.ideas.title, 'Detty December');
      expect(plan.ideas.ideas, hasLength(4));
    });

    test('without a draft is Empty', () async {
      final vm = NameViewModel(books: MockBookRepository(clock: fixedClock));
      addTearDown(vm.dispose);
      await vm.load();
      expect(vm.state, isA<Empty<NamePlan>>());
    });

    test('saves a trimmed title with the auto subtitle', () async {
      final repo = await _draftRepo();
      final vm = NameViewModel(books: repo);
      addTearDown(vm.dispose);
      await vm.load();
      expect(await vm.save('   '), isFalse);
      expect(await vm.save('  Eko Nights '), isTrue);
      final draft = await repo.currentDraft();
      expect(draft?.title, 'Eko Nights');
      expect(draft?.subtitle, 'Lagos · 2026');
    });
  });

  testWidgets('field starts on the suggestion and the cover mirrors it', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const NameScreen(),
      books: await tester.runAsync(_draftRepo),
      keyboard: _keyboard,
    );
    expect(find.text('YOUR BOOK IS READY'), findsOneWidget);
    expect(find.text('14/30'), findsOneWidget);
    expect(_coverTitle(tester).data, 'Detty December');
    expect(find.text('LAGOS · 2026'), findsOneWidget);
    expect(find.text('Lagos · 2026 (auto)'), findsOneWidget);
    // Keyboard up: Return is the way on, no extra button.
    expect(find.byKey(const Key('name.done')), findsNothing);

    await tester.enterText(find.byKey(const Key('name.title')), 'Owambe');
    await tester.pump();
    expect(_coverTitle(tester).data, 'Owambe');
    expect(find.text('6/30'), findsOneWidget);
  });

  testWidgets('a chip fills the title; 30 characters at most', (tester) async {
    await pumpScreen(
      tester,
      const NameScreen(),
      books: await tester.runAsync(_draftRepo),
      keyboard: _keyboard,
    );
    expect(find.text('Lagos, Loud'), findsOneWidget);
    await tester.tap(find.byKey(const Key('name.idea.2')));
    await tester.pump();
    expect(_coverTitle(tester).data, 'The Crew');

    await tester.enterText(find.byKey(const Key('name.title')), 'x' * 40);
    await tester.pump();
    expect(find.text('30/30'), findsOneWidget);
  });

  testWidgets('Return saves and opens Your book', (tester) async {
    final repo = await tester.runAsync(_draftRepo);
    await pumpScreen(
      tester,
      const NameScreen(),
      books: repo,
      keyboard: _keyboard,
    );
    await tester.enterText(find.byKey(const Key('name.title')), 'Eko Nights');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('stub:yourBook'), findsOneWidget);
    expect((await tester.runAsync(repo!.currentDraft))?.title, 'Eko Nights');
  });

  testWidgets('a blank title stays put', (tester) async {
    await pumpScreen(
      tester,
      const NameScreen(),
      books: await tester.runAsync(_draftRepo),
      keyboard: _keyboard,
    );
    await tester.enterText(find.byKey(const Key('name.title')), '  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('stub:yourBook'), findsNothing);
    expect(find.text('What should we call it?'), findsOneWidget);
  });

  testWidgets('keyboard down: Done button, disabled while blank', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const NameScreen(autofocus: false),
      books: await tester.runAsync(_draftRepo),
    );
    final done = find.byKey(const Key('name.done'));
    expect(done, findsOneWidget);
    await tester.enterText(find.byKey(const Key('name.title')), '');
    await tester.pump();
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(find.text('stub:yourBook'), findsNothing);

    await tester.enterText(find.byKey(const Key('name.title')), 'Eko Nights');
    await tester.pump();
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(find.text('stub:yourBook'), findsOneWidget);
  });

  testWidgets('without a draft, offers to pick photos', (tester) async {
    await pumpScreen(tester, const NameScreen());
    await tester.tap(find.byKey(const Key('name.empty.action')));
    await tester.pumpAndSettle();
    expect(find.text('stub:pick'), findsOneWidget);
  });

  testWidgets('a failed load offers a retry that recovers', (tester) async {
    final repo = _FlakyRepo(failures: 1);
    await tester.runAsync(() => repo.startDraft(MockData.figmaSelection()));
    await pumpScreen(tester, const NameScreen(autofocus: false), books: repo);
    expect(find.text('We couldn’t load your book.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('name.retry')));
    await tester.pumpAndSettle();
    expect(find.text('What should we call it?'), findsOneWidget);
  });

  testWidgets('fits small and large phones at 1.3x text', (tester) async {
    final repo = await tester.runAsync(_draftRepo);
    for (final keyboard in [0.0, _keyboard]) {
      await expectScreenFits(
        tester,
        const NameScreen(autofocus: false),
        books: repo,
        keyboard: keyboard,
      );
    }
  });
}
