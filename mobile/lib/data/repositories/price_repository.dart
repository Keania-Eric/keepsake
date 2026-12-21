import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/price_json.dart';
import '../models/price_list.dart';

abstract interface class PriceRepository {
  /// The last list read, or the launch prices before any.
  PriceList get latest;

  /// Reads the list in force. Offline, keeps [latest]: Pay checks the total
  /// with the server anyway.
  Future<PriceList> refresh();
}

class MockPriceRepository implements PriceRepository {
  MockPriceRepository([this.latest = PriceList.launch]);

  @override
  PriceList latest;

  @override
  Future<PriceList> refresh() async => latest;
}

/// Prices from the API (openapi/paths/prices.yaml). Public: no token.
class HttpPriceRepository implements PriceRepository {
  HttpPriceRepository(this._api);

  final ApiClient _api;

  @override
  PriceList latest = PriceList.launch;

  @override
  Future<PriceList> refresh() async {
    try {
      if (await _api.get('prices') case final json?) {
        latest = PriceJson.prices(json);
      }
    } on ApiException catch (e) {
      debugPrint('Prices not refreshed: $e');
    }
    return latest;
  }
}
