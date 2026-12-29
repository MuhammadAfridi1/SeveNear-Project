import 'package:intl/intl.dart';

/// Display formatting helpers shared by the UI.
abstract final class Formatters {
  static final NumberFormat _number = NumberFormat('#,##0');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy · hh:mm a');
  static final DateFormat _date = DateFormat('dd MMM yyyy');
  static final DateFormat _shortDate = DateFormat('EEE, dd MMM');
  static final DateFormat _time = DateFormat('h:mm a');

  /// `1500` → `Rs. 1,500`.
  static String price(num amount) => 'Rs. ${_number.format(amount)}';

  /// `04 Dec 2026 · 10:00 AM`.
  static String dateTime(DateTime value) => _dateTime.format(value);

  /// `04 Dec 2026`.
  static String date(DateTime value) => _date.format(value);

  /// `10:00 AM`.
  static String time(DateTime value) => _time.format(value);

  /// `Today`, `Tomorrow` or `Fri, 04 Dec`.
  static String relativeDay(DateTime value, {DateTime? now}) {
    final today = _dayOnly(now ?? DateTime.now());
    final difference = _dayOnly(value).difference(today).inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    return _shortDate.format(value);
  }

  /// `Tomorrow · 10:00 AM`.
  static String friendlyDateTime(DateTime value, {DateTime? now}) =>
      '${relativeDay(value, now: now)} · ${time(value)}';

  /// "Good morning" / "Good afternoon" / "Good evening".
  static String greeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Two-letter initials for avatars: "Ayesha Malik" → "AM".
  static String initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// First word of a name, used for greetings.
  static String firstName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'there' : parts.first;
  }

  /// `1 service`, `3 services`, `2 categories`.
  static String plural(int count, String word) {
    if (count == 1) return '$count $word';
    final endsInConsonantY =
        word.endsWith('y') && !RegExp(r'[aeiou]y$').hasMatch(word);
    return endsInConsonantY
        ? '$count ${word.substring(0, word.length - 1)}ies'
        : '$count ${word}s';
  }

  static DateTime _dayOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
