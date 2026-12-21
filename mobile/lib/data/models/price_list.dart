import 'package:flutter/foundation.dart';

/// What books and delivery cost, in naira (openapi PriceList). Staff change
/// it in the admin; the server prices every order from it.
@immutable
class PriceList {
  const PriceList({
    required this.softcover,
    required this.hardcover,
    required this.includedPages,
    required this.extraPair,
    required this.lagosDelivery,
    required this.lagosTime,
    required this.elsewhereDelivery,
    required this.elsewhereTime,
    required this.nairaPerUsd,
  });

  /// The launch prices (Figma 08, 10, 12; 13a's ₦48,500 ≈ $31.40), shown
  /// until the server's list arrives.
  static const launch = PriceList(
    softcover: 28500,
    hardcover: 45000,
    includedPages: 32,
    extraPair: 1500,
    lagosDelivery: 3500,
    lagosTime: '2–3 days',
    elsewhereDelivery: 5000,
    elsewhereTime: '3–5 days',
    nairaPerUsd: 1544.59,
  );

  final int softcover;
  final int hardcover;
  final int includedPages;

  /// Each started pair of pages beyond [includedPages].
  final int extraPair;
  final int lagosDelivery;

  /// "2–3 days".
  final String lagosTime;
  final int elsewhereDelivery;
  final String elsewhereTime;

  /// Only for 13a's estimate; every charge is in naira.
  final double nairaPerUsd;

  @override
  bool operator ==(Object other) =>
      other is PriceList &&
      other.softcover == softcover &&
      other.hardcover == hardcover &&
      other.includedPages == includedPages &&
      other.extraPair == extraPair &&
      other.lagosDelivery == lagosDelivery &&
      other.lagosTime == lagosTime &&
      other.elsewhereDelivery == elsewhereDelivery &&
      other.elsewhereTime == elsewhereTime &&
      other.nairaPerUsd == nairaPerUsd;

  @override
  int get hashCode => Object.hash(
    softcover,
    hardcover,
    includedPages,
    extraPair,
    lagosDelivery,
    lagosTime,
    elsewhereDelivery,
    elsewhereTime,
    nairaPerUsd,
  );
}
