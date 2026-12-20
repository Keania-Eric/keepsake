/// Shareable links. Frontend only: the web build uses its own origin,
/// other builds a placeholder until a real domain exists.
abstract final class AppLinks {
  static const _placeholderOrigin = 'https://keepsake.app';

  static String get _origin {
    final base = Uri.base;
    return base.scheme.startsWith('http') ? base.origin : _placeholderOrigin;
  }

  /// 06a "Share a sneak peek": origin + /preview?peek=1 (handoff).
  static String get sneakPeek => '$_origin/preview?peek=1';
}
