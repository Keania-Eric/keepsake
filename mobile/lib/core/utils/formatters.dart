/// Plain-English date and count formatting (no intl dependency yet).
abstract final class Formatters {
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// "Saturday, 12 December".
  static String longDate(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

  /// "Tue".
  static String shortWeekday(DateTime d) =>
      _weekdays[d.weekday - 1].substring(0, 3);

  /// "Thursday".
  static String weekday(DateTime d) => _weekdays[d.weekday - 1];

  /// "Thursday, 17 Dec".
  static String arrivalDate(DateTime d) =>
      '${weekday(d)}, ${d.day} ${_months[d.month - 1].substring(0, 3)}';

  /// "Tue 15 Dec".
  static String shortDate(DateTime d) =>
      '${shortWeekday(d)} ${d.day} ${_months[d.month - 1].substring(0, 3)}';

  /// "10:24 AM".
  static String time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// "Good morning." / "Good afternoon." / "Good evening."
  static String greeting(DateTime d) => switch (d.hour) {
    < 12 => 'Good morning.',
    < 17 => 'Good afternoon.',
    _ => 'Good evening.',
  };

  /// "just now", "5m ago", "2h ago", "3d ago".
  static String ago(DateTime then, DateTime now) {
    final diff = now.difference(then);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  /// "1 photo" / "34 photos".
  /// Naira with thousands commas: 45000 → "₦45,000".
  static String naira(int amount) {
    final digits = amount.abs().toString();
    final grouped = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '${amount < 0 ? '−' : ''}₦$grouped';
  }

  /// "$31.40": dollars to the cent.
  static String usd(double amount) => '\$${amount.toStringAsFixed(2)}';

  static String count(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';

  /// "004".
  static String edition(int n) => n.toString().padLeft(3, '0');

  /// "4th".
  static String ordinal(int n) {
    final teen = n % 100 >= 11 && n % 100 <= 13;
    final suffix = teen
        ? 'th'
        : switch (n % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$n$suffix';
  }

  /// "+2348120001122" → "+234 812 000 1122". Other numbers and emails pass
  /// through unchanged.
  static String contact(String raw) {
    final m = RegExp(r'^\+234(\d{3})(\d{3})(\d{4})$').firstMatch(raw);
    return m == null ? raw : '+234 ${m[1]} ${m[2]} ${m[3]}';
  }
}
