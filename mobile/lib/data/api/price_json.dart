import '../models/price_list.dart';

/// openapi PriceList ↔ [PriceList].
abstract final class PriceJson {
  static PriceList prices(Map<String, dynamic> j) => PriceList(
    softcover: j['softcover'] as int,
    hardcover: j['hardcover'] as int,
    includedPages: j['included_pages'] as int,
    extraPair: j['extra_pair'] as int,
    lagosDelivery: j['lagos_delivery'] as int,
    lagosTime: j['lagos_time'] as String,
    elsewhereDelivery: j['elsewhere_delivery'] as int,
    elsewhereTime: j['elsewhere_time'] as String,
    nairaPerUsd: (j['naira_per_usd'] as num).toDouble(),
  );
}
