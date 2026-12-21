import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/features/edit/edit_screen.dart';
import 'package:keepsake/features/pages/pages_screen.dart';
import 'package:keepsake/features/picker/picker_screen.dart';
import 'package:keepsake/features/tour/tour_controller.dart';
import 'package:keepsake/features/track/track_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/figma_draft.dart';
import '../../helpers/golden.dart';
import '../../helpers/screen.dart';
import '../../helpers/tour.dart';

/// T1–T4: the coach marks on the real screens, still (reduced motion).
void main() {
  final cases = <(String, Widget, TourStage)>[
    (
      't1_tour_step_on_pick',
      const PickerScreen(startTour: true),
      TourStage.pick,
    ),
    ('t2_tour_step_on_edit', const EditScreen(), TourStage.edit),
    ('t3_tour_step_on_pages', const PagesScreen(), TourStage.pages),
    ('t4_thats_the_tour', const TrackScreen(fromOrder: true), TourStage.end),
  ];
  for (final (name, screen, stage) in cases) {
    testWidgets(name, (tester) async {
      final books = await figmaDraftRepo(tester);
      // Figma's order: placed Sat 12 Dec at 10:24, a gift to Tolu.
      final orders = MockOrderRepository(
        clock: () => DateTime(2026, 12, 12, 10, 24),
      );
      await tester.runAsync(() async {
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
      await pumpScreen(
        tester,
        screen,
        books: books,
        orders: orders,
        tour: stage == TourStage.pick ? TourController() : tourAt(stage),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      await precacheImages(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
