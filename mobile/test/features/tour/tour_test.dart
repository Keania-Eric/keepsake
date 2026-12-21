import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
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

Future<void> _tap(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

Finder _tip(String message) => find.text(message);

void main() {
  group('TourController', () {
    test('walks the stages in order', () {
      final tour = TourController()..start();
      expect(tour.stepOn(TourStage.pick)?.target, 'picker.photo');
      tour.reached('picker.add');
      expect(tour.index, 0, reason: 'wrong target is ignored');
      tour
        ..reached('picker.photo')
        ..reached('picker.add');
      expect(tour.stage, TourStage.edit);
      expect(tour.stepOn(TourStage.pick), isNull);
      expect(tourAt(TourStage.end).stage, TourStage.end);
    });

    test('a drop short of the bin goes back a step', () {
      final tour = tourAt(TourStage.pages)..reached('pages.spread');
      expect(tour.stepOn(TourStage.pages)?.target, 'pages.bin');
      tour.stepBack('pages.bin');
      expect(tour.stepOn(TourStage.pages)?.target, 'pages.spread');
    });

    test('ending hides every step', () {
      final tour = TourController()
        ..start()
        ..end();
      expect(tour.active, isFalse);
      expect(tour.stepOn(TourStage.pick), isNull);
    });
  });

  test('the demo leaves no book or order behind', () async {
    final books = MockBookRepository(clock: fixedClock);
    final orders = MockOrderRepository(clock: fixedClock);
    final shelf = await books.shelf();
    final order = await orders.activeOrder();
    await books.beginDemo();
    await orders.beginDemo();
    final draft = await books.startDraft(MockData.figmaSelection());
    await orders.place(
      book: draft,
      delivery: MockData.delivery(DeliveryFor.gift),
      method: PayMethod.card,
      email: 'dami@example.com',
      total: 48500,
    );
    await books.endDemo();
    await orders.endDemo();
    expect(await books.shelf(), shelf);
    expect((await orders.activeOrder())?.id, order?.id);
  });

  testWidgets('T1: tap a photo, then Add skips sign-up', (tester) async {
    final tour = TourController();
    await pumpScreen(
      tester,
      const PickerScreen(startTour: true),
      tour: tour,
      reduceMotion: true,
    );
    expect(_tip('Tap photos to add or remove them'), findsOneWidget);
    expect(find.text('STEP 1 OF 2'), findsOneWidget);
    // The dim swallows taps outside the spotlight.
    await tester.tapAt(const Offset(40, 300));
    await tester.pumpAndSettle();
    expect(find.text('34 Photos Selected'), findsOneWidget);
    await tester.tap(find.byKey(const Key('picker.tile.photo-4')));
    await tester.pumpAndSettle();
    expect(_tip('Tap Add when you’re happy'), findsOneWidget);
    await _tap(tester, 'picker.add');
    expect(find.text('stub:building'), findsOneWidget);
    expect(tour.stage, TourStage.edit);
  });

  testWidgets('coach marks fit every size and 1.3× text', (tester) async {
    for (final size in [figmaFrame, ...sweepSizes]) {
      for (final scale in [1.0, 1.3]) {
        await pumpScreen(
          tester,
          const PickerScreen(startTour: true),
          tour: TourController(),
          reduceMotion: true,
          size: size,
          textScale: scale,
        );
        expect(tester.takeException(), isNull, reason: 'T1 $size $scale');
        final tip = tester.getRect(find.byKey(const Key('tour.tip')));
        expect(tip.left, greaterThanOrEqualTo(0));
        expect(tip.right, lessThanOrEqualTo(size.width));
      }
    }
  });

  testWidgets('Skip tour ends it', (tester) async {
    final tour = TourController();
    await pumpScreen(
      tester,
      const PickerScreen(startTour: true),
      tour: tour,
      reduceMotion: true,
    );
    await _tap(tester, 'tour.skip');
    expect(tour.active, isFalse);
    expect(find.byKey(const Key('tour.tip')), findsNothing);
  });

  testWidgets('T2: the seven edit steps', (tester) async {
    final tour = tourAt(TourStage.edit);
    await pumpScreen(
      tester,
      const EditScreen(autofocusCaption: false),
      books: await figmaDraftRepo(tester),
      tour: tour,
      reduceMotion: true,
    );
    expect(_tip('Tap a photo to edit it'), findsOneWidget);
    await _tap(tester, 'edit.slot.r0');
    expect(_tip('Zoom or flip it, then tap Done'), findsOneWidget);
    await _tap(tester, 'edit.adjustDone');
    expect(_tip('Try another layout'), findsOneWidget);
    await _tap(tester, 'edit.layout.grid');
    expect(_tip('Open Caption to write a line'), findsOneWidget);
    await _tap(tester, 'segmented.Caption');
    expect(_tip('Head back to Layout'), findsOneWidget);
    await _tap(tester, 'segmented.Layout');
    expect(_tip('Swipe to the next spread'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('edit.spreads')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(_tip('Tap Done to see every page'), findsOneWidget);
    await _tap(tester, 'edit.done');
    expect(tour.stage, TourStage.pages);
  });

  testWidgets('T3: hold, drop on the bin, Done', (tester) async {
    final tour = tourAt(TourStage.pages);
    await pumpScreen(
      tester,
      const PagesScreen(),
      books: await figmaDraftRepo(tester),
      tour: tour,
      reduceMotion: true,
    );
    expect(_tip('Hold a spread to move it'), findsOneWidget);
    final g = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('pages.spread.1'))),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await g.moveBy(const Offset(0, 20));
    await tester.pump();
    await tester.pump();
    expect(_tip('Drop it on the bin to remove it'), findsOneWidget);
    await g.moveTo(tester.getCenter(find.byKey(const Key('pages.bin'))));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    await _tap(tester, 'pages.remove.cancel');
    expect(_tip('Tap Done to preview your book'), findsOneWidget);
    await _tap(tester, 'pages.done');
    expect(tour.stage, TourStage.end);
  });

  group('T4 end card', () {
    Future<(TourController, OrderRepository)> pump(WidgetTester t) async {
      final books = await figmaDraftRepo(t);
      final orders = MockOrderRepository(clock: fixedClock);
      final tour = tourAt(TourStage.end);
      await t.runAsync(() async {
        await orders.beginDemo();
        final draft = await books.currentDraft();
        await orders.place(
          book: draft!,
          delivery: MockData.delivery(DeliveryFor.gift),
          method: PayMethod.card,
          email: 'dami@example.com',
          total: 48500,
        );
      });
      await pumpScreen(
        t,
        const TrackScreen(fromOrder: true),
        books: books,
        orders: orders,
        tour: tour,
        reduceMotion: true,
      );
      return (tour, orders);
    }

    testWidgets('says nothing was ordered; Look around closes it', (
      tester,
    ) async {
      final (tour, orders) = await pump(tester);
      expect(find.text('That’s the tour'), findsOneWidget);
      await _tap(tester, 'tour.secondary');
      expect(find.text('That’s the tour'), findsNothing);
      expect(tour.active, isFalse);
      final order = await tester.runAsync(orders.activeOrder);
      expect(order?.edition, 4, reason: 'the demo order is gone');
    });

    testWidgets('Start my own book goes to Pick without the prompt', (
      tester,
    ) async {
      await pump(tester);
      await _tap(tester, 'tour.primary');
      expect(find.text('stub:pick'), findsOneWidget);
    });
  });
}
