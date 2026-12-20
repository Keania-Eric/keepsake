import '../../core/utils/view_state.dart';
import '../../data/models/book.dart';
import '../../data/models/checkout.dart';
import '../../data/models/order.dart';
import '../../data/repositories/order_repository.dart';
import '../shared/draft_view_model.dart';

/// 14 · Order placed: the edition number, who it's going to, share.
class PlacedViewModel extends DraftViewModel {
  PlacedViewModel({required super.books, required this.orders});

  final OrderRepository orders;

  Order? _order;
  Order? get order => _order;
  DeliveryDetails? _delivery;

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
    final who = d != null && d.isGift ? d.name : 'you';
    final secret = d != null && d.isGift && d.hidePrice
        ? ' The price stays a secret.'
        : '';
    return 'Your $ordinal edition is joining the shelf. We’ll text $who '
        'when it’s on the way.$secret';
  }

  @override
  Future<void> load() async {
    await super.load();
    if (book == null) return;
    _order = await orders.activeOrder();
    _delivery = await orders.chosenDelivery();
    notifyListeners();
  }
}
