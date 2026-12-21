/// Build-time settings, passed with `--dart-define-from-file=env/<name>.json`
/// (see env/README.md).
abstract final class AppConfig {
  /// The mobile API root, e.g. `http://localhost:8000/api/v1`. Empty means
  /// the app runs on its mock repositories (tests, goldens, offline demos).
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get useBackend => apiBaseUrl.isNotEmpty;
}
