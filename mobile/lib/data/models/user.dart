import 'package:flutter/foundation.dart';

/// The signed-in account (I7–I9). No passwords: phone, email or
/// Apple/Google.
@immutable
class User {
  const User({required this.name, required this.contact});

  final String name;

  /// "+234 812 000 1122" or an email.
  final String contact;

  /// "TA".
  String get initials => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
}

enum SignInProvider {
  apple('Apple'),
  google('Google');

  const SignInProvider(this.label);
  final String label;
}
