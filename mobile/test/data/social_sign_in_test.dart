import 'package:flutter_test/flutter_test.dart';
import 'package:keepsake/data/api/social_sign_in.dart';

void main() {
  test('the Apple nonce hash is lower-case SHA-256 hex, as the server '
      'checks it', () {
    // FIPS 180-2 test vector for "abc".
    expect(
      NativeSocialSignIn.hashNonce('abc'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
  });
}
