import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:keepsake/data/api/api_client.dart';
import 'package:keepsake/data/models/price_list.dart';
import 'package:keepsake/data/repositories/price_repository.dart';

void main() {
  HttpPriceRepository repo(
    Future<http.Response> Function(http.Request) answer,
  ) => HttpPriceRepository(
    ApiClient(baseUrl: 'http://api.test/v1', client: MockClient(answer)),
  );

  test('reads the list in force, without a token', () async {
    late http.Request sent;
    final r = repo((req) async {
      sent = req;
      return http.Response(
        jsonEncode({
          'softcover': 30000,
          'hardcover': 50000,
          'included_pages': 32,
          'extra_pair': 2000,
          'lagos_delivery': 4000,
          'lagos_time': 'Next day',
          'elsewhere_delivery': 6000,
          'elsewhere_time': '4–6 days',
          'naira_per_usd': 1600.5,
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    expect(r.latest, PriceList.launch);
    final list = await r.refresh();

    expect(sent.url.path, '/v1/prices');
    expect(sent.headers.containsKey('authorization'), isFalse);
    expect(list.hardcover, 50000);
    expect(list.lagosTime, 'Next day');
    expect(list.nairaPerUsd, 1600.5);
    expect(r.latest, list);
  });

  test('offline, keeps the last list it read', () async {
    final r = repo((_) async => throw http.ClientException('offline'));

    expect(await r.refresh(), PriceList.launch);
  });
}
