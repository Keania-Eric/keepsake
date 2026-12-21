import '../models/support.dart';

/// JSON ⇄ models for openapi/components/support.yaml.
abstract final class SupportJson {
  static SupportContact contact(Map<String, dynamic> j) => SupportContact(
    whatsapp: j['whatsapp'] as String,
    phone: j['phone'] as String,
    hours: j['hours'] as String,
    replyTime: j['reply_time'] as String,
  );
}
