import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/core/theme/app_motion.dart';
import 'package:keepsake/core/widgets/app_undo_toast.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/order.dart';
import 'package:keepsake/data/repositories/book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';
import 'package:keepsake/features/placed/placed_screen.dart';
import 'package:keepsake/features/placed/placed_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/screen.dart';

/// The server's view once paid: the order names the book, which is no
/// longer a draft.
class _Paid extends MockOrderRepository {
  _Paid(this.order) : super(clock: fixedClock);

  final Order order;

  @override
  Future<Order?> activeOrder() async => order;

  @override
  Future<Order> confirm(String orderId) async => orderId == order.id
      ? order
      : throw const PaymentFailed('We haven’t received this payment yet.');
}

/// Once paid, the book is on the shelf but no longer the current draft.
class _Shelved extends MockBookRepository {
  _Shelved() : super(clock: fixedClock);

  bool ordered = false;

  @override
  Future<Book?> currentDraft() async => ordered ? null : super.currentDraft();
}

Future<(BookRepository, _Paid)> _paidBook(WidgetTester tester) async {
  final books = _Shelved();
  final draft = (await tester.runAsync(() async {
    final d = await books.startDraft(MockData.figmaSelection());
    return books.saveTitle(
      d,
      title: 'Detty December',
      subtitle: 'Lagos · 2026',
    );
  }))!;
  books.ordered = true;
  final o = MockData.activeOrder(fixedClock());
  return (
    books,
    _Paid(
      Order(
        id: 'order-paid',
        bookId: draft.id,
        edition: 5,
        stage: OrderStage.printing,
        arrival: o.arrival,
        recipient: 'Tolu Adeyemi',
        isGift: true,
        total: 48500,
      ),
    ),
  );
}

AppUndoToast _toast(WidgetTester t) =>
    t.widget<AppUndoToast>(find.byKey(const Key('placed.toast')));

void main() {
  testWidgets('back from Paystack, 14 confirms the order and says so', (
    tester,
  ) async {
    final (books, orders) = await _paidBook(tester);
    await pumpScreen(
      tester,
      const PlacedScreen(paying: 'order-paid'),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
    expect(find.text('No. 005'), findsOneWidget);
    expect(find.textContaining('on its way to Tolu Adeyemi'), findsOneWidget);
    expect(_toast(tester).visible, isTrue);
    expect(find.text(PlacedViewModel.paidNotice), findsOneWidget);

    await tester.pump(AppMotion.toastVisible);
    expect(_toast(tester).visible, isFalse);
  });

  testWidgets('a payment that hasn’t arrived goes back to payment', (
    tester,
  ) async {
    final (books, orders) = await _paidBook(tester);
    await pumpScreen(
      tester,
      const PlacedScreen(paying: 'someone-elses'),
      books: books,
      orders: orders,
      reduceMotion: true,
    );
    expect(find.text('We haven’t received this payment yet.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('placed.payment')));
    await tester.pumpAndSettle();
    expect(find.text('stub:payment'), findsOneWidget);
  });

  testWidgets('just paid in the app: the toast shows; opened later: it '
      'doesn’t', (tester) async {
    for (final paid in [true, false]) {
      final (books, orders) = await _paidBook(tester);
      await pumpScreen(
        tester,
        PlacedScreen(paid: paid),
        books: books,
        orders: orders,
        reduceMotion: true,
      );
      expect(find.text('No. 005'), findsOneWidget);
      expect(_toast(tester).visible, paid);
      await tester.pump(AppMotion.toastVisible);
    }
  });
}
