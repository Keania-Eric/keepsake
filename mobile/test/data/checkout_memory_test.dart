import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:keepsake/data/api/api_client.dart';
import 'package:keepsake/data/local/device_store.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/payments/payment_sheet.dart';
import 'package:keepsake/data/repositories/http_order_repository.dart';

class _NoSheet implements PaymentSheet {
  @override
  String? get returnUrl => null;

  @override
  Future<SheetResult> open({
    required String orderId,
    required String accessCode,
    required String checkoutUrl,
  }) async => const SheetResult(SheetOutcome.cancelled);
}

HttpOrderRepository _repo(
  DeviceStore device, {
  Map<String, dynamic>? server,
  Future<String?> Function()? token,
  List<String>? asked,
}) => HttpOrderRepository(
  api: ApiClient(
    baseUrl: 'http://api.test/v1',
    client: MockClient((r) async {
      asked?.add(r.url.path);
      return server != null && r.url.path == '/v1/checkout-details'
          ? http.Response(
              jsonEncode(server),
              200,
              headers: {'content-type': 'application/json'},
            )
          : http.Response('', 500);
    }),
  ),
  token: token ?? () async => 'kp_token',
  sheet: _NoSheet(),
  device: device,
);

const _lastOrders = {
  'me': {
    'for': 'me',
    'name': 'Dami Okafor',
    'phone': '+2348030001122',
    'address': '3 Admiralty Way, Lekki Phase 1',
    'city': 'Lagos, Lagos State',
    'note': '',
    'hide_price': false,
  },
  'gift': null,
  'email': 'dami@example.com',
};

const _gift = DeliveryDetails(
  forWhom: DeliveryFor.gift,
  name: 'Tolu Adeyemi',
  phone: '+234 803 555 0142',
  address: '14 Bourdillon Road, Ikoyi',
  city: 'Lagos, Lagos State',
  note: 'Happy birthday',
);

void main() {
  test('the forms and receipt email survive the app restarting', () async {
    final device = MemoryDeviceStore();
    final before = _repo(device);
    await before.saveDelivery(_gift);
    await before.saveContact('dami@example.com');

    final after = _repo(device); // a fresh launch, same phone
    final kept = await after.chosenDelivery();
    expect(kept.forWhom, DeliveryFor.gift);
    expect(kept.name, _gift.name);
    expect(kept.address, _gift.address);
    expect(kept.note, _gift.note);
    expect(kept.hidePrice, isFalse);
    expect(await after.contact(), 'dami@example.com');
    expect(
      (await after.delivery(DeliveryFor.me)).complete,
      isFalse,
      reason: 'the other form stays blank',
    );
  });

  test('an unreadable saved form starts blank', () async {
    final device = MemoryDeviceStore()..values['checkout'] = '{not json';
    final r = _repo(device);
    expect((await r.chosenDelivery()).forWhom, DeliveryFor.me);
    expect(await r.contact(), '');
  });

  test('a new phone fills checkout from past orders', () async {
    final r = _repo(MemoryDeviceStore(), server: _lastOrders);
    final me = await r.chosenDelivery();
    expect(me.forWhom, DeliveryFor.me);
    expect(me.name, 'Dami Okafor');
    expect(me.address, '3 Admiralty Way, Lekki Phase 1');
    expect(await r.contact(), 'dami@example.com');
    expect((await r.delivery(DeliveryFor.gift)).complete, isFalse);
  });

  test("this phone's details win, without asking the server", () async {
    final device = MemoryDeviceStore();
    await _repo(device).saveDelivery(_gift);
    final asked = <String>[];
    final r = _repo(device, server: _lastOrders, asked: asked);
    expect((await r.chosenDelivery()).name, _gift.name);
    expect(asked, isEmpty);
  });

  test("another account on the phone never sees the last one's", () async {
    var token = 'kp_dami';
    final server = Map<String, dynamic>.of(_lastOrders);
    final device = MemoryDeviceStore();
    final r = _repo(device, server: server, token: () async => token);
    expect((await r.chosenDelivery()).name, 'Dami Okafor');

    // Signing out clears the phone; Tolu has no orders yet.
    await device.clear();
    server.addAll({'me': null, 'gift': null, 'email': null});
    token = 'kp_tolu';
    expect((await r.chosenDelivery()).complete, isFalse);
    expect(await r.contact(), '');
  });
}
