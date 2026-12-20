import 'package:flutter/foundation.dart';

/// Production stages in order; the tracker shows one bar per stage.
enum OrderStage {
  printing('Being printed'),
  binding('Being bound'),
  shipping('On its way'),
  delivered('Delivered');

  const OrderStage(this.label);
  final String label;

  /// Bars filled on the status card.
  int get stepsDone => index + 1;
}

@immutable
class Order {
  const Order({
    required this.id,
    required this.bookId,
    required this.edition,
    required this.stage,
    required this.arrival,
    this.recipient,
    this.isGift = false,
    this.total = 0,
    this.placedAt,
    this.deliverTo,
  });

  final String id;
  final String bookId;
  final int edition;
  final OrderStage stage;
  final DateTime arrival;

  /// Who it ships to; null on orders made before checkout existed.
  final String? recipient;
  final bool isGift;

  /// Naira paid.
  final int total;

  final DateTime? placedAt;

  /// Tracker line: "Gift to Tolu Adeyemi, Ikoyi".
  final String? deliverTo;

  /// Confirmed: placed time, or 10:24 AM five days before arrival.
  DateTime get confirmedAt =>
      placedAt ??
      DateTime(arrival.year, arrival.month, arrival.day - 5, 10, 24);

  /// Handed to the rider two days before arrival.
  DateTime get dispatchAt =>
      DateTime(arrival.year, arrival.month, arrival.day - 2);
}
