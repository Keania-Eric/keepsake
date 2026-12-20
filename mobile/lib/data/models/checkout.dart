import 'package:flutter/foundation.dart';

import 'book.dart';

/// Who the book ships to (12).
enum DeliveryFor { me, gift }

/// The delivery form (12 / 12a): one per [DeliveryFor], so switching keeps
/// what was typed.
@immutable
class DeliveryDetails {
  const DeliveryDetails({
    required this.forWhom,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    this.note = '',
    this.hidePrice = false,
  });

  final DeliveryFor forWhom;
  final String name;
  final String phone;
  final String address;

  /// "City, State", e.g. "Lagos, Lagos State".
  final String city;

  /// Gift note; empty for me.
  final String note;

  /// Leave the price off the packing slip (gift only).
  final bool hidePrice;

  bool get isGift => forWhom == DeliveryFor.gift;

  bool get complete =>
      [name, phone, address, city].every((v) => v.trim().isNotEmpty);

  /// Last part of [address]: "Ikoyi".
  String get area => address.split(',').last.trim();

  /// First part of [city]: "Lagos".
  String get town => city.split(',').first.trim();

  DeliveryDetails copyWith({
    String? name,
    String? phone,
    String? address,
    String? city,
    String? note,
    bool? hidePrice,
  }) => DeliveryDetails(
    forWhom: forWhom,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    city: city ?? this.city,
    note: note ?? this.note,
    hidePrice: hidePrice ?? this.hidePrice,
  );
}

/// How the order is paid (13).
enum PayMethod {
  card('Card', 'Visa, Mastercard, Verve'),
  bankTransfer('Bank transfer', 'Pay into a one-time account number'),
  ussd('USSD', '*737#, *901#, *894# and more');

  const PayMethod(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

/// The bill (12 totals, 13 headline). Amounts in naira.
@immutable
class Quote {
  const Quote({
    required this.bookLabel,
    required this.book,
    required this.deliveryLabel,
    required this.delivery,
  });

  /// Prices from 08 and 10; Lagos delivery from 12. **[ASSUMPTION]**
  /// elsewhere in Nigeria costs ₦5,000 and takes 3–5 days.
  factory Quote.of(Book b, DeliveryDetails d) {
    final base = switch (b.format) {
      BookFormat.hardcover => hardcover,
      BookFormat.softcover => softcover,
    };
    final extraPairs = ((b.pageCount - basePages) / 2).ceil().clamp(0, 99);
    final lagos = d.town.toLowerCase() == 'lagos';
    return Quote(
      bookLabel: '${formatName(b.format)} · ${b.pageCount} pages',
      book: base + extraPairs * pricePerPair,
      deliveryLabel: lagos
          ? 'Delivery · Lagos, 2–3 days'
          : 'Delivery · ${d.town.isEmpty ? 'Nigeria' : d.town}, 3–5 days',
      delivery: lagos ? lagosDelivery : nationalDelivery,
    );
  }

  static const softcover = 28500;
  static const hardcover = 45000;
  static const basePages = 32;
  static const pricePerPair = 1500;
  static const lagosDelivery = 3500;
  static const nationalDelivery = 5000;

  /// Naira per US dollar for 13a: Figma's ₦48,500 ≈ $31.40.
  static const nairaPerUsd = 48500 / 31.40;

  static String formatName(BookFormat f) => switch (f) {
    BookFormat.hardcover => 'Linen Hardcover',
    BookFormat.softcover => 'Everyday Softcover',
  };

  final String bookLabel;
  final int book;
  final String deliveryLabel;
  final int delivery;

  int get total => book + delivery;
  double get totalUsd => total / nairaPerUsd;
}
