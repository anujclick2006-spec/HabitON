import 'package:flutter/foundation.dart';

/// Immutable local calendar date (YYYY-MM-DD) free of time-of-day and DST drift.
@immutable
class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  factory LocalDate.fromDateTime(DateTime dt) {
    return LocalDate(dt.year, dt.month, dt.day);
  }

  factory LocalDate.parse(String isoDate) {
    final RegExp pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
    final RegExpMatch? match = pattern.firstMatch(isoDate.trim());
    if (match == null) {
      throw FormatException('Invalid LocalDate string: "$isoDate"');
    }
    final int year = int.parse(match.group(1)!);
    final int month = int.parse(match.group(2)!);
    final int day = int.parse(match.group(3)!);
    final DateTime normalized = DateTime.utc(year, month, day);
    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day) {
      throw FormatException('Out-of-range calendar date: "$isoDate"');
    }
    return LocalDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  /// ISO-8601 weekday number (`1` = Monday ... `7` = Sunday).
  int get weekday => DateTime.utc(year, month, day).weekday;

  /// Returns a [LocalDate] shifted by [days] calendar days without DST skew.
  LocalDate addDays(int days) {
    final DateTime shifted = DateTime.utc(
      year,
      month,
      day,
    ).add(Duration(days: days));
    return LocalDate(shifted.year, shifted.month, shifted.day);
  }

  /// Canonical `YYYY-MM-DD` representation persisted in SQLite.
  String toIsoString() {
    final String y = year.toString().padLeft(4, '0');
    final String m = month.toString().padLeft(2, '0');
    final String d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) {
    return other is LocalDate &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}

/// 7-bit weekday bitmask helpers (`DateTime.monday` = 1 -> bit 0 ... `DateTime.sunday` = 7 -> bit 6).
abstract final class WeekdayMask {
  static const int allDays = 0x7F; // 127
  static const int weekdaysOnly = 0x1F; // Mon-Fri

  static const List<String> _shortNames = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static int bitForWeekday(int weekday) {
    if (weekday < DateTime.monday || weekday > DateTime.sunday) {
      throw RangeError.range(
        weekday,
        DateTime.monday,
        DateTime.sunday,
        'weekday',
      );
    }
    return 1 << (weekday - 1);
  }

  static int fromWeekdays(Iterable<int> weekdays) {
    int mask = 0;
    for (final int weekday in weekdays) {
      mask |= bitForWeekday(weekday);
    }
    return mask;
  }

  static Set<int> toWeekdays(int mask) {
    final Set<int> result = <int>{};
    for (int weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      if ((mask & bitForWeekday(weekday)) != 0) {
        result.add(weekday);
      }
    }
    return result;
  }

  static bool containsWeekday(int mask, int weekday) {
    return (mask & bitForWeekday(weekday)) != 0;
  }

  static String formatSummary(int mask) {
    if (mask == allDays) return 'Every day';
    if (mask == weekdaysOnly) return 'Weekdays';
    if (mask ==
        (bitForWeekday(DateTime.saturday) | bitForWeekday(DateTime.sunday))) {
      return 'Weekends';
    }
    final List<String> labels = <String>[];
    for (int weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      if (containsWeekday(mask, weekday)) {
        labels.add(_shortNames[weekday - 1]);
      }
    }
    return labels.isEmpty ? 'No days' : labels.join(', ');
  }
}
