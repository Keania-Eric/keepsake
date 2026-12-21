import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/models/order.dart';
import 'package:keepsake/data/models/price_list.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/data/repositories/price_repository.dart';
import 'package:keepsake/features/format/format_screen.dart';
import 'package:keepsake/features/pages/pages_screen.dart';
import 'package:keepsake/features/payment/payment_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

/// Staff saved this in the admin: dearer hardcover, pages and Lagos delivery.
const _raised = PriceList(
  softcover: 30000,
  hardcover: 50000,
  includedPages: 32,
  extraPair: 2000,
  lagosDelivery: 4000,
  lagosTime: 'Next day',
  elsewhereDelivery: 5000,
  elsewhereTime: '3–5 days',
  nairaPerUsd: 1600,
);

/// The server's list: the app sees [next] only when it refreshes.
class _Server implements PriceRepository {
  @override
  PriceList latest = PriceList.launch;
  PriceList next = PriceList.launch;

  @override
  Future<PriceList> refresh() async => latest = next;
}

/// Refuses the first Pay at old prices, then records what was sent.
class _Checkout extends MockOrderRepository {
  _Checkout() : super(clock: fixedClock);

  final totals = <int>[];

  @override
  Future<Order> place({
    required Book book,
    required DeliveryDetails delivery,
    required PayMethod method,
    required String email,
    required int total,
  }) async {
    totals.add(total);
    if (totals.length == 1) {
      throw const PriceChanged(
        total: 54000,
        message: 'Our prices changed while you were checking out. Your total is now ₦54,000.',
      );
    }
    throw const PaymentCancelled();
  }
}

void main() {
  testWidgets('08 shows each format at the server’s price', (tester) async {
    await pumpScreen(
      tester,
      const FormatScreen(),
      books: await figmaDraftRepo(tester),
      prices: MockPriceRepository(_raised),
    );
    expect(find.text('₦30,000'), findsOneWidget);
    expect(find.text('₦50,000'), findsWidgets);
  });

  testWidgets('10 shows the server’s price per extra pair', (tester) async {
    await pumpScreen(
      tester,
      const PagesScreen(),
      books: await figmaDraftRepo(tester),
      prices: MockPriceRepository(_raised),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('pages.count'))).data,
      contains('+₦2,000 per extra pair'),
    );
  });

  testWidgets('13 gets the new total when prices change at Pay', (
    tester,
  ) async {
    final books = await figmaDraftRepo(tester);
    final orders = _Checkout();
    await orders.saveDelivery(MockData.delivery(DeliveryFor.gift));
    final prices = _Server();
    await pumpScreen(
      tester,
      const PaymentScreen(),
      books: books,
      orders: orders,
      prices: prices,
      reduceMotion: true,
    );
    String total() =>
        tester.widget<Text>(find.byKey(const Key('payment.total'))).data ?? '';
    expect(total(), contains('48,500'));

    // Staff raise the prices while the buyer is on 13.
    prices.next = _raised;
    await tester.enterText(
      find.byKey(const Key('payment.contact')),
      'dami@example.com',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('payment.pay')));
    await tester.tap(find.byKey(const Key('payment.pay')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('payment.note'))).data,
      contains('₦54,000'),
    );
    expect(total(), contains('54,000'));

    await tester.ensureVisible(find.byKey(const Key('payment.pay')));
    await tester.tap(find.byKey(const Key('payment.pay')));
    await tester.pumpAndSettle();
    expect(orders.totals, [48500, 54000]);
  });
}
