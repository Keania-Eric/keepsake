import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/utils/view_state.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/order.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/features/home/home_screen.dart';
import 'package:keepsake/features/home/home_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

class _EmptyBooks extends MockBookRepository {
  _EmptyBooks() : super(clock: fixedClock);

  @override
  Future<List<Book>> shelf() async => const [];
  @override
  Future<Book?> currentDraft() async => null;
}

class _FailingBooks extends MockBookRepository {
  _FailingBooks() : super(clock: fixedClock);

  @override
  Future<List<Book>> shelf() => Future.error(StateError('offline'));
  @override
  Future<Book?> currentDraft() async => null;
}

class _NoOrder extends MockOrderRepository {
  @override
  Future<Order?> activeOrder() async => null;
}

void main() {
  group('HomeViewModel', () {
    test('loads draft, shelf and order', () async {
      final vm = HomeViewModel(
        books: MockBookRepository(clock: fixedClock),
        orders: MockOrderRepository(clock: fixedClock),
        auth: MockAuthRepository(),
        clock: fixedClock,
      );
      await vm.load();
      final data = (vm.state as Ready<HomeData>).data;
      expect(data.draft?.title, 'Detty December');
      expect(data.shelf, hasLength(5));
      expect(data.printedCount, 4);
      expect(data.order?.stage, OrderStage.binding);
      expect(data.order?.arrival.weekday, DateTime.tuesday);
    });

    test('is Empty with no books', () async {
      final vm = HomeViewModel(
        books: _EmptyBooks(),
        orders: _NoOrder(),
        auth: MockAuthRepository(),
      );
      await vm.load();
      expect(vm.state, isA<Empty<HomeData>>());
    });

    test('is Failed when the shelf cannot load', () async {
      final vm = HomeViewModel(
        books: _FailingBooks(),
        orders: _NoOrder(),
        auth: MockAuthRepository(),
      );
      await vm.load();
      expect(vm.state, isA<Failed<HomeData>>());
    });
  });

  testWidgets('shows date, greeting, draft and order', (tester) async {
    await pumpScreen(tester, const HomeScreen(clock: fixedClock));
    expect(find.text('SATURDAY, 12 DECEMBER'), findsOneWidget);
    expect(find.text('Good morning.'), findsOneWidget);
    expect(find.text('34 photos · 32 pages · edited 2h ago'), findsOneWidget);
    expect(find.text('Edition No. 004 · Being bound'), findsOneWidget);
    expect(find.text('Arrives Tue'), findsOneWidget);
    expect(
      find.text('4 editions printed · your 5th is still being written'),
      findsOneWidget,
    );
  });

  testWidgets('draft, order and CTA navigate', (tester) async {
    for (final (key, route) in [
      ('draftCard', 'yourBook'),
      ('orderStatusCard', 'track'),
      ('home.start', 'pick'),
    ]) {
      await pumpScreen(tester, const HomeScreen(clock: fixedClock));
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      expect(find.text('stub:$route'), findsOneWidget, reason: key);
    }
  });

  testWidgets('a printed book opens its preview; a draft its page', (
    tester,
  ) async {
    for (final (id, route) in [
      ('uni-final-year', 'preview'),
      ('owambe-szn', 'preview'),
      ('detty-december', 'yourBook'),
    ]) {
      await pumpScreen(tester, const HomeScreen(clock: fixedClock));
      final spine = find.byKey(Key('home.spine.$id'));
      await tester.ensureVisible(spine);
      await tester.tap(spine);
      await tester.pumpAndSettle();
      expect(find.text('stub:$route'), findsOneWidget, reason: id);
    }
  });

  testWidgets('empty and failed states render', (tester) async {
    await pumpScreen(
      tester,
      const HomeScreen(clock: fixedClock),
      books: _EmptyBooks(),
      orders: _NoOrder(),
    );
    expect(find.textContaining('Your shelf is empty'), findsOneWidget);
    await pumpScreen(
      tester,
      const HomeScreen(clock: fixedClock),
      books: _FailingBooks(),
      orders: _NoOrder(),
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('fits small and large phones at 1.3x text', (tester) async {
    await expectScreenFits(tester, const HomeScreen(clock: fixedClock));
  });
}
