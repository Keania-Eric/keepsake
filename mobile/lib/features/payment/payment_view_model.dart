import 'package:flutter/foundation.dart';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/checkout.dart';
import '../../data/models/order.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../shared/draft_view_model.dart';

/// 13 · Payment (and 13a, paying in USD): method, contact, Pay.
class PaymentViewModel extends DraftViewModel {
  PaymentViewModel({
    required super.books,
    required this.orders,
    required this.auth,
    this.demo = false,
  });

  final OrderRepository orders;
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
    return b == null || d == null ? null : Quote.of(b, d);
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
    await super.load();
    if (book == null) return;
    _delivery = await orders.chosenDelivery();
    _contact = await orders.contact();
    notifyListeners();
  }

  void choose(PayMethod m) {
    if (_paying || m == _method) return;
    _method = m;
    notifyListeners();
  }

  void setContact(String v) {
    _contact = v;
    orders.saveContact(v);
  }

  /// Takes the (mock) payment; the new order, or null if it failed.
  Future<Order?> pay() async {
    final b = book;
    final d = _delivery;
    if (_paying || b == null || d == null) return null;
    _paying = true;
    notifyListeners();
    try {
      final order = await orders.place(book: b, delivery: d, method: _method);
      await _nameAccount(d);
      return order;
    } on Object {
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
