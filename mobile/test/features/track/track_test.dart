import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/widgets/book/app_cover_book.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/models/cover_design.dart';
import 'package:keepsake/data/models/order.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/features/track/track_screen.dart';
import 'package:keepsake/features/track/track_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

Future<(BookRepository, OrderRepository)> _gift(WidgetTester t) async {
  final books = await figmaDraftRepo(t);
  final orders = MockOrderRepository(clock: fixedClock);
  await t.runAsync(() async {
    final gift = MockData.delivery(DeliveryFor.gift);
    await orders.saveDelivery(gift);
    final draft = await books.currentDraft();
    await orders.place(
      book: draft!,
      delivery: gift,
      method: PayMethod.card,
      email: 'dami@example.com',
      total: 48500,
    );
  });
  return (books, orders);
}

class _NoOrder extends MockOrderRepository {
  @override
  Future<Order?> activeOrder() async => null;
}

void main() {
  testWidgets('the header shows the cover with its photo', (tester) async {
    final books = await figmaDraftRepo(tester);
    final orders = MockOrderRepository(clock: fixedClock);
    await tester.runAsync(() async {
      final draft = (await books.currentDraft())!;
      final book = await books.save(
        draft.copyWith(
          cover: draft.cover.copyWith(template: CoverTemplate.photoWrap),
        ),
      );
      final delivery = MockData.delivery(DeliveryFor.me);
      await orders.saveDelivery(delivery);
      await orders.place(
        book: book,
        delivery: delivery,
        method: PayMethod.card,
        email: 'dami@example.com',
        total: 48500,
      );
    });
    await pumpScreen(
      tester,
      const TrackScreen(fromOrder: true),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
    final cover = tester.widget<AppCoverBook>(find.byType(AppCoverBook));
    expect(cover.design.template, CoverTemplate.photoWrap);
    expect(cover.photo, isNotNull);
  });

  testWidgets('tells the order as four steps', (tester) async {
    final (books, orders) = await _gift(tester);
    await pumpScreen(
      tester,
      const TrackScreen(fromOrder: true),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
    expect(find.text('Edition No. 005'), findsOneWidget);
    expect(find.text('Thursday, 17 Dec'), findsOneWidget);
    expect(find.text('Gift to Tolu Adeyemi, Ikoyi'), findsOneWidget);
    expect(find.text('Sat 12 Dec, 9:00 AM'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Expected Tue 15 Dec'), findsOneWidget);
    expect(find.textContaining('espresso cover'), findsOneWidget);
    expect(find.byKey(const Key('track.ride')), findsOneWidget);
  });

  testWidgets('X from Order placed goes home', (tester) async {
    final (books, orders) = await _gift(tester);
    await pumpScreen(
      tester,
      const TrackScreen(fromOrder: true),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
    await _tap(tester, 'navBar.leading');
    expect(find.text('stub:home'), findsOneWidget);
  });

  testWidgets('Help lists the four ways to get help', (tester) async {
    final (books, orders) = await _gift(tester);
    await pumpScreen(
      tester,
      const TrackScreen(),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
    await _tap(tester, 'track.help');
    expect(find.text('How can we help?'), findsOneWidget);
    expect(find.text('Edition No. 005 · arriving Thursday'), findsOneWidget);
    await _tap(tester, 'track.help.Report a problem');
    expect(find.text('How can we help?'), findsNothing);
  });

  testWidgets('the bindery photo opens full screen and taps closed', (
    tester,
  ) async {
    final (books, orders) = await _gift(tester);
    await pumpScreen(
      tester,
      const TrackScreen(fromOrder: true),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
    await _tap(tester, 'track.peek');
    expect(find.text('Tap anywhere to close'), findsOneWidget);
    await _tap(tester, 'track.peekView');
    expect(find.text('Tap anywhere to close'), findsNothing);
  });

  test('steps follow the stage', () {
    final o = Order(
      id: 'o',
      bookId: 'b',
      edition: 2,
      stage: OrderStage.shipping,
      arrival: DateTime(2026, 12, 17),
    );
    final steps = TrackViewModel.steps(o, null);
    expect(steps.map((s) => s.state), [
      TrackStatus.done,
      TrackStatus.done,
      TrackStatus.current,
      TrackStatus.future,
    ]);
    expect(steps[1].peek, isFalse);
    expect(steps.last.body, 'Wrapped and ready for your shelf.');
    // Finished and current steps read as done, not as still to come.
    expect(
      [steps[1].meta, steps[1].body],
      ['Done', 'Your 32 pages are printed and bound.'],
    );
    expect(
      [steps[2].meta, steps[2].body],
      ['On its way', 'Our rider calls you before arriving.'],
    );

    final printing = TrackViewModel.steps(
      Order(
        id: 'o',
        bookId: 'b',
        edition: 2,
        stage: OrderStage.printing,
        arrival: DateTime(2026, 12, 17),
      ),
      null,
    );
    expect(printing[1].meta, 'In progress');
    expect(printing[1].peek, isTrue, reason: 'the demo shows Figma 15c');
    final real = TrackViewModel.steps(
      Order(
        id: 'o',
        bookId: 'b',
        edition: 2,
        stage: OrderStage.printing,
        arrival: DateTime(2026, 12, 17),
      ),
      null,
      binderyPhotos: false,
    );
    expect(real[1].peek, isFalse, reason: 'no bindery photos yet');
    expect(
      printing[2].body,
      'We’ll share the rider’s name and number.',
    ); // Figma 15
  });

  testWidgets('no active order says so', (tester) async {
    await pumpScreen(
      tester,
      const TrackScreen(),
      books: await figmaDraftRepo(tester),
      orders: _NoOrder(),
      reduceMotion: true,
    );
    expect(find.text('No books on their way right now.'), findsOneWidget);
  });

  testWidgets('fits every size and 1.3× text', (tester) async {
    final (books, orders) = await _gift(tester);
    await expectScreenFits(
      tester,
      const TrackScreen(fromOrder: true),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
  });
}
