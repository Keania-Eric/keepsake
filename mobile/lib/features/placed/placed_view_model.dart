import 'dart:async';

import '../../core/theme/app_motion.dart';
import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/checkout.dart';
import '../../data/models/order.dart';
import '../../data/repositories/order_repository.dart';
import '../shared/draft_view_model.dart';

/// 14 · Order placed: the edition number, who it's going to, share.
/// [paying] is an order to confirm first (back from Paystack's page on the
/// web); [paid] says the payment went through just now. Either shows the
/// "Payment received" toast.
class PlacedViewModel extends DraftViewModel {
  PlacedViewModel({
    required super.books,
    required this.orders,
    this.paying,
    this.paid = false,
    this.noticeFor = AppMotion.toastVisible,
  });

  final OrderRepository orders;
  final String? paying;
  final bool paid;
  final Duration noticeFor;

  static const paidNotice = 'Payment received';

  Order? _order;
  Order? get order => _order;
  DeliveryDetails? _delivery;

  /// Why [paying] couldn't be confirmed; null otherwise.
  String? _unpaid;
  String? get unpaid => _unpaid;

  String? _notice;
  String? get notice => _notice;
  Timer? _noticeTimer;

  Book? get book => switch (state) {
    Ready(:final data) => data,
    _ => null,
  };

  static const _ordinals = [
    'first', 'second', 'third', 'fourth', 'fifth', 'sixth', //
    'seventh', 'eighth', 'ninth', 'tenth', 'eleventh', 'twelfth',
  ];

  /// "No. 005".
  String get edition =>
      'No. ${(_order?.edition ?? 1).toString().padLeft(3, '0')}';

  String get message {
    final n = _order?.edition ?? 1;
    final ordinal = n <= _ordinals.length ? _ordinals[n - 1] : 'newest';
    final d = _delivery;
    // The order is the record; the forms on this device may be gone (web
    // reload after Paystack's page).
    final gift = _order?.isGift ?? d?.isGift ?? false;
    // The buyer gets the emails; a gift's recipient is never contacted.
    final to = gift ? ' to ${_order?.recipient ?? d?.name ?? 'them'}' : '';
    final secret = gift && d != null && d.isGift && d.hidePrice
        ? ' The price stays a secret.'
        : '';
    return 'Your $ordinal edition is joining the shelf. We’ll email you '
        'when it’s on its way$to.$secret';
  }

  /// The paid book: once paid it is no longer the current draft.
  @override
  Future<Book?> fetch() async {
    if (paying case final id?) {
      try {
        _order = await orders.confirm(id);
      } on PaymentFailed catch (e) {
        _unpaid = e.message;
        return null;
      }
    } else {
      _order = await orders.activeOrder();
    }
    if (_order case final o?) {
      for (final b in await books.shelf()) {
        if (b.id == o.bookId) return b;
      }
    }
    return books.currentDraft();
  }

  @override
  Future<void> load() async {
    await super.load();
    if (book == null) return;
    _delivery = await orders.chosenDelivery();
    if (paid || paying != null) _show(paidNotice);
    notifyListeners();
  }

  void _show(String message) {
    _notice = message;
    _noticeTimer?.cancel();
    _noticeTimer = Timer(noticeFor, () {
      _notice = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    super.dispose();
  }
}
