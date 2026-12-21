import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:keepsake/core/theme/app_cover.dart';
import 'package:keepsake/data/api/api_client.dart';
import 'package:keepsake/data/api/order_json.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/checkout.dart';
import 'package:keepsake/data/models/order.dart';
import 'package:keepsake/data/payments/payment_sheet.dart';
import 'package:keepsake/data/repositories/http_order_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/order_repository.dart';

const _orderId = '01a29800-0000-7000-8000-0000000000a1';
const _book = Book(
  id: '01a2975f-b4cf-756b-a8bc-7c7da20ff04c',
  title: 'x',
  status: BookStatus.draft,
  coverShade: AppCover.linenInk,
  spine: SpineDesign(
    board: AppCover.linenInk,
    ink: AppCover.linenInk,
    width: 30,
    height: 142,
  ),
);

const _paid = {
  'id': _orderId,
  'book_id': '01a2975f-b4cf-756b-a8bc-7c7da20ff04c',
  'edition': 1,
  'stage': 'printing',
  'arrival': '2026-12-26',
  'placed_at': '2026-12-21T10:24:00Z',
  'deliver_to': 'Gift to Tolu Adeyemi, Ikoyi',
  'recipient': 'Tolu Adeyemi',
  'is_gift': true,
  'total': 48500,
  'delivery': {
    'for': 'gift',
    'name': 'Tolu Adeyemi',
    'phone': '+2348120001122',
    'address': '14 Bourdillon Rd, Ikoyi',
    'city': 'Lagos, Lagos State',
    'note': 'Happy birthday!',
    'hide_price': true,
  },
};

http.Response _json(Object? body, [int status = 200]) => http.Response(
  body == null ? '' : jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

class _Sheet implements PaymentSheet {
  _Sheet(this.result, {this.returnUrl});

  SheetResult result;
  @override
  final String? returnUrl;
  final opened = <(String, String, String)>[];

  @override
  Future<SheetResult> open({
    required String orderId,
    required String accessCode,
    required String checkoutUrl,
  }) async {
    opened.add((orderId, accessCode, checkoutUrl));
    return result;
  }
}

void main() {
  late List<http.Request> requests;
  late _Sheet sheet;
  // How many confirmations answer 409 before the payment shows as paid.
  late int settling;

  HttpOrderRepository repo({
    SheetResult? result,
    int confirmStatus = 200,
    String? returnUrl,
  }) {
    requests = [];
    sheet = _Sheet(
      result ?? const SheetResult(SheetOutcome.paid),
      returnUrl: returnUrl,
    );
    return HttpOrderRepository(
      api: ApiClient(
        baseUrl: 'http://api.test/v1',
        client: MockClient((r) async {
          requests.add(r);
          return switch (r.url.path) {
            '/v1/orders' => _json({
              'id': _orderId,
              'total': 48500,
              'payment': {
                'access_code': 'acc_1',
                'authorization_url': 'https://checkout.paystack.com/acc_1',
                'reference': 'ks-$_orderId',
              },
            }, 201),
            '/v1/orders/active' => _json(null, 204),
            _ when settling-- > 0 => _json({
              'message': 'We haven’t received this payment yet.',
            }, 409),
            _ => _json(
              confirmStatus == 200 ? _paid : {'message': 'Nope.'},
              confirmStatus,
            ),
          };
        }),
      ),
      token: () async => 'kp_token',
      sheet: sheet,
      poll: Duration.zero,
    );
  }

  Future<Order> place(HttpOrderRepository r) => r.place(
    book: _book,
    delivery: MockData.delivery(DeliveryFor.gift),
    method: PayMethod.bankTransfer,
    email: ' dami@example.com ',
    total: 48500,
  );

  setUp(() => settling = 0);

  test('a real customer starts with empty delivery forms', () async {
    final r = repo();
    final me = await r.chosenDelivery();
    expect(me.forWhom, DeliveryFor.me);
    expect(me.complete, isFalse);
    expect(me.name, isEmpty);
    final gift = await r.delivery(DeliveryFor.gift);
    expect([gift.name, gift.address, gift.note], everyElement(isEmpty));
    expect(gift.hidePrice, isTrue);

    final filled = const DeliveryDetails.blank(DeliveryFor.gift)
        .copyWith(name: 'Kemi');
    await r.saveDelivery(filled);
    expect((await r.chosenDelivery()).name, 'Kemi');
  });

  test('real orders have no bindery photo to show', () {
    expect(repo().binderyPhotos, isFalse);
  });

  test('Pay starts the order, opens the sheet, then confirms it', () async {
    final r = repo();
    final order = await place(r);

    final start = requests.first;
    expect(start.url.path, '/v1/orders');
    expect(start.headers['authorization'], 'Bearer kp_token');
    final body = jsonDecode(start.body) as Map<String, dynamic>;
    expect(body['book_id'], _book.id);
    expect(body['email'], 'dami@example.com');
    expect(body['method'], 'bank_transfer');
    expect(body['expected_total'], 48500);
    expect((body['delivery'] as Map)['for'], 'gift');
    expect(body.containsKey('return_url'), isFalse);
    expect(sheet.opened, [
      (_orderId, 'acc_1', 'https://checkout.paystack.com/acc_1'),
    ]);
    expect(requests.last.url.path, '/v1/orders/$_orderId/confirmations');
    expect(order.edition, 1);
    expect(order.stage, OrderStage.printing);
    expect(order.arrival, DateTime(2026, 12, 26));
    expect(order.total, 48500);
    expect(order.deliverTo, 'Gift to Tolu Adeyemi, Ikoyi');
  });

  test('a transfer still settling is asked about again', () async {
    settling = 3;
    final order = await place(repo());
    expect(order.id, _orderId);
    expect(
      requests.where((q) => q.url.path.endsWith('/confirmations')),
      hasLength(4),
    );
  });

  test('a payment that never arrives fails with the server’s words', () async {
    settling = 1000;
    await expectLater(
      place(repo()),
      throwsA(
        isA<PaymentFailed>().having(
          (e) => e.message,
          'message',
          'We haven’t received this payment yet.',
        ),
      ),
    );
  });

  test('the web build tells Paystack where to send the buyer back', () async {
    await place(repo(returnUrl: 'http://localhost:8081/'));
    final body = jsonDecode(requests.first.body) as Map<String, dynamic>;
    expect(body['return_url'], 'http://localhost:8081/');
  });

  test('back from Paystack, the order is confirmed by id', () async {
    settling = 2;
    final order = await repo().confirm(_orderId);
    expect(order.edition, 1);
    expect(requests.map((q) => q.url.path).toSet(), {
      '/v1/orders/$_orderId/confirmations',
    });
    expect(requests, hasLength(3));
  });

  test('closing the sheet cancels without confirming', () async {
    await expectLater(
      place(repo(result: const SheetResult(SheetOutcome.cancelled))),
      throwsA(isA<PaymentCancelled>()),
    );
    expect(
      requests.where((q) => q.url.path.endsWith('/confirmations')),
      isEmpty,
    );
  });

  test('a declined payment says why', () async {
    await expectLater(
      place(repo(result: const SheetResult(SheetOutcome.failed, 'Declined'))),
      throwsA(isA<PaymentFailed>().having((e) => e.message, 'm', 'Declined')),
    );
  });

  test('no active order is null', () async {
    expect(await repo().activeOrder(), isNull);
  });

  test('the tour never reaches the server', () async {
    final r = repo();
    await r.beginDemo();
    await place(r);
    await r.activeOrder();
    await r.endDemo();
    expect(requests, isEmpty);
    expect(sheet.opened, isEmpty);
  });

  test('prices changed since the buyer looked: nothing is charged', () async {
    final opened = _Sheet(const SheetResult(SheetOutcome.paid));
    final r = HttpOrderRepository(
      api: ApiClient(
        baseUrl: 'http://api.test/v1',
        client: MockClient(
          (_) async => _json({
            'message': 'Our prices changed. Your total is now ₦54,000.',
            'code': 'price_changed',
            'total': 54000,
          }, 409),
        ),
      ),
      token: () async => 'kp_token',
      sheet: opened,
    );

    await expectLater(
      place(r),
      throwsA(
        isA<PriceChanged>()
            .having((e) => e.total, 'total', 54000)
            .having((e) => e.message, 'message', contains('₦54,000')),
      ),
    );
    expect(opened.opened, isEmpty);
  });

  test('another conflict is still a failed payment', () async {
    final r = HttpOrderRepository(
      api: ApiClient(
        baseUrl: 'http://api.test/v1',
        client: MockClient(
          (_) async =>
              _json({'message': 'Some photos are still uploading.'}, 409),
        ),
      ),
      token: () async => 'kp_token',
      sheet: _Sheet(const SheetResult(SheetOutcome.paid)),
    );

    await expectLater(place(r), throwsA(isA<PaymentFailed>()));
  });

  group('changeAddress', () {
    late http.Request sent;
    HttpOrderRepository answering(http.Response Function() answer) =>
        HttpOrderRepository(
          api: ApiClient(
            baseUrl: 'http://api.test/v1',
            client: MockClient((r) async {
              sent = r;
              return answer();
            }),
          ),
          token: () async => 'kp_token',
          sheet: _Sheet(const SheetResult(SheetOutcome.paid)),
        );
    final order = OrderJson.order(_paid);
    final to = order.delivery!.copyWith(address: ' 3 Glover Rd, Ikoyi ');

    test('sends the new address and reads the order back', () async {
      final r = answering(
        () => _json({
          ..._paid,
          'deliver_to': 'Gift to Tolu Adeyemi, Ikoyi',
          'delivery': {
            ...(_paid['delivery']! as Map<String, dynamic>),
            'address': '3 Glover Rd, Ikoyi',
          },
        }),
      );
      final changed = await r.changeAddress(order, to);

      expect(sent.method, 'PUT');
      expect(sent.url.path, '/v1/orders/$_orderId/delivery');
      expect(jsonDecode(sent.body), {
        'name': 'Tolu Adeyemi',
        'phone': '+2348120001122',
        'address': '3 Glover Rd, Ikoyi',
        'city': 'Lagos, Lagos State',
      });
      expect(changed.delivery?.address, '3 Glover Rd, Ikoyi');
      expect(changed.delivery?.note, 'Happy birthday!');
    });

    test('once it has shipped, says so', () async {
      final r = answering(
        () => _json({'message': 'Your book is already on its way.'}, 409),
      );
      await expectLater(
        r.changeAddress(order, to),
        throwsA(
          isA<AddressLocked>().having(
            (e) => e.message,
            'message',
            'Your book is already on its way.',
          ),
        ),
      );
    });
  });
}
