import 'package:flutter/foundation.dart';

/// Title and subtitle suggestions drawn from a draft's photo places and
/// dates (05).
@immutable
class NameIdeas {
  const NameIdeas({
    required this.title,
    required this.ideas,
    required this.subtitle,
  });

  /// The suggested title the field starts with.
  final String title;

  /// Alternative titles, offered as chips.
  final List<String> ideas;

  /// Place and year, e.g. "Lagos · 2026".
  final String subtitle;
}
