import 'package:flutter/foundation.dart';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/checkout.dart';
import '../../data/models/order.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/price_repository.dart';
import '../shared/draft_view_model.dart';

/// 13 · Payment (and 13a, paying in USD): method, contact, Pay.
class PaymentViewModel extends DraftViewModel {
  PaymentViewModel({
    required super.books,
    required this.orders,
    required this.prices,
    required this.auth,
    this.demo = false,
  });

  final OrderRepository orders;
  final PriceRepository prices;
  final AuthRepository auth;

  /// The tour: nothing is ordered, so the account isn't named either.
  final bool demo;

  DeliveryDetails? _delivery;
  String _contact = '';
  String get contact => _contact;

  PayMethod _method = PayMethod.card;
  PayMethod get method => _method;

  bool _paying = false;
  bool get paying => _paying;

  Book? get book => switch (state) {
    Ready(:final data) => data,
    _ => null,
  };

  Quote? get quote {
    final b = book;
    final d = _delivery;
    return b == null || d == null ? null : Quote.of(b, d, prices.latest);
  }

  /// "Linen Hardcover · 32 pages · gift to Lagos".
  String get summary {
    final q = quote;
    final d = _delivery;
    if (q == null || d == null) return '';
    final to = d.isGift ? 'gift to ${d.town}' : 'to ${d.town}';
    return '${q.bookLabel} · $to';
  }

  @override
  Future<void> load() async {
    await prices.refresh();
    await super.load();
    if (book == null) return;
    _delivery = await orders.chosenDelivery();
    _contact = await orders.contact();
    // An email account's address is the natural receipt email.
    if (_contact.isEmpty) {
      final user = await auth.currentUser();
      if (user != null && user.isEmail) _contact = user.contact;
    }
    notifyListeners();
  }

  /// Paystack needs an email for every payment (DECISIONS 2026-12-21).
  bool get emailValid => _email.hasMatch(_contact.trim());
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool get canPay => !_paying && emailValid;

  /// Why the last payment didn't go through; null when nothing to show.
  String? _error;
  String? get error => _error;

  void choose(PayMethod m) {
    if (_paying || m == _method) return;
    _method = m;
    _error = null;
    notifyListeners();
  }

  void setContact(String v) {
    final wasValid = emailValid;
    _contact = v;
    _error = null;
    orders.saveContact(v);
    if (emailValid != wasValid) notifyListeners();
  }

  /// Takes the payment; the new order, or null when it was cancelled or
  /// failed ([error] says why).
  Future<Order?> pay() async {
    final b = book;
    final d = _delivery;
    final q = quote;
    if (!canPay || b == null || d == null || q == null) return null;
    _paying = true;
    _error = null;
    notifyListeners();
    try {
      final order = await orders.place(
        book: b,
        delivery: d,
        method: _method,
        email: _contact.trim(),
        total: q.total,
      );
      await _nameAccount(d);
      return order;
    } on PaymentCancelled {
      return null;
    } on PriceChanged catch (e) {
      // The headline shows today's total once the list is reloaded.
      await prices.refresh();
      _error = e.message;
      return null;
    } on PaymentFailed catch (e) {
      _error = e.message;
      return null;
    } on Object catch (e) {
      debugPrint('Payment failed: $e');
      _error = 'The payment didn’t go through. Try again.';
      return null;
    } finally {
      _paying = false;
      notifyListeners();
    }
  }

  /// A phone or email account has no name until its first order delivered
  /// "For me" (openapi updateName). A gift's name is the recipient's. The
  /// order stands if this fails; the next one tries again.
  Future<void> _nameAccount(DeliveryDetails d) async {
    if (demo || d.isGift || d.name.trim().isEmpty) return;
    try {
      final user = await auth.currentUser();
      if (user != null && user.name == null) await auth.updateName(d.name);
    } on Object catch (e) {
      debugPrint('Naming the account failed: $e');
    }
  }
}
