import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/models/user.dart';
import 'package:keepsake/data/repositories/auth_repository.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/features/delivery/delivery_screen.dart';
import 'package:keepsake/features/payment/payment_screen.dart';
import 'package:keepsake/features/placed/placed_screen.dart';
import 'package:keepsake/features/tour/tour_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(find.byKey(Key(key)));
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

Future<(BookRepository, MockOrderRepository)> _repos(WidgetTester t) async =>
    (await figmaDraftRepo(t), MockOrderRepository(clock: fixedClock));

Finder _field(String key) => find.descendant(
  of: find.byKey(Key(key)),
  matching: find.byType(EditableText),
);

void main() {
  group('12 Delivery', () {
    testWidgets('opens on the gift form with the bill', (tester) async {
      final (books, orders) = await _repos(tester);
      await pumpScreen(
        tester,
        const DeliveryScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      expect(find.text('Tolu Adeyemi'), findsOneWidget);
      expect(find.text('GIFT NOTE'), findsOneWidget);
      expect(find.text('₦48,500'), findsOneWidget);
    });

    testWidgets('each form keeps its own text', (tester) async {
      final (books, orders) = await _repos(tester);
      await pumpScreen(
        tester,
        const DeliveryScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      await tester.enterText(_field('delivery.name'), 'Kemi');
      await _tap(tester, 'segmented.For me');
      expect(find.text('Dami Okafor'), findsOneWidget);
      expect(find.text('GIFT NOTE'), findsNothing);
      await _tap(tester, 'segmented.Send as a gift');
      expect(find.text('Kemi'), findsOneWidget);
    });

    testWidgets('outside Lagos costs more to deliver', (tester) async {
      final (books, orders) = await _repos(tester);
      await pumpScreen(
        tester,
        const DeliveryScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      await tester.enterText(_field('delivery.city'), 'Abuja, FCT');
      await tester.pumpAndSettle();
      expect(find.text('Delivery · Abuja, 3–5 days'), findsOneWidget);
      expect(find.text('₦50,000'), findsOneWidget);
    });

    testWidgets('a blank field holds Continue; filled it goes to payment', (
      tester,
    ) async {
      final (books, orders) = await _repos(tester);
      await pumpScreen(
        tester,
        const DeliveryScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      await tester.enterText(_field('delivery.phone'), ' ');
      await tester.pumpAndSettle();
      await _tap(tester, 'delivery.continue');
      expect(find.text('stub:payment'), findsNothing);
      await tester.enterText(_field('delivery.phone'), '+234 1');
      await tester.pumpAndSettle();
      await _tap(tester, 'delivery.continue');
      expect(find.text('stub:payment'), findsOneWidget);
      final saved = await tester.runAsync(orders.chosenDelivery);
      expect(saved!.phone, '+234 1');
    });
  });

  group('13 Payment', () {
    testWidgets('Pay places the order and opens Order placed', (tester) async {
      final (books, orders) = await _repos(tester);
      await pumpScreen(
        tester,
        const PaymentScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      expect(find.text('Linen Hardcover · 32 pages · gift to Lagos'), findsOne);
      await _tap(tester, 'payment.ussd');
      expect(find.byKey(const Key('payment.cardNumber')), findsNothing);
      await _tap(tester, 'payment.pay');
      expect(find.text('stub:placed'), findsOneWidget);
      final order = await tester.runAsync(orders.activeOrder);
      expect(order!.edition, 5);
      expect(order.total, 48500);
    });

    testWidgets('paying from abroad shows dollars and pays', (tester) async {
      final (books, orders) = await _repos(tester);
      await pumpScreen(
        tester,
        const PaymentScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      await _tap(tester, 'payment.abroad');
      expect(find.text(r'$31.40'), findsOneWidget);
      await _tap(tester, 'payment.abroad.card');
      expect(find.text('stub:placed'), findsOneWidget);
    });

    // The account is named from the first "For me" order only (updateName).
    for (final (label, forWhom, demo, named) in [
      ('a For me order names an unnamed account', DeliveryFor.me, false, true),
      ('a gift never names the account', DeliveryFor.gift, false, false),
      ('the tour never names the account', DeliveryFor.me, true, false),
    ]) {
      testWidgets(label, (tester) async {
        final (books, orders) = await _repos(tester);
        await orders.saveDelivery(MockData.delivery(forWhom));
        final auth = MockAuthRepository(
          user: const User(name: null, contact: 'dami@example.com'),
        );
        final tour = TourController();
        if (demo) tour.start();
        await pumpScreen(
          tester,
          const PaymentScreen(),
          books: books,
          orders: orders,
          auth: auth,
          tour: tour,
          reduceMotion: true,
        );
        await _tap(tester, 'payment.pay');
        expect(find.text('stub:placed'), findsOneWidget);
        expect(auth.user?.name, named ? 'Dami Okafor' : isNull);
      });
    }

    testWidgets('an account with a name keeps it', (tester) async {
      final (books, orders) = await _repos(tester);
      await orders.saveDelivery(MockData.delivery(DeliveryFor.me));
      final auth = MockAuthRepository(user: MockData.account());
      await pumpScreen(
        tester,
        const PaymentScreen(),
        books: books,
        orders: orders,
        auth: auth,
        reduceMotion: true,
      );
      await _tap(tester, 'payment.pay');
      expect(auth.user?.name, 'Tolu Adeyemi');
    });
  });

  group('14 Order placed', () {
    Future<void> place(
      WidgetTester t,
      BookRepository books,
      OrderRepository orders,
      DeliveryDetails d,
    ) => t.runAsync(() async {
      await orders.saveDelivery(d);
      final Book draft = (await books.currentDraft())!;
      await orders.place(book: draft, delivery: d, method: PayMethod.card);
    });

    testWidgets('a gift keeps the price secret', (tester) async {
      final (books, orders) = await _repos(tester);
      await place(tester, books, orders, MockData.delivery(DeliveryFor.gift));
      await pumpScreen(
        tester,
        const PlacedScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      expect(find.text('No. 005'), findsOneWidget);
      expect(find.textContaining('text Tolu Adeyemi'), findsOneWidget);
      expect(find.textContaining('price stays a secret'), findsOneWidget);
      await _tap(tester, 'placed.track');
      expect(find.text('stub:track'), findsOneWidget);
    });

    testWidgets('for me, it texts you', (tester) async {
      final (books, orders) = await _repos(tester);
      await place(tester, books, orders, MockData.delivery(DeliveryFor.me));
      await pumpScreen(
        tester,
        const PlacedScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      expect(find.textContaining('text you'), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
    });

    testWidgets('share copies the link; Open shows the peek', (tester) async {
      final (books, orders) = await _repos(tester);
      await place(tester, books, orders, MockData.delivery(DeliveryFor.gift));
      await pumpScreen(
        tester,
        const PlacedScreen(),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      await _tap(tester, 'placed.share');
      expect(find.text(MockData.peekLink), findsOneWidget);
      await _tap(tester, 'placed.copy');
      expect(find.text('Copied'), findsOneWidget);
      await _tap(tester, 'placed.share.Open');
      expect(find.text('stub:preview'), findsOneWidget);
    });
  });

  for (final (name, screen) in <(String, Widget)>[
    ('delivery', const DeliveryScreen()),
    ('payment', const PaymentScreen()),
    ('placed', const PlacedScreen()),
  ]) {
    testWidgets('$name fits every size and 1.3× text', (tester) async {
      final (books, orders) = await _repos(tester);
      await expectScreenFits(
        tester,
        screen,
        books: books,
        orders: orders,
        reduceMotion: true,
      );
    });
  }
}
