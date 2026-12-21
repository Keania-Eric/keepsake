import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// The order being paid for, kept across the trip to Paystack's page.
const _paying = 'keepsake.paying';

JSObject _global(String name) => globalContext.getProperty<JSObject>(name.toJS);

/// Remembers [orderId] for this tab, then opens Paystack's page in it.
void leaveForCheckout(String orderId, String url) {
  _global('sessionStorage')
      .callMethod('setItem'.toJS, _paying.toJS, orderId.toJS);
  _global('location').callMethod('assign'.toJS, url.toJS);
}

/// Back from Paystack (it adds `?trxref=…&reference=…`): swaps that address
/// for 14 · Order placed, which confirms the payment. Runs before the router
/// reads the address.
void resumeCheckout() {
  if (!Uri.base.queryParameters.containsKey('reference')) return;
  try {
    _resume();
  } on Object {
    // Start as usual: Home shows the order once Paystack confirms it.
  }
}

void _resume() {
  final storage = _global('sessionStorage');
  final id = storage
      .callMethod<JSString?>('getItem'.toJS, _paying.toJS)
      ?.toDart;
  storage.callMethod('removeItem'.toJS, _paying.toJS);
  final to = id == null
      ? '#/home'
      : '#/placed?paying=${Uri.encodeQueryComponent(id)}';
  // callMethod drops every argument after a null one.
  _global('history').callMethodVarArgs('replaceState'.toJS, [
    null,
    ''.toJS,
    '${Uri.base.path}$to'.toJS,
  ]);
}
