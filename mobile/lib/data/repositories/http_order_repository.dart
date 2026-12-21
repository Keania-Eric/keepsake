import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/order_json.dart';
import '../models/book.dart';
import '../models/checkout.dart';
import '../models/order.dart';
import '../payments/payment_sheet.dart';
import 'order_repository.dart';

/// Orders through the API (openapi/paths/orders.yaml) and Paystack: the
/// server starts the payment, [PaymentSheet] takes it, the server confirms
/// it. The delivery forms and receipt email stay on the device until Pay;
/// the tour runs on an in-memory mock.
class HttpOrderRepository implements OrderRepository {
  HttpOrderRepository({
    required this._api,
    required this._token,
    required this._sheet,
    this._clock,
    this.poll = const Duration(seconds: 3),
  });

  final ApiClient _api;
  final Future<String?> Function() _token;
  final PaymentSheet _sheet;
  final DateTime Function()? _clock;

  /// Between confirmation tries while a payment settles.
  @visibleForTesting
  final Duration poll;

  /// The delivery forms as left on this device. They start blank: a real
  /// customer never sees the tour's demo names and addresses.
  final _forms = <DeliveryFor, DeliveryDetails>{};
  DeliveryFor _chosen = DeliveryFor.me;
  MockOrderRepository? _demo;

  /// A sheet or page reports success: a transfer may still need a moment.
  static const _settling = 20;

  @override
  Future<Order> changeAddress(Order order, DeliveryDetails to) async {
    if (_demo case final d?) return d.changeAddress(order, to);
    try {
      final json = await _api.put(
        'orders/${order.id}/delivery',
        body: OrderJson.address(to),
        token: await _token(),
      );
      if (json == null) throw const ApiException(0, ApiClient.offline);
      return OrderJson.order(json);
    } on ApiException catch (e) {
      if (e.status == 409) throw AddressLocked(e.message);
      rethrow;
    }
  }

  @override
  bool get binderyPhotos => _demo?.binderyPhotos ?? false;

  @override
  Future<Order?> activeOrder() async {
    if (_demo case final d?) return d.activeOrder();
    final json = await _api.get('orders/active', token: await _token());
    return json == null ? null : OrderJson.order(json);
  }

  @override
  Future<DeliveryDetails> delivery(DeliveryFor forWhom) async =>
      await _demo?.delivery(forWhom) ??
      _forms[forWhom] ??
      DeliveryDetails.blank(forWhom);

  @override
  Future<void> saveDelivery(DeliveryDetails details) async {
    if (_demo case final d?) return d.saveDelivery(details);
    _forms[details.forWhom] = details;
    _chosen = details.forWhom;
  }

  @override
  Future<DeliveryDetails> chosenDelivery() async =>
      await _demo?.chosenDelivery() ?? await delivery(_chosen);

  @override
  Future<String> contact() async => _demo != null ? _demo!.contact() : _email;
  String _email = '';

  @override
  Future<void> saveContact(String contact) async {
    if (_demo case final d?) return d.saveContact(contact);
    _email = contact;
  }

  @override
  Future<Order> place({
    required Book book,
    required DeliveryDetails delivery,
    required PayMethod method,
    required String email,
    required int total,
  }) async {
    if (_demo case final d?) {
      return d.place(
        book: book,
        delivery: delivery,
        method: method,
        email: email,
        total: total,
      );
    }
    final token = await _token();
    final pending = await _failing(
      () => _api.post(
        'orders',
        body: {
          'book_id': book.id,
          'delivery': OrderJson.delivery(delivery),
          'email': email.trim(),
          'method': OrderJson.method(method),
          'expected_total': total,
          'return_url': ?_sheet.returnUrl,
        },
        token: token,
      ),
    );
    final id = pending?['id'] as String? ?? '';
    final payment = (pending?['payment'] as Map?)?.cast<String, dynamic>();
    if (id.isEmpty || payment == null) throw const PaymentFailed(_tryAgain);

    final sheet = await _sheet.open(
      orderId: id,
      accessCode: payment['access_code'] as String,
      checkoutUrl: payment['authorization_url'] as String,
    );
    return switch (sheet.outcome) {
      SheetOutcome.cancelled => throw const PaymentCancelled(),
      SheetOutcome.failed => throw PaymentFailed(
        sheet.message.isEmpty ? _tryAgain : sheet.message,
      ),
      SheetOutcome.paid => _confirm(id, token),
    };
  }

  @override
  Future<Order> confirm(String orderId) async {
    if (_demo case final d?) return d.confirm(orderId);
    return _confirm(orderId, await _token());
  }

  /// Asks the server until Paystack confirms the payment (409 until then).
  Future<Order> _confirm(String id, String? token) async {
    for (var i = 1; ; i++) {
      try {
        final json = await _api.post('orders/$id/confirmations', token: token);
        if (json == null) throw const PaymentFailed(_tryAgain);
        return OrderJson.order(json);
      } on ApiException catch (e) {
        final settling = e.status == 409 || e.status == 503 || e.isOffline;
        if (!settling || i >= _settling) throw PaymentFailed(e.message);
      }
      await Future<void>.delayed(poll);
    }
  }

  Future<T> _failing<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (e) {
      if (e.status == 409 && e.body?['code'] == 'price_changed') {
        throw PriceChanged(total: e.body?['total'] as int, message: e.message);
      }
      throw PaymentFailed(e.message);
    }
  }

  @override
  Future<void> beginDemo() async => _demo = MockOrderRepository(clock: _clock);

  @override
  Future<void> endDemo() async => _demo = null;

  static const _tryAgain = 'The payment didn’t go through. Try again.';
}
