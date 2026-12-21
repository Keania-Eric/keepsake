import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/widgets/app_button.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/models/order.dart';
import 'package:keepsake/data/models/support.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/data/repositories/support_repository.dart';
import 'package:keepsake/features/tour/tour_controller.dart';
import 'package:keepsake/features/track/track_help.dart';
import 'package:keepsake/features/track/track_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/screen.dart';

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(find.byKey(Key(key)));
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

Finder _field(String key) => find.descendant(
  of: find.byKey(Key(key)),
  matching: find.byType(EditableText),
);

/// A gift to Tolu in Ikoyi, paid and printing.
Future<(BookRepository, MockOrderRepository)> _gift(WidgetTester t) async {
  final books = await figmaDraftRepo(t);
  final orders = MockOrderRepository(clock: fixedClock);
  await t.runAsync(() async {
    final gift = MockData.delivery(DeliveryFor.gift);
    await orders.saveDelivery(gift);
    await orders.place(
      book: (await books.currentDraft())!,
      delivery: gift,
      method: PayMethod.card,
      email: 'dami@example.com',
      total: 48500,
    );
  });
  return (books, orders);
}

Future<MockOrderRepository> _open(
  WidgetTester t, {
  SupportRepository? support,
  TourController? tour,
}) async {
  final (books, orders) = await _gift(t);
  await pumpScreen(
    t,
    const TrackScreen(),
    books: books,
    orders: orders,
    support: support,
    tour: tour,
    reduceMotion: true,
  );
  await _tap(t, 'track.help');
  return orders;
}

/// Lets the toast time out, so no timer is left running.
Future<void> _settleToast(WidgetTester t) => t.pump(const Duration(seconds: 5));

void main() {
  testWidgets('Help shows the ways staff set up', (tester) async {
    await _open(
      tester,
      support: MockSupportRepository(
        const SupportContact(
          whatsapp: '',
          phone: '+2348012345678',
          hours: '9am–6pm, Mon–Sat',
          replyTime: 'Usually replies in 5 minutes',
        ),
      ),
    );
    expect(find.byKey(const Key('track.help.Chat on WhatsApp')), findsNothing);
    expect(find.text('9am–6pm, Mon–Sat'), findsOneWidget);
    expect(
      find.byKey(const Key('track.help.Change delivery address')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('track.help.Report a problem')),
      findsOneWidget,
    );
  });

  testWidgets('the address changes from the Help sheet', (tester) async {
    final orders = await _open(tester);
    await _tap(tester, 'track.help.Change delivery address');
    expect(
      tester
          .widget<EditableText>(_field('track.address.address'))
          .controller
          .text,
      '14 Bourdillon Road, Ikoyi',
    );
    expect(
      tester
          .widget<AppButton>(find.byKey(const Key('track.address.save')))
          .onPressed,
      isNull, // nothing changed yet
    );

    await tester.enterText(
      _field('track.address.address'),
      '22 Herbert Macaulay Way, Yaba',
    );
    await tester.pump();
    await _tap(tester, 'track.address.save');

    expect(find.text('Change delivery address'), findsNothing);
    expect(find.text('Gift to Tolu Adeyemi, Yaba'), findsOneWidget);
    expect(
      find.text('Address changed. We’ll deliver to Yaba.'),
      findsOneWidget,
    );
    final order = await tester.runAsync(orders.activeOrder);
    expect(order?.delivery?.address, '22 Herbert Macaulay Way, Yaba');
    expect(order?.delivery?.note, isNotEmpty); // the gift note stays
    await _settleToast(tester);
  });

  testWidgets('a problem report reaches support with the order', (
    tester,
  ) async {
    final support = MockSupportRepository();
    await _open(tester, support: support);
    await _tap(tester, 'track.help.Report a problem');
    await _tap(tester, 'track.report.delivery');
    await tester.enterText(
      _field('track.report.message'),
      ' The rider called while I was out. ',
    );
    await tester.pump();
    await _tap(tester, 'track.report.send');

    expect(find.text('Report a problem'), findsNothing);
    expect(
      find.text('Sent. We’ll get back to you within a day.'),
      findsOneWidget,
    );
    final (orderId, reason, message) = support.reports.single;
    expect(orderId, startsWith('order-')); // the order on screen
    expect(reason, ProblemReason.delivery);
    expect(message, 'The rider called while I was out.');
    await _settleToast(tester);
  });

  testWidgets('the tour never sends a report', (tester) async {
    final support = MockSupportRepository();
    final tour = TourController()..start();
    await _open(tester, support: support, tour: tour);
    await _tap(tester, 'track.help.Report a problem');
    await _tap(tester, 'track.report.other');
    await tester.enterText(_field('track.report.message'), 'Just trying it');
    await tester.pump();
    await _tap(tester, 'track.report.send');
    expect(support.reports, isEmpty);
    await _settleToast(tester);
  });

  test('once shipped, the address is locked', () async {
    final orders = MockOrderRepository(clock: fixedClock);
    final shipped = Order(
      id: 'x',
      bookId: 'b',
      edition: 1,
      stage: OrderStage.shipping,
      arrival: DateTime(2026, 12, 26),
      delivery: MockData.delivery(DeliveryFor.me),
    );
    await expectLater(
      orders.changeAddress(shipped, MockData.delivery(DeliveryFor.me)),
      throwsA(isA<AddressLocked>()),
    );
  });

  test('WhatsApp opens a chat with the number, naming the order', () {
    final order = Order(
      id: 'x',
      bookId: 'b',
      edition: 5,
      stage: OrderStage.printing,
      arrival: DateTime(2026, 12, 26),
    );
    expect(
      whatsappLink('+234 801 234 5678', order).toString(),
      'https://wa.me/2348012345678?text=Hi+Keepsake%2C+it%E2%80%99s+about+Edition+No.+005.',
    );
  });
}
