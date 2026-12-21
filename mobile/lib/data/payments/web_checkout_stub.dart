/// Only the web build leaves for Paystack's checkout page.
void leaveForCheckout(String orderId, String url) =>
    throw UnsupportedError('Paystack checkout pages open on the web only');

/// Nothing to resume outside the browser.
void resumeCheckout() {}
