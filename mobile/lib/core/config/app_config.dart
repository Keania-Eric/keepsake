/// Build-time settings, passed with `--dart-define-from-file=env/<name>.json`
/// (see env/README.md). Client IDs are public values, not secrets.
abstract final class AppConfig {
  /// The mobile API root, e.g. `http://localhost:8000/api/v1`. Empty means
  /// the app runs on its mock repositories (tests, goldens, offline demos).
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get useBackend => apiBaseUrl.isNotEmpty;

  /// Google's iOS OAuth client ID (Google Cloud console › Credentials).
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  /// Google's web OAuth client ID. Android needs it to return an ID token,
  /// and it becomes the token's audience there.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Paystack's public key (pk_test_… or pk_live_…), tied to the server's
  /// secret key. Public by design: it can only open payments the server
  /// started.
  static const paystackPublicKey = String.fromEnvironment(
    'PAYSTACK_PUBLIC_KEY',
  );
}
