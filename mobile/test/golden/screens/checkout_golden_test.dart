import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/features/delivery/delivery_screen.dart';
import 'package:keepsake/features/payment/payment_screen.dart';
import 'package:keepsake/features/placed/placed_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/golden.dart';
import '../../helpers/screen.dart';

typedef _Steps = Future<void> Function(WidgetTester tester);

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

/// Pays for the Figma draft as a gift to Tolu, as 12–13 would.
Future<void> _placeGift(
  WidgetTester t,
  BookRepository books,
  OrderRepository orders,
) => t
    .runAsync(() async {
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
    })
    .then((_) {});

/// Checkout: 12–14a.
void main() {
  final cases = <(String, Widget, _Steps?)>[
    ('12_delivery_send_as_a_gift', const DeliveryScreen(), null),
    (
      '12a_delivery_for_me',
      const DeliveryScreen(),
      (t) => _tap(t, 'segmented.For me'),
    ),
    ('13_payment', const PaymentScreen(), null),
    (
      '13a_paying_from_abroad',
      const PaymentScreen(),
      (t) => _tap(t, 'payment.abroad'),
    ),
    ('14_order_placed', const PlacedScreen(), null),
    (
      '14a_share_a_sneak_peek',
      const PlacedScreen(),
      (t) => _tap(t, 'placed.share'),
    ),
  ];
  for (final (name, screen, steps) in cases) {
    testWidgets(name, (tester) async {
      final books = await figmaDraftRepo(tester);
      final orders = MockOrderRepository(clock: fixedClock);
      if (screen is PlacedScreen) await _placeGift(tester, books, orders);
      await pumpScreen(
        tester,
        screen,
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      await steps?.call(tester);
      await precacheImages(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
