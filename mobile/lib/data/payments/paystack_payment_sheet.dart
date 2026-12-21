import 'package:flutter/services.dart';
import 'package:paystack_flutter_sdk/paystack_flutter_sdk.dart';

import 'payment_sheet.dart';

/// Paystack's own payment sheet (paystack_flutter_sdk), limited by the
/// server to the method picked on 13.
class PaystackPaymentSheet implements PaymentSheet {
  PaystackPaymentSheet({required this._publicKey});

  final String _publicKey;
  final _paystack = Paystack();
  Future<bool>? _ready;

  @override
  String? get returnUrl => null;

  @override
  Future<SheetResult> open({
    required String orderId,
    required String accessCode,
    required String checkoutUrl,
  }) async {
    if (_publicKey.isEmpty) {
      return const SheetResult(
        SheetOutcome.failed,
        'Payments aren’t set up in this build.',
      );
    }
    try {
      if (!await (_ready ??= _paystack.initialize(_publicKey, false))) {
        _ready = null;
        return const SheetResult(SheetOutcome.failed, _tryAgain);
      }
      final r = await _paystack.launch(accessCode);
      return switch (r.status) {
        'success' => const SheetResult(SheetOutcome.paid),
        'cancelled' => const SheetResult(SheetOutcome.cancelled),
        _ => SheetResult(
          SheetOutcome.failed,
          r.message.isEmpty ? _tryAgain : r.message,
        ),
      };
    } on PlatformException catch (e) {
      _ready = null;
      return SheetResult(SheetOutcome.failed, e.message ?? _tryAgain);
    }
  }

  static const _tryAgain = 'The payment didn’t go through. Try again.';
}
