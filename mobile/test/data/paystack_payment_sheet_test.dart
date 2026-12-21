import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/payments/payment_sheet.dart';
import 'package:keepsake/data/payments/paystack_payment_sheet.dart';

void main() {
  SheetResult result(String status, [String message = '']) =>
      PaystackPaymentSheet.sheetResultFor(status, message);

  test('a paid or cancelled sheet says so', () {
    expect(result('success').outcome, SheetOutcome.paid);
    expect(result('cancelled').outcome, SheetOutcome.cancelled);
  });

  test('closing the Android sheet with Back is a cancel, not a failure', () {
    final r = result('failed', 'Failed to retrieve a PaymentResult.');
    expect(r.outcome, SheetOutcome.cancelled);
  });

  test("a real failure keeps Paystack's message, or asks to try again", () {
    final declined = result('failed', 'Declined by your bank');
    expect(declined.outcome, SheetOutcome.failed);
    expect(declined.message, 'Declined by your bank');
    expect(
      result('failed').message,
      'The payment didn’t go through. Try again.',
    );
  });
}
