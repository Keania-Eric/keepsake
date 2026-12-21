import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/support_json.dart';
import '../models/support.dart';

/// The Help sheet (15b): how to reach us, and "Report a problem".
abstract interface class SupportRepository {
  /// The last details read, or [SupportContact.unknown] before any.
  SupportContact get latest;

  /// Reads the details staff set. Offline, keeps [latest].
  Future<SupportContact> refresh();

  /// Sends a report to the support inbox, about [orderId] if given.
  Future<void> report({
    String? orderId,
    required ProblemReason reason,
    required String message,
  });
}

class MockSupportRepository implements SupportRepository {
  MockSupportRepository([this.latest = mockContact]);

  /// Figma 15b with numbers, so every row shows.
  static const mockContact = SupportContact(
    whatsapp: '+2348012345678',
    phone: '+2348012345678',
    hours: '8am–8pm, every day',
    replyTime: 'Usually replies in 5 minutes',
  );

  @override
  SupportContact latest;

  /// Reports sent, newest last.
  final reports = <(String?, ProblemReason, String)>[];

  @override
  Future<SupportContact> refresh() async => latest;

  @override
  Future<void> report({
    String? orderId,
    required ProblemReason reason,
    required String message,
  }) async => reports.add((orderId, reason, message.trim()));
}

/// Support through the API (openapi/paths/support.yaml).
class HttpSupportRepository implements SupportRepository {
  HttpSupportRepository({required this._api, required this._token});

  final ApiClient _api;
  final Future<String?> Function() _token;

  @override
  SupportContact latest = SupportContact.unknown;

  @override
  Future<SupportContact> refresh() async {
    try {
      if (await _api.get('support') case final json?) {
        latest = SupportJson.contact(json);
      }
    } on ApiException catch (e) {
      debugPrint('Support details not refreshed: $e');
    }
    return latest;
  }

  @override
  Future<void> report({
    String? orderId,
    required ProblemReason reason,
    required String message,
  }) async {
    await _api.post(
      'support/reports',
      body: {
        'order_id': ?orderId,
        'reason': reason.name,
        'message': message.trim(),
      },
      token: await _token(),
    );
  }
}
