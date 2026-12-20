import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_motion.dart';
import 'package:keepsake/core/utils/view_state.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/building/building_screen.dart';
import 'package:keepsake/features/building/building_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

/// A repository whose current draft is Figma's 34-photo selection.
Future<MockBookRepository> draftRepo() async {
  final repo = MockBookRepository(clock: fixedClock);
  await repo.startDraft(MockData.figmaSelection());
  return repo;
}

/// Fails [failures] times, then serves the 34-photo draft.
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

void main() {
  test('chapters split 34 photos as 8 · 11 · 6 · 9', () {
    expect(MockData.chapters(34).map((c) => c.photoCount), [8, 11, 6, 9]);
    final twenty = MockData.chapters(20).map((c) => c.photoCount);
    expect(twenty.reduce((a, b) => a + b), 20);
  });

  testWidgets('view model places one photo per step and finishes', (
    tester,
  ) async {
    var chaptersDone = 0;
    final vm = BuildingViewModel(
      books: await draftRepo(),
      onChapterDone: () => chaptersDone++,
    );
    addTearDown(vm.dispose);
    await vm.load();
    final plan = (vm.state as Ready<BuildPlan>).data;
    expect(vm.counter(plan), 'Placing photo 1 of 34 · 0 pages so far');

    await tester.pump(AppMotion.buildStep * 16);
    expect(vm.placed, 16);
    expect(vm.counter(plan), 'Placing photo 17 of 34 · 16 pages so far');
    expect(vm.chapterStates(plan), [
      ChapterProgress.done,
      ChapterProgress.placing,
      ChapterProgress.queued,
      ChapterProgress.queued,
    ]);

    await tester.pump(AppMotion.buildStep * 18);
    expect(vm.finished, isTrue);
    expect(chaptersDone, 4);
    expect(vm.counter(plan), 'All 34 photos placed · 32 pages');
  });

  testWidgets('no draft photos shows Empty', (tester) async {
    final vm = BuildingViewModel(books: MockBookRepository(clock: fixedClock));
    addTearDown(vm.dispose);
    await vm.load();
    expect(vm.state, isA<Empty<BuildPlan>>());
  });

  testWidgets('frozen screen shows the counter and chapters', (tester) async {
    await pumpScreen(
      tester,
      const BuildingScreen(frozenAt: 16),
      books: await tester.runAsync(draftRepo),
      reduceMotion: true,
    );
    expect(
      find.text('Placing photo 17 of 34 · 16 pages so far'),
      findsOneWidget,
    );
    expect(find.text('Friendsmas, Ikoyi'), findsWidgets);
    expect(find.text('placing…'), findsOneWidget);
  });

  testWidgets('runs to the end, then opens Name', (tester) async {
    await pumpScreen(
      tester,
      const BuildingScreen(),
      books: await tester.runAsync(draftRepo),
      reduceMotion: true,
      settle: false,
    );
    await tester.pump(AppMotion.buildStep * 34);
    expect(find.text('All 34 photos placed · 32 pages'), findsOneWidget);
    await tester.pump(AppMotion.buildHold);
    await tester.pumpAndSettle();
    expect(find.text('stub:name'), findsOneWidget);
  });

  testWidgets('without a draft, offers to pick photos', (tester) async {
    await pumpScreen(tester, const BuildingScreen(), reduceMotion: true);
    expect(find.text('Pick some photos first.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('building.empty.action')));
    await tester.pumpAndSettle();
    expect(find.text('stub:pick'), findsOneWidget);
  });

  testWidgets('a failed load offers a retry that recovers', (tester) async {
    final repo = _FlakyRepo(failures: 1);
    await tester.runAsync(() => repo.startDraft(MockData.figmaSelection()));
    await pumpScreen(
      tester,
      const BuildingScreen(frozenAt: 16),
      books: repo,
      reduceMotion: true,
    );
    expect(find.text('We couldn’t build your book.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('building.retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('building.counter')), findsOneWidget);
  });

  testWidgets('fits small and large phones at 1.3x text', (tester) async {
    await expectScreenFits(
      tester,
      const BuildingScreen(frozenAt: 16),
      books: await tester.runAsync(draftRepo),
      reduceMotion: true,
    );
  });
}
