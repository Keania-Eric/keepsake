import 'package:flutter/foundation.dart';

/// The signed-in account (I7–I9). No passwords: phone, email or
/// Apple/Google.
@immutable
class User {
  const User({required this.name, required this.contact});

  /// Null after a phone or email sign-up until checkout supplies it.
  final String? name;

  /// "+234 812 000 1122" or an email.
  final String contact;

  bool get isEmail => contact.contains('@');

  /// The name, or the contact while there is none.
  String get displayName => name ?? contact;

  /// "TA"; from the contact while there is no name: an email's first letter,
  /// or a phone's last two digits.
  String get initials {
    final n = name;
    if (n != null && n.trim().isNotEmpty) {
      return n
          .split(' ')
          .where((w) => w.isNotEmpty)
          .take(2)
          .map((w) => w[0].toUpperCase())
          .join();
    }
    if (isEmail) return contact[0].toUpperCase();
    final digits = contact.replaceAll(RegExp(r'\D'), '');
    return digits.length < 2 ? digits : digits.substring(digits.length - 2);
  }
}

enum SignInProvider {
  apple('Apple'),
  google('Google');

  const SignInProvider(this.label);
  final String label;
}
