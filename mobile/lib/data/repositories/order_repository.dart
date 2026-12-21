import '../models/book.dart';
import '../models/checkout.dart';
import '../models/order.dart';
import 'mock_data.dart';

/// The buyer closed the payment sheet: nothing to show.
class PaymentCancelled implements Exception {
  const PaymentCancelled();
}

/// The payment didn't go through; [message] is written for people.
class PaymentFailed implements Exception {
  const PaymentFailed(this.message);

  final String message;

  @override
  String toString() => 'PaymentFailed($message)';
}

/// The prices changed since the buyer saw the total: nothing was charged.
/// [total] is today's; reload the prices and show it before paying again.
class PriceChanged implements Exception {
  const PriceChanged({required this.total, required this.message});

  final int total;
  final String message;

  @override
  String toString() => 'PriceChanged($total)';
}

/// The order has shipped, so its address can't change (15b).
class AddressLocked implements Exception {
  const AddressLocked(this.message);
  final String message;

  @override
  String toString() => 'AddressLocked($message)';
}

abstract interface class OrderRepository {
  /// The order still in production or transit, if any.
  Future<Order?> activeOrder();

  /// Whether the tracker can show a photo from the bindery (15c). Only the
  /// demo has one; staff can't upload them yet.
  bool get binderyPhotos;

  /// The delivery form as last left, or the prefilled one.
  Future<DeliveryDetails> delivery(DeliveryFor forWhom);

  /// Remembers which form is in use and what it says.
  Future<void> saveDelivery(DeliveryDetails details);

  /// The form chosen last (12 → 13).
  Future<DeliveryDetails> chosenDelivery();

  /// The email for the receipt (13); Paystack requires one.
  Future<String> contact();

  Future<void> saveContact(String contact);

  /// The guided tour's demo (H): nothing placed after [beginDemo] survives
  /// [endDemo].
  Future<void> beginDemo();
  Future<void> endDemo();

  /// Takes payment and starts production of [book]. [total] is what the
  /// buyer saw. Throws [PriceChanged] when today's total differs,
  /// [PaymentCancelled] when the buyer closes the payment sheet and
  /// [PaymentFailed] when the payment doesn't go through.
  Future<Order> place({
    required Book book,
    required DeliveryDetails delivery,
    required PayMethod method,
    required String email,
    required int total,
  });

  /// Sends [order] to [to]'s name, phone, address and city instead (15b).
  /// Free; throws [AddressLocked] once it has shipped.
  Future<Order> changeAddress(Order order, DeliveryDetails to);

  /// The order once its payment for [orderId] has arrived, for a buyer back
  /// from Paystack's page. Throws [PaymentFailed] when it hasn't.
  Future<Order> confirm(String orderId);
}

class MockOrderRepository implements OrderRepository {
  MockOrderRepository({DateTime Function()? clock, this.delay = Duration.zero})
    : _clock = clock ?? DateTime.now,
      _order = MockData.activeOrder((clock ?? DateTime.now)());

  final DateTime Function() _clock;
  Order? _order;
  final Duration delay;

  final _forms = <DeliveryFor, DeliveryDetails>{};
  DeliveryFor _chosen = DeliveryFor.gift;
  String _contact = MockData.contact;

  (Order?, DeliveryFor)? _checkpoint;

  @override
  Future<void> beginDemo() async => _checkpoint = (_order, _chosen);

  @override
  Future<void> endDemo() async {
    final c = _checkpoint;
    if (c == null) return;
    _order = c.$1;
    _chosen = c.$2;
    _checkpoint = null;
  }

  Future<void> _latency() async {
    // A zero-length delay never fires under fake async.
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  @override
  bool get binderyPhotos => true;

  @override
  Future<Order?> activeOrder() async {
    await _latency();
    return _order;
  }

  @override
  Future<Order> confirm(String orderId) async {
    await _latency();
    return switch (_order) {
      final o? when o.id == orderId => o,
      _ => throw const PaymentFailed('We haven’t received this payment yet.'),
    };
  }

  @override
  Future<DeliveryDetails> delivery(DeliveryFor forWhom) async {
    await _latency();
    return _forms[forWhom] ?? MockData.delivery(forWhom);
  }

  @override
  Future<void> saveDelivery(DeliveryDetails details) async {
    _forms[details.forWhom] = details;
    _chosen = details.forWhom;
  }

  @override
  Future<DeliveryDetails> chosenDelivery() => delivery(_chosen);

  @override
  Future<String> contact() async => _contact;

  @override
  Future<void> saveContact(String contact) async => _contact = contact;

  @override
  Future<Order> place({
    required Book book,
    required DeliveryDetails delivery,
    required PayMethod method,
    required String email,
    required int total,
  }) async {
    await _latency();
    final now = _clock();
    final order = Order(
      id: 'order-${now.microsecondsSinceEpoch}',
      bookId: book.id,
      edition: (_order?.edition ?? 0) + 1,
      stage: OrderStage.printing,
      arrival: DateTime(now.year, now.month, now.day + 5),
      placedAt: now,
      deliverTo: delivery.isGift
          ? 'Gift to ${delivery.name}, ${delivery.area}'
          : 'To you, ${delivery.area}',
      recipient: delivery.name,
      isGift: delivery.isGift,
      total: total,
      delivery: delivery,
    );
    _order = order;
    return order;
  }

  @override
  Future<Order> changeAddress(Order order, DeliveryDetails to) async {
    await _latency();
    final current = _order?.id == order.id ? _order! : order;
    if (!current.addressOpen) {
      throw const AddressLocked(
        'Your book is already on its way. Message us and we’ll help.',
      );
    }
    final was = current.delivery ?? to;
    final changed = current.withDelivery(
      was.copyWith(
        name: to.name.trim(),
        phone: to.phone.trim(),
        address: to.address.trim(),
        city: to.city.trim(),
      ),
    );
    if (_order?.id == order.id) _order = changed;
    return changed;
  }
}
