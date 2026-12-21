import '../models/checkout.dart';
import '../models/order.dart';

/// JSON ⇄ models for openapi/components/orders.yaml.
abstract final class OrderJson {
  static Order order(Map<String, dynamic> j) => Order(
    id: j['id'] as String,
    bookId: j['book_id'] as String,
    edition: j['edition'] as int,
    stage: OrderStage.values.byName(j['stage'] as String),
    arrival: DateTime.parse(j['arrival'] as String),
    placedAt: DateTime.parse(j['placed_at'] as String).toLocal(),
    deliverTo: j['deliver_to'] as String,
    recipient: j['recipient'] as String,
    isGift: j['is_gift'] as bool,
    total: j['total'] as int,
  );

  static Map<String, dynamic> delivery(DeliveryDetails d) => {
    'for': d.forWhom.name,
    'name': d.name.trim(),
    'phone': d.phone.trim(),
    'address': d.address.trim(),
    'city': d.city.trim(),
    'note': d.note.trim(),
    'hide_price': d.hidePrice,
  };

  static String method(PayMethod m) => switch (m) {
    PayMethod.card => 'card',
    PayMethod.bankTransfer => 'bank_transfer',
    PayMethod.ussd => 'ussd',
  };
}
