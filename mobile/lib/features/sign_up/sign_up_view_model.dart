import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';

enum SignUpStep { start, phone, email, code, connecting, done }

/// I1–I7 · One passwordless flow for sign-in and sign-up: phone or email
/// gets a 6-digit code; Apple and Google connect straight through.
class SignUpViewModel extends ChangeNotifier {
  SignUpViewModel({
    required this.auth,
    this.resendAfter = 30,
    this.checkHold = const Duration(milliseconds: 600),
    this.connectHold = const Duration(milliseconds: 1200),
  });

  final AuthRepository auth;

  /// Seconds before "Resend code" unlocks (I4).
  final int resendAfter;

  /// How long "Checking…" and "Connecting to …" stay up.
  /// **[ASSUMPTION]** The prototype gives no duration.
  final Duration checkHold;
  final Duration connectHold;

  static const phoneDigits = 10;
  static const codeLength = 6;
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  SignUpStep _step = SignUpStep.start;
  SignUpStep get step => _step;

  /// The entry step the code was sent from, for Back on I4.
  SignUpStep _via = SignUpStep.phone;

  String _phone = '';
  String _emailText = '';
  String _code = '';
  String get code => _code;

  bool _checking = false;
  bool get checking => _checking;

  SignInProvider? _provider;
  SignInProvider? get provider => _provider;

  int _resendIn = 0;
  int get resendIn => _resendIn;
  Timer? _timer;

  User? _user;
  User? get user => _user;

  bool _disposed = false;

  String get _phoneDigits => _phone.replaceAll(RegExp(r'\D'), '');
  bool get phoneReady => _phoneDigits.length == phoneDigits;
  bool get emailReady => _email.hasMatch(_emailText.trim());

  /// "+234 812 000 1122" or the email.
  String get sentTo {
    if (_via == SignUpStep.email) return _emailText.trim();
    final d = _phoneDigits;
    if (d.length != phoneDigits) return '+234 $d';
    return '+234 ${d.substring(0, 3)} ${d.substring(3, 6)} ${d.substring(6)}';
  }

  /// "0:29".
  String get resendLabel => '0:${_resendIn.toString().padLeft(2, '0')}';

  void _go(SignUpStep s) {
    _step = s;
    notifyListeners();
  }

  void usePhone() => _go(_via = SignUpStep.phone);
  void useEmail() => _go(_via = SignUpStep.email);

  void back() => _go(switch (_step) {
    SignUpStep.code => _via,
    _ => SignUpStep.start,
  });

  void setPhone(String v) {
    _phone = v;
    notifyListeners();
  }

  void setEmail(String v) {
    _emailText = v;
    notifyListeners();
  }

  Future<void> sendCode() async {
    if (_via == SignUpStep.phone ? !phoneReady : !emailReady) return;
    await auth.sendCode(sentTo);
    _code = '';
    _startResend();
    _go(SignUpStep.code);
  }

  Future<void> resend() async {
    if (_resendIn > 0) return;
    await auth.sendCode(sentTo);
    _startResend();
    notifyListeners();
  }

  void _startResend() {
    _timer?.cancel();
    _resendIn = resendAfter;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _resendIn = (_resendIn - 1).clamp(0, resendAfter);
      if (_resendIn == 0) t.cancel();
      notifyListeners();
    });
  }

  /// Six digits check straight away.
  Future<void> setCode(String v) async {
    if (_checking) return;
    _code = v.replaceAll(RegExp(r'\D'), '');
    if (_code.length > codeLength) _code = _code.substring(0, codeLength);
    notifyListeners();
    if (_code.length < codeLength) return;
    _checking = true;
    notifyListeners();
    await _hold(checkHold);
    _user = await auth.verify(to: sentTo, code: _code);
    _checking = false;
    _timer?.cancel();
    _go(SignUpStep.done);
  }

  Future<void> connect(SignInProvider p) async {
    _provider = p;
    _go(SignUpStep.connecting);
    await _hold(connectHold);
    _user = await auth.connect(p);
    _go(SignUpStep.done);
  }

  Future<void> _hold(Duration d) async {
    if (d > Duration.zero) await Future<void>.delayed(d);
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
