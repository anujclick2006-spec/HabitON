import 'package:flutter/foundation.dart';

import 'package:habit_on/core/utils/local_date.dart';

/// Immutable domain model representing a single local-day habit completion record.
@immutable
class HabitCompletion {
  const HabitCompletion({
    required this.id,
    required this.habitId,
    required this.localDate,
    required this.timezoneId,
    required this.completedAtUtc,
    required this.timezoneOffsetMinutes,
  });

  final String id;
  final String habitId;
  final LocalDate localDate;
  final String timezoneId;
  final DateTime completedAtUtc;
  final int timezoneOffsetMinutes;

  @override
  bool operator ==(Object other) {
    return other is HabitCompletion &&
        other.id == id &&
        other.habitId == habitId &&
        other.localDate == localDate &&
        other.timezoneId == timezoneId &&
        other.completedAtUtc == completedAtUtc &&
        other.timezoneOffsetMinutes == timezoneOffsetMinutes;
  }

  @override
  int get hashCode => Object.hash(
    id,
    habitId,
    localDate,
    timezoneId,
    completedAtUtc,
    timezoneOffsetMinutes,
  );
}
