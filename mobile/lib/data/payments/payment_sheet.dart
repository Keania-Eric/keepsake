import 'dart:async';

import 'package:flutter/foundation.dart';

import 'paystack_payment_sheet.dart';
import 'web_checkout_stub.dart'
    if (dart.library.js_interop) 'web_checkout_web.dart';

enum SheetOutcome {
  /// Paystack's sheet reports the payment went through.
  paid,

  /// The buyer closed the sheet.
  cancelled,

  failed,
}

@immutable
class SheetResult {
  const SheetResult(this.outcome, [this.message = '']);

  final SheetOutcome outcome;
  final String message;
}

/// Where the buyer pays for a transaction the server started. The server
/// still confirms every payment itself.
abstract interface class PaymentSheet {
  /// Where Paystack's page sends the buyer back to, if this sheet leaves
  /// the app for it (placeOrder `return_url`).
  String? get returnUrl;

  Future<SheetResult> open({
    required String orderId,
    required String accessCode,
    required String checkoutUrl,
  });

  /// Paystack's sheet on iOS and Android; its checkout page in this tab on
  /// the web build, which the SDK doesn't support.
  factory PaymentSheet.forPlatform({required String publicKey}) =>
      kIsWeb ? const WebCheckout() : PaystackPaymentSheet(publicKey: publicKey);
}

/// Leaves for Paystack's hosted checkout page in this tab. Paystack sends
/// the buyer back to [returnUrl], where [resumeCheckout] opens 14 · Order
/// placed to confirm the payment; this app instance never hears back.
class WebCheckout implements PaymentSheet {
  const WebCheckout();

  @override
  String get returnUrl => '${Uri.base.origin}${Uri.base.path}';

  @override
  Future<SheetResult> open({
    required String orderId,
    required String accessCode,
    required String checkoutUrl,
  }) {
    leaveForCheckout(orderId, checkoutUrl);
    return Completer<SheetResult>().future;
  }
}

/// Picks up a buyer coming back from Paystack's page (web only).
void resumeWebCheckout() => resumeCheckout();
