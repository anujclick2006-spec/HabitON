import 'package:flutter/foundation.dart';

import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/constants/habit_icons.dart';
import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/core/utils/local_date.dart';

/// Repeat cadence modes persisted for a habit.
enum HabitRepeatType {
  daily('daily', 'Every day'),
  customWeekdays('custom_weekdays', 'Custom weekdays');

  const HabitRepeatType(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static HabitRepeatType fromStorage(String value) {
    return HabitRepeatType.values.firstWhere(
      (HabitRepeatType type) => type.storageValue == value,
      orElse: () => HabitRepeatType.customWeekdays,
    );
  }
}

/// Validated input payload for creating or updating a [Habit].
@immutable
class HabitInput {
  HabitInput({
    this.id,
    required String name,
    String? description,
    required this.iconKey,
    required this.colorValue,
    required this.scheduledHour,
    required this.scheduledMinute,
    required this.repeatType,
    required this.weekdaysMask,
    required this.alarmEnabled,
    required this.notificationEnabled,
    required this.snoozeMinutes,
  }) : name = name.trim(),
       description = _normalizeOptionalText(description) {
    validate();
  }

  final String? id;
  final String name;
  final String? description;
  final String iconKey;
  final int colorValue;
  final int scheduledHour;
  final int scheduledMinute;
  final HabitRepeatType repeatType;
  final int weekdaysMask;
  final bool alarmEnabled;
  final bool notificationEnabled;
  final int snoozeMinutes;

  static String? _normalizeOptionalText(String? value) {
    if (value == null) return null;
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void validate() {
    if (name.isEmpty) {
      throw const ValidationException('Habit name cannot be empty.');
    }
    if (name.length > AppConstants.maxHabitNameLength) {
      throw ValidationException(
        'Habit name cannot exceed ${AppConstants.maxHabitNameLength} characters.',
      );
    }
    if (description != null &&
        description!.length > AppConstants.maxHabitDescriptionLength) {
      throw ValidationException(
        'Habit description cannot exceed ${AppConstants.maxHabitDescriptionLength} characters.',
      );
    }
    if (iconKey.trim().isEmpty) {
      throw const ValidationException('Habit icon key cannot be empty.');
    }
    if (scheduledHour < 0 || scheduledHour > 23) {
      throw const ValidationException(
        'Scheduled hour must be between 0 and 23.',
      );
    }
    if (scheduledMinute < 0 || scheduledMinute > 59) {
      throw const ValidationException(
        'Scheduled minute must be between 0 and 59.',
      );
    }
    if (weekdaysMask < 1 || weekdaysMask > WeekdayMask.allDays) {
      throw const ValidationException('At least one weekday must be selected.');
    }
    if (!AppConstants.snoozeDurationsMinutes.contains(snoozeMinutes)) {
      throw const ValidationException(
        'Snooze duration must be either 5 or 10 minutes.',
      );
    }
  }
}

/// Persistent domain model representing a HabitON habit.
@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.description,
    required this.iconKey,
    required this.colorValue,
    required this.scheduledHour,
    required this.scheduledMinute,
    required this.repeatType,
    required this.weekdaysMask,
    required this.alarmEnabled,
    required this.notificationEnabled,
    required this.snoozeMinutes,
    required this.isArchived,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.createdLocalDate,
    required this.timezoneId,
  });

  final String id;
  final String name;
  final String? description;
  final String iconKey;
  final int colorValue;
  final int scheduledHour;
  final int scheduledMinute;
  final HabitRepeatType repeatType;
  final int weekdaysMask;
  final bool alarmEnabled;
  final bool notificationEnabled;
  final int snoozeMinutes;
  final bool isArchived;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final LocalDate createdLocalDate;
  final String timezoneId;

  String get scheduleSummary => WeekdayMask.formatSummary(weekdaysMask);

  bool isValidIcon() =>
      HabitIcons.options.any((HabitIconOption o) => o.key == iconKey);

  @override
  bool operator ==(Object other) {
    return other is Habit &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.iconKey == iconKey &&
        other.colorValue == colorValue &&
        other.scheduledHour == scheduledHour &&
        other.scheduledMinute == scheduledMinute &&
        other.repeatType == repeatType &&
        other.weekdaysMask == weekdaysMask &&
        other.alarmEnabled == alarmEnabled &&
        other.notificationEnabled == notificationEnabled &&
        other.snoozeMinutes == snoozeMinutes &&
        other.isArchived == isArchived &&
        other.createdAtUtc == createdAtUtc &&
        other.updatedAtUtc == updatedAtUtc &&
        other.createdLocalDate == createdLocalDate &&
        other.timezoneId == timezoneId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    iconKey,
    colorValue,
    scheduledHour,
    scheduledMinute,
    repeatType,
    weekdaysMask,
    alarmEnabled,
    notificationEnabled,
    snoozeMinutes,
    isArchived,
    createdAtUtc,
    updatedAtUtc,
    createdLocalDate,
    timezoneId,
  );
}

/// Effective-dated schedule rule stored in `habit_schedule_history`.
@immutable
class HabitScheduleRule {
  const HabitScheduleRule({
    required this.id,
    required this.habitId,
    required this.effectiveFromDate,
    required this.weekdaysMask,
    required this.scheduledHour,
    required this.scheduledMinute,
    required this.timezoneId,
    required this.createdAtUtc,
  });

  final String id;
  final String habitId;
  final LocalDate effectiveFromDate;
  final int weekdaysMask;
  final int scheduledHour;
  final int scheduledMinute;
  final String timezoneId;
  final DateTime createdAtUtc;

  bool isScheduledOn(LocalDate date) {
    return WeekdayMask.containsWeekday(weekdaysMask, date.weekday);
  }
}

/// Persisted application preferences stored in `app_preferences`.
@immutable
class AppPreferencesData {
  const AppPreferencesData({
    required this.onboardingCompleted,
    required this.themePreference,
    required this.defaultSnoozeMinutes,
    required this.notificationsEnabled,
    required this.updatedAtUtc,
  });

  final bool onboardingCompleted;
  final AppThemePreference themePreference;
  final int defaultSnoozeMinutes;
  final bool notificationsEnabled;
  final DateTime updatedAtUtc;
}
