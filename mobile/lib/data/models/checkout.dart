import 'package:flutter/foundation.dart';

import 'book.dart';
import 'price_list.dart';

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

  /// An empty form; a gift leaves the price off by default (12a).
  const DeliveryDetails.blank(this.forWhom)
    : name = '',
      phone = '',
      address = '',
      city = '',
      note = '',
      hidePrice = forWhom == DeliveryFor.gift;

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
    required this.nairaPerUsd,
  });

  /// [b] delivered to [d] at [p]: the format's price, each started pair of
  /// pages beyond the included ones, and Lagos or elsewhere delivery.
  factory Quote.of(Book b, DeliveryDetails d, PriceList p) {
    final lagos = d.town.toLowerCase() == 'lagos';
    return Quote(
      bookLabel: '${formatName(b.format)} · ${b.pageCount} pages',
      book: bookPrice(b.format, b.pageCount, p),
      deliveryLabel: lagos
          ? 'Delivery · Lagos, ${p.lagosTime}'
          : 'Delivery · ${d.town.isEmpty ? 'Nigeria' : d.town}, ${p.elsewhereTime}',
      delivery: lagos ? p.lagosDelivery : p.elsewhereDelivery,
      nairaPerUsd: p.nairaPerUsd,
    );
  }

  /// A book before delivery.
  static int bookPrice(BookFormat f, int pages, PriceList p) {
    final base = switch (f) {
      BookFormat.hardcover => p.hardcover,
      BookFormat.softcover => p.softcover,
    };
    final extraPairs = ((pages - p.includedPages) / 2).ceil().clamp(0, 99);
    return base + extraPairs * p.extraPair;
  }

  static String formatName(BookFormat f) => switch (f) {
    BookFormat.hardcover => 'Linen Hardcover',
    BookFormat.softcover => 'Everyday Softcover',
  };

  final String bookLabel;
  final int book;
  final String deliveryLabel;
  final int delivery;
  final double nairaPerUsd;

  int get total => book + delivery;
  double get totalUsd => total / nairaPerUsd;
}
