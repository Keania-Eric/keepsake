import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/order_json.dart';
import '../local/device_store.dart';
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
    DeviceStore? device,
    this._clock,
    this.poll = const Duration(seconds: 3),
  }) : _device = device ?? MemoryDeviceStore();

  final ApiClient _api;
  final Future<String?> Function() _token;
  final PaymentSheet _sheet;
  final DateTime Function()? _clock;

  /// Keeps the forms and receipt email through a restart, e.g. when
  /// Android closes the app while the buyer approves a payment elsewhere.
  final DeviceStore _device;
  static const _checkoutKey = 'checkout';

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
  Future<DeliveryDetails> delivery(DeliveryFor forWhom) async {
    if (_demo case final d?) return d.delivery(forWhom);
    await _restore();
    return _forms[forWhom] ?? DeliveryDetails.blank(forWhom);
  }

  @override
  Future<void> saveDelivery(DeliveryDetails details) async {
    if (_demo case final d?) return d.saveDelivery(details);
    await _restore();
    _forms[details.forWhom] = details;
    _chosen = details.forWhom;
    await _persist();
  }

  @override
  Future<DeliveryDetails> chosenDelivery() async {
    if (_demo case final d?) return d.chosenDelivery();
    await _restore();
    return delivery(_chosen);
  }

  @override
  Future<String> contact() async {
    if (_demo case final d?) return d.contact();
    await _restore();
    return _email;
  }

  String _email = '';

  @override
  Future<void> saveContact(String contact) async {
    if (_demo case final d?) return d.saveContact(contact);
    await _restore();
    _email = contact;
    await _persist();
  }

  Future<void>? _restored;
  String? _owner;

  /// Loads checkout's last answers once per account: this phone's, else the
  /// server's from past orders (openapi checkoutDetails), so a returning
  /// buyer doesn't type them again.
  Future<void> _restore() async {
    final token = await _token();
    if (token != _owner) {
      // Another account on this phone: never show the last one's details.
      _owner = token;
      _forms.clear();
      _chosen = DeliveryFor.me;
      _email = '';
      _restored = null;
    }
    return _restored ??= () async {
      if (await _restoreFromDevice()) return;
      await _restoreFromServer(token);
    }();
  }

  Future<bool> _restoreFromDevice() async {
    try {
      final raw = await _device.read(_checkoutKey);
      if (raw == null) return false;
      if (jsonDecode(raw) case {
        'forms': final List<dynamic> forms,
        'chosen': final String chosen,
        'email': final String email,
      }) {
        for (final f in forms.cast<Map<String, dynamic>>()) {
          final d = OrderJson.details(f);
          _forms[d.forWhom] = d;
        }
        _chosen = DeliveryFor.values.byName(chosen);
        _email = email;
        return true;
      }
    } on Object {
      // Unreadable, or storage unavailable.
    }
    return false;
  }

  Future<void> _restoreFromServer(String? token) async {
    if (token == null) return;
    try {
      final json = await _api.get('checkout-details', token: token);
      if (json == null) return;
      for (final key in ['me', 'gift']) {
        if (json[key] case final Map<String, dynamic> d) {
          final details = OrderJson.details(d);
          _forms[details.forWhom] = details;
        }
      }
      // "For me" stays chosen unless the last order was only ever a gift.
      if (_forms[DeliveryFor.me] == null && _forms[DeliveryFor.gift] != null) {
        _chosen = DeliveryFor.gift;
      }
      if (json['email'] case final String email) _email = email;
    } on Object {
      // Offline: the forms start blank.
    }
  }

  Future<void> _persist() async {
    try {
      await _device.write(
        _checkoutKey,
        jsonEncode({
          'forms': [for (final d in _forms.values) OrderJson.delivery(d)],
          'chosen': _chosen.name,
          'email': _email,
        }),
      );
    } on Object catch (e) {
      // Checkout still works; only a restart would lose the forms.
      debugPrint('Could not keep the checkout forms: $e');
    }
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
