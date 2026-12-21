import '../models/user.dart';
import 'mock_data.dart';

/// A sign-in step failed. [message] is written for people (shown in I4).
class AuthFailure implements Exception {
  const AuthFailure(this.message) : cancelled = false;

  /// The person closed the Apple/Google sheet: no message to show.
  const AuthFailure.cancelled() : message = '', cancelled = true;

  final String message;
  final bool cancelled;

  @override
  String toString() => 'AuthFailure($message)';
}

/// Sign-in and sign-up in one passwordless flow (I1–I9). Failures throw
/// [AuthFailure].
abstract interface class AuthRepository {
  Future<User?> currentUser();

  /// Texts or emails a 6-digit code to [to].
  Future<void> sendCode(String to);

  /// Checks [code] for [to] and signs in.
  Future<User> verify({required String to, required String code});

  Future<User> connect(SignInProvider provider);

  /// Names the signed-in account (from the first "For me" checkout).
  Future<User> updateName(String name);

  Future<void> signOut();
}

/// In-memory auth: any 6 digits pass (I4: "Any 6 digits in the prototype").
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.user, this.delay = Duration.zero});

  User? user;
  final Duration delay;

  Future<void> _latency() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  @override
  Future<User?> currentUser() async => user;

  @override
  Future<void> sendCode(String to) => _latency();

  @override
  Future<User> verify({required String to, required String code}) async {
    await _latency();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw const AuthFailure('That code didn’t match.');
    }
    return user = MockData.account(contact: to.contains('@') ? null : to);
  }

  @override
  Future<User> connect(SignInProvider provider) async {
    await _latency();
    return user = MockData.account();
  }

  @override
  Future<User> updateName(String name) async {
    await _latency();
    final u = user;
    if (u == null) throw const AuthFailure('You’re signed out.');
    return user = User(name: name.trim(), contact: u.contact);
  }

  @override
  Future<void> signOut() async {
    await _latency();
    user = null;
  }
}
