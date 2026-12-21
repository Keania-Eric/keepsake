import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/features/track/track_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/golden.dart';
import '../../helpers/screen.dart';

typedef _Steps = Future<void> Function(WidgetTester tester);

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

/// Figma's order: placed Sat 12 Dec at 10:24, a gift to Tolu in Ikoyi.
DateTime _placedAt() => DateTime(2026, 12, 12, 10, 24);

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

/// 15–15c.
void main() {
  final cases = <(String, TrackScreen, _Steps?)>[
    ('15_order_tracker_from_order', const TrackScreen(fromOrder: true), null),
    ('15a_order_tracker_from_home', const TrackScreen(), null),
    (
      '15b_help_sheet',
      const TrackScreen(fromOrder: true),
      (t) => _tap(t, 'track.help'),
    ),
    (
      '15c_bindery_peek',
      const TrackScreen(fromOrder: true),
      (t) => _tap(t, 'track.peek'),
    ),
  ];
  for (final (name, screen, steps) in cases) {
    testWidgets(name, (tester) async {
      final books = await figmaDraftRepo(tester);
      final orders = MockOrderRepository(clock: _placedAt);
      await _placeGift(tester, books, orders);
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
