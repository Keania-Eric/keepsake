import 'dart:async';

import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/checkout.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/price_repository.dart';
import '../shared/draft_view_model.dart';

/// 12 / 12a · Delivery: for me or as a gift, the form, and the bill.
class DeliveryViewModel extends DraftViewModel {
  DeliveryViewModel({
    required super.books,
    required this.orders,
    required this.prices,
  });

  final OrderRepository orders;
  final PriceRepository prices;

  static const maxNote = 200;

  final _forms = <DeliveryFor, DeliveryDetails>{};
  DeliveryFor _forWhom = DeliveryFor.gift;
  DeliveryFor get forWhom => _forWhom;

  DeliveryDetails? get details => _forms[_forWhom];

  Book? get book => switch (state) {
    Ready(:final data) => data,
    _ => null,
  };

  Quote? get quote {
    final b = book;
    final d = details;
    return b == null || d == null ? null : Quote.of(b, d, prices.latest);
  }

  bool get canContinue => details?.complete ?? false;

  @override
  Future<void> load() async {
    await prices.refresh();
    await super.load();
    if (book == null) return;
    for (final f in DeliveryFor.values) {
      _forms[f] = await orders.delivery(f);
    }
    _forWhom = (await orders.chosenDelivery()).forWhom;
    notifyListeners();
  }

  void setFor(DeliveryFor f) {
    if (f == _forWhom) return;
    _forWhom = f;
    notifyListeners();
  }

  void edit(DeliveryDetails Function(DeliveryDetails d) change) {
    final d = details;
    if (d == null) return;
    final changed = change(d);
    _forms[_forWhom] = changed;
    notifyListeners();
    // Kept as typed, so leaving 12 or a restart doesn't lose it.
    unawaited(orders.saveDelivery(changed));
  }

  /// Stores the chosen form; true when it's complete.
  Future<bool> next() async {
    final d = details;
    if (d == null || !d.complete) return false;
    await orders.saveDelivery(d);
    return true;
  }
}
