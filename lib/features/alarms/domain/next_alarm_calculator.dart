import 'package:timezone/timezone.dart' as tz;

import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';

/// Pure timezone-aware calculator for the next upcoming habit alarm instant.
abstract final class NextAlarmCalculator {
  /// Returns the next strictly future UTC trigger instant matching [hour],
  /// [minute], and [weekdaysMask] in [timezoneId] relative to [now].
  static DateTime? computeNextTriggerUtc({
    required DateTime now,
    required String timezoneId,
    required int hour,
    required int minute,
    required int weekdaysMask,
  }) {
    if (weekdaysMask == 0 ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }

    TimezoneHelper.ensureInitialized();
    final tz.Location location = _resolveLocation(timezoneId);
    final DateTime utcNow = now.isUtc ? now : now.toUtc();
    final tz.TZDateTime zonedNow = tz.TZDateTime.from(utcNow, location);
    final LocalDate baseDate = LocalDate(
      zonedNow.year,
      zonedNow.month,
      zonedNow.day,
    );

    // Search up to 14 local calendar days ahead to cover 7-day cadence + DST jumps.
    for (int offset = 0; offset < 14; offset++) {
      final LocalDate candidateDate = baseDate.addDays(offset);
      if (!WeekdayMask.containsWeekday(weekdaysMask, candidateDate.weekday)) {
        continue;
      }
      final tz.TZDateTime candidateZoned = tz.TZDateTime(
        location,
        candidateDate.year,
        candidateDate.month,
        candidateDate.day,
        hour,
        minute,
      );
      if (candidateZoned.isAfter(zonedNow)) {
        return candidateZoned.toUtc();
      }
    }
    return null;
  }

  static tz.Location _resolveLocation(String timezoneId) {
    try {
      return tz.getLocation(timezoneId);
    } catch (error) {
      AppLogger.warning(
        'NextAlarmCalculator',
        'Unknown IANA timezone "$timezoneId", falling back to UTC',
        error,
      );
      return tz.UTC;
    }
  }
}
