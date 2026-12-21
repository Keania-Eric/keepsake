import 'package:flutter/foundation.dart';

/// How customers reach Keepsake from the Help sheet (15b), set in the admin.
/// An empty number hides its row.
@immutable
class SupportContact {
  const SupportContact({
    required this.whatsapp,
    required this.phone,
    required this.hours,
    required this.replyTime,
  });

  /// "+2348012345678", or empty.
  final String whatsapp;
  final String phone;

  /// Under "Call us": "8am–8pm, every day".
  final String hours;

  /// Under "Chat on WhatsApp": "Usually replies in 5 minutes".
  final String replyTime;

  /// Before the server has answered: Figma 15b's lines, no numbers.
  static const unknown = SupportContact(
    whatsapp: '',
    phone: '',
    hours: '8am–8pm, every day',
    replyTime: 'Usually replies in 5 minutes',
  );

  @override
  bool operator ==(Object other) =>
      other is SupportContact &&
      other.whatsapp == whatsapp &&
      other.phone == phone &&
      other.hours == hours &&
      other.replyTime == replyTime;

  @override
  int get hashCode => Object.hash(whatsapp, phone, hours, replyTime);
}

/// What "Report a problem" is about (openapi ProblemReport.reason).
enum ProblemReason {
  book('My book'),
  delivery('Delivery'),
  payment('Payment'),
  other('Something else');

  const ProblemReason(this.label);
  final String label;
}
