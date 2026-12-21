import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_motion.dart';
import 'package:keepsake/core/utils/view_state.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/features/book/book_screen.dart';
import 'package:keepsake/features/book/book_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

Future<MockBookRepository> _draftRepo() async {
  final repo = MockBookRepository(clock: fixedClock);
  final draft = await repo.startDraft(MockData.figmaSelection());
  await repo.saveTitle(
    draft,
    title: 'Detty December',
    subtitle: 'Lagos · 2026',
  );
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

Future<void> _pump(WidgetTester tester, BookRepository? books) =>
    pumpScreen(tester, const BookScreen(), books: books, reduceMotion: true);

Future<void> _openMore(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('book.more')));
  await tester.pumpAndSettle();
}

void main() {
  group('PrintCheck mock', () {
    test('Figma draft scores 92 with two fixes left', () async {
      final repo = await _draftRepo();
      final draft = await repo.currentDraft();
      final check = await repo.printCheck(draft!);
      expect(check.score, 92);
      expect(check.pageCount, 32);
      expect(check.chapterCount, 4);
      expect(check.fixesLeft, 2);
      expect(check.spreads, hasLength(4));
      expect(check.spreads.where((s) => s.flagged), hasLength(1));
      expect(
        BookViewModel.nudge(check),
        'Fix 2 things to reach 100% and print with confidence.',
      );
    });

    test('spine text clears its fix', () async {
      final repo = await _draftRepo();
      final draft = (await repo.currentDraft())!;
      final check = await repo.printCheck(draft.copyWith(spineText: 'DD 2026'));
      expect(check.fixesLeft, 1);
      expect(check.score, 96);
    });

    test('without a draft the view model is Empty', () async {
      final vm = BookViewModel(books: MockBookRepository(clock: fixedClock));
      addTearDown(vm.dispose);
      await vm.load();
      expect(vm.state, isA<Empty<BookSummary>>());
    });
  });

  testWidgets('shows cover, score, checklist and strip', (tester) async {
    await _pump(tester, await tester.runAsync(_draftRepo));
    expect(find.text('Your book'), findsOneWidget);
    expect(find.text('Detty December'), findsOneWidget);
    expect(find.text('LAGOS · 2026'), findsOneWidget);
    expect(find.text('92'), findsOneWidget);
    expect(find.text('Almost print-ready'), findsOneWidget);
    expect(find.text('34 photos placed across 32 pages'), findsOneWidget);
    expect(find.text('4 chapters named'), findsOneWidget);
    expect(find.text('2 photos may print blurry'), findsOneWidget);
    expect(find.text('Add spine text'), findsOneWidget);
    expect(find.byKey(const Key('book.spread.flag')), findsOneWidget);
  });

  testWidgets('empty photo frames are a fix that opens all pages', (
    tester,
  ) async {
    final repo = await tester.runAsync(_draftRepo);
    if (repo == null) return;
    await emptyPage(tester, repo, 5);
    await _pump(tester, repo);
    expect(find.text('1 empty photo frame'), findsOneWidget);
    expect(find.text('90'), findsOneWidget, reason: '92, less 2 a frame');
    expect(
      find.text('Fix 3 things to reach 100% and print with confidence.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('checklist.action.Fill')));
    await tester.pumpAndSettle();
    expect(find.text('stub:pages'), findsOneWidget);
  });

  testWidgets('actions go to their screens', (tester) async {
    final repo = await tester.runAsync(_draftRepo);
    for (final (key, stub) in [
      ('checklist.action.Swap', 'stub:edit'),
      ('checklist.action.Add', 'stub:format'),
      ('book.spread.0', 'stub:pages'),
      ('book.choose', 'stub:cover'),
    ]) {
      await _pump(tester, repo);
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      expect(find.text(stub), findsOneWidget, reason: key);
    }
  });

  testWidgets('More menu lists 06a rows; Preview opens preview', (
    tester,
  ) async {
    await _pump(tester, await tester.runAsync(_draftRepo));
    await _openMore(tester);
    for (final t in [
      'Rename book',
      'Preview book',
      'Duplicate',
      'Share a sneak peek',
      'Delete draft',
    ]) {
      expect(find.text(t), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('more.preview')));
    await tester.pumpAndSettle();
    expect(find.text('stub:preview'), findsOneWidget);
  });

  testWidgets('Share copies the sneak-peek link', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, await tester.runAsync(_draftRepo));
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('more.share')));
    await tester.pumpAndSettle();
    expect(copied, endsWith('/preview?peek=1'));
    expect(find.text('Sneak-peek link copied'), findsOneWidget);
    await tester.pump(AppMotion.toastVisible);
    await tester.pumpAndSettle();
  });

  testWidgets('Duplicate switches to the copy', (tester) async {
    await _pump(tester, await tester.runAsync(_draftRepo));
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('more.duplicate')));
    await tester.pumpAndSettle();
    expect(find.text('Detty December (copy)'), findsOneWidget);
    await tester.pump(AppMotion.toastVisible);
    await tester.pumpAndSettle();
  });

  testWidgets('Delete can be undone, otherwise goes Home', (tester) async {
    final repo = await tester.runAsync(_draftRepo);
    await _pump(tester, repo);
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('more.delete')));
    await tester.pumpAndSettle();
    expect(find.text('Draft deleted'), findsOneWidget);
    await tester.tap(find.byKey(const Key('toast.undo')));
    await tester.pump(AppMotion.toastVisible);
    await tester.pumpAndSettle();
    expect(find.text('stub:home'), findsNothing);
    expect((await tester.runAsync(repo!.currentDraft))?.photos, isNotEmpty);

    await _openMore(tester);
    await tester.tap(find.byKey(const Key('more.delete')));
    await tester.pump();
    await tester.pump(AppMotion.toastVisible);
    await tester.pumpAndSettle();
    expect(find.text('stub:home'), findsOneWidget);
  });

  testWidgets('Rename opens Name in rename mode and reloads', (tester) async {
    await _pump(tester, await tester.runAsync(_draftRepo));
    await _openMore(tester);
    await tester.tap(find.byKey(const Key('more.rename')));
    await tester.pumpAndSettle();
    expect(find.text('stub:name'), findsOneWidget);
  });

  testWidgets('without a draft, offers to pick photos', (tester) async {
    await _pump(tester, null);
    await tester.tap(find.byKey(const Key('book.empty.action')));
    await tester.pumpAndSettle();
    expect(find.text('stub:pick'), findsOneWidget);
  });

  testWidgets('a failed load offers a retry that recovers', (tester) async {
    final repo = _FlakyRepo(failures: 1);
    await tester.runAsync(() => repo.startDraft(MockData.figmaSelection()));
    await _pump(tester, repo);
    expect(find.text('We couldn’t load your book.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('book.retry')));
    await tester.pumpAndSettle();
    expect(find.text('Almost print-ready'), findsOneWidget);
  });

  testWidgets('fits small and large phones at 1.3x text', (tester) async {
    await expectScreenFits(
      tester,
      const BookScreen(),
      books: await tester.runAsync(_draftRepo),
      reduceMotion: true,
    );
  });
}
