import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/user.dart';
import '../repositories/auth_repository.dart';

/// What `/auth/social/{provider}` needs from the provider's native sheet.
/// [nonce] is the raw value; Apple's token carries its SHA-256.
typedef SocialCredential = ({String idToken, String? nonce, String? name});

/// The native Apple/Google sign-in sheets. Throws [AuthFailure]
/// ([AuthFailure.cancelled] when the person closes the sheet).
abstract interface class SocialSignIn {
  Future<SocialCredential> signIn(SignInProvider provider);

  Future<void> signOut();
}

class NativeSocialSignIn implements SocialSignIn {
  NativeSocialSignIn({this.googleClientId, this.googleServerClientId});

  final String? googleClientId;
  final String? googleServerClientId;

  Future<void>? _googleReady;

  bool get _applePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  Future<SocialCredential> signIn(SignInProvider provider) =>
      switch (provider) {
        SignInProvider.apple => _apple(),
        SignInProvider.google => _google(),
      };

  Future<SocialCredential> _apple() async {
    // Android and web need Apple's browser flow via our server; not built.
    if (!_applePlatform) {
      throw const AuthFailure(
        'Sign in with Apple works on iPhone. '
        'Use Google, your phone number or email here.',
      );
    }
    final nonce = _nonce();
    try {
      final c = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashNonce(nonce),
      );
      final token = c.identityToken;
      if (token == null) throw const AuthFailure(_failed);
      final name = [
        c.givenName,
        c.familyName,
      ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
      return (idToken: token, nonce: nonce, name: name.isEmpty ? null : name);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const AuthFailure.cancelled();
      }
      throw const AuthFailure(_failed);
    } on AuthFailure {
      rethrow;
    } on Exception {
      // Includes a missing Sign in with Apple capability on iOS.
      throw const AuthFailure(_failed);
    }
  }

  Future<SocialCredential> _google() async {
    // The web plugin only signs in through Google's own rendered button.
    if (kIsWeb) {
      throw const AuthFailure(
        'Google sign-in works in the app. '
        'Use your phone number or email here.',
      );
    }
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize(
        clientId: _orNull(googleClientId),
        serverClientId: _orNull(googleServerClientId),
      ));
      if (!google.supportsAuthenticate()) throw const AuthFailure(_failed);
      final account = await google.authenticate();
      final token = account.authentication.idToken;
      if (token == null) throw const AuthFailure(_failed);
      return (idToken: token, nonce: null, name: account.displayName);
    } on GoogleSignInException catch (e) {
      throw switch (e.code) {
        GoogleSignInExceptionCode.canceled => const AuthFailure.cancelled(),
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError =>
          const AuthFailure('Google sign-in isn’t set up for this build yet.'),
        _ => const AuthFailure(_failed),
      };
    } on AuthFailure {
      rethrow;
    } on Exception {
      throw const AuthFailure(_failed);
    }
  }

  @override
  Future<void> signOut() async {
    if (_googleReady == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } on GoogleSignInException {
      // Our session is gone either way.
    }
  }

  static const _failed = 'That sign-in didn’t go through. Try again.';

  /// What Apple puts in the token's `nonce` claim: SHA-256 hex of the raw
  /// nonce, as the server checks it.
  @visibleForTesting
  static String hashNonce(String raw) =>
      sha256.convert(utf8.encode(raw)).toString();

  static String? _orNull(String? s) => s == null || s.isEmpty ? null : s;

  static String _nonce() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }
}
