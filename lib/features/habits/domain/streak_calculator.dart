import 'package:flutter/foundation.dart';

import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

/// Today's status for a habit relative to the local calendar day.
enum TodayHabitStatus { completed, pending, unscheduled }

/// Detailed status of a habit on any calendar date.
enum DayHabitStatus { completed, pending, missed, unscheduled, future }

/// Independently calculated streak & consistency summary for a single habit.
@immutable
class HabitStreakResult {
  const HabitStreakResult({
    required this.habitId,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletedDays,
    required this.totalEligibleScheduledDays,
    required this.completionPercentage,
    required this.todayStatus,
  });

  final String habitId;
  final int currentStreak;
  final int longestStreak;
  final int totalCompletedDays;
  final int totalEligibleScheduledDays;
  final double completionPercentage;
  final TodayHabitStatus todayStatus;
}

/// Pure-Dart, clock-injected streak and consistency calculator.
///
/// Uses canonical local calendar dates ([LocalDate]) and effective-dated
/// [HabitScheduleRule] history — never raw 24-hour UTC diffs or `DateTime.now()`.
class StreakCalculator {
  const StreakCalculator();

  /// Evaluates streak metrics for [habit] as of [today].
  ///
  /// When [evaluationEndDate] is provided (e.g., an archive cutoff date for an
  /// archived habit), days after [evaluationEndDate] do not accumulate misses.
  HabitStreakResult calculate({
    required Habit habit,
    required List<HabitScheduleRule> scheduleHistory,
    required Iterable<HabitCompletion> completions,
    required LocalDate today,
    LocalDate? evaluationEndDate,
  }) {
    final List<HabitScheduleRule> sortedRules = _sortRules(
      habit: habit,
      scheduleHistory: scheduleHistory,
    );
    final Set<LocalDate> completedDates = completions
        .where((HabitCompletion c) => c.habitId == habit.id)
        .map((HabitCompletion c) => c.localDate)
        .toSet();

    final LocalDate effectiveEnd =
        evaluationEndDate != null && evaluationEndDate < today
        ? evaluationEndDate
        : today;
    final LocalDate startDate = habit.createdLocalDate;

    final TodayHabitStatus todayStatus = _resolveTodayStatus(
      habit: habit,
      sortedRules: sortedRules,
      completedDates: completedDates,
      today: today,
    );

    if (effectiveEnd < startDate) {
      return HabitStreakResult(
        habitId: habit.id,
        currentStreak: 0,
        longestStreak: 0,
        totalCompletedDays: 0,
        totalEligibleScheduledDays: 0,
        completionPercentage: 0.0,
        todayStatus: todayStatus,
      );
    }

    // 1. Current streak: walk backwards from `effectiveEnd` to `startDate`.
    //    - Unscheduled days neither increment nor break the streak.
    //    - Today's pending scheduled occurrence does not break until day ends.
    //    - Any missed scheduled day strictly before `today` breaks the streak.
    int currentStreak = 0;
    LocalDate cursor = effectiveEnd;
    while (cursor >= startDate) {
      final bool scheduled = isScheduledOnDate(
        habit: habit,
        sortedRules: sortedRules,
        date: cursor,
      );
      if (!scheduled) {
        cursor = cursor.addDays(-1);
        continue;
      }

      if (completedDates.contains(cursor)) {
        currentStreak += 1;
        cursor = cursor.addDays(-1);
        continue;
      }

      if (cursor == today) {
        // Today is still in progress; keep checking prior scheduled days.
        cursor = cursor.addDays(-1);
        continue;
      }

      // Past scheduled day missed: streak breaks here.
      break;
    }

    // 2. Longest streak & eligible occurrence totals: scan chronologically
    //    from `startDate` through `effectiveEnd`.
    int runningStreak = 0;
    int longestStreak = 0;
    int totalCompletedEligible = 0;
    int totalEligibleOccurrences = 0;

    LocalDate forward = startDate;
    while (forward <= effectiveEnd) {
      final bool scheduled = isScheduledOnDate(
        habit: habit,
        sortedRules: sortedRules,
        date: forward,
      );
      if (scheduled) {
        final bool completed = completedDates.contains(forward);
        if (completed) {
          runningStreak += 1;
          if (runningStreak > longestStreak) {
            longestStreak = runningStreak;
          }
          totalCompletedEligible += 1;
          totalEligibleOccurrences += 1;
        } else if (forward < today) {
          // Past scheduled day missed: counts toward denominator and resets run.
          runningStreak = 0;
          totalEligibleOccurrences += 1;
        }
        // If `forward == today` and pending: not counted as missed yet.
      }
      forward = forward.addDays(1);
    }

    final double completionPercentage = totalEligibleOccurrences == 0
        ? 0.0
        : (totalCompletedEligible / totalEligibleOccurrences) * 100.0;

    return HabitStreakResult(
      habitId: habit.id,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalCompletedDays: totalCompletedEligible,
      totalEligibleScheduledDays: totalEligibleOccurrences,
      completionPercentage: completionPercentage,
      todayStatus: todayStatus,
    );
  }

  /// Determines [DayHabitStatus] for an arbitrary calendar [date].
  DayHabitStatus statusForDate({
    required Habit habit,
    required List<HabitScheduleRule> scheduleHistory,
    required Set<LocalDate> completedDates,
    required LocalDate date,
    required LocalDate today,
  }) {
    if (date > today) return DayHabitStatus.future;
    if (date < habit.createdLocalDate) return DayHabitStatus.unscheduled;

    final List<HabitScheduleRule> sortedRules = _sortRules(
      habit: habit,
      scheduleHistory: scheduleHistory,
    );
    final bool scheduled = isScheduledOnDate(
      habit: habit,
      sortedRules: sortedRules,
      date: date,
    );
    if (!scheduled) return DayHabitStatus.unscheduled;
    if (completedDates.contains(date)) return DayHabitStatus.completed;
    return date == today ? DayHabitStatus.pending : DayHabitStatus.missed;
  }

  /// Resolves whether [habit] was scheduled on [date] according to the
  /// effective-dated [sortedRules] active on [date].
  bool isScheduledOnDate({
    required Habit habit,
    required List<HabitScheduleRule> sortedRules,
    required LocalDate date,
  }) {
    if (date < habit.createdLocalDate) return false;
    final HabitScheduleRule? rule = effectiveRuleForDate(
      habit: habit,
      sortedRules: sortedRules,
      date: date,
    );
    final int mask = rule?.weekdaysMask ?? habit.weekdaysMask;
    return WeekdayMask.containsWeekday(mask, date.weekday);
  }

  /// Finds the latest [HabitScheduleRule] with `effectiveFromDate <= date`.
  HabitScheduleRule? effectiveRuleForDate({
    required Habit habit,
    required List<HabitScheduleRule> sortedRules,
    required LocalDate date,
  }) {
    if (sortedRules.isEmpty) {
      return HabitScheduleRule(
        id: 'fallback-${habit.id}',
        habitId: habit.id,
        effectiveFromDate: habit.createdLocalDate,
        weekdaysMask: habit.weekdaysMask,
        scheduledHour: habit.scheduledHour,
        scheduledMinute: habit.scheduledMinute,
        timezoneId: habit.timezoneId,
        createdAtUtc: habit.createdAtUtc,
      );
    }

    HabitScheduleRule? active;
    for (final HabitScheduleRule rule in sortedRules) {
      if (rule.effectiveFromDate <= date) {
        active = rule;
      } else {
        break;
      }
    }
    return active ?? sortedRules.first;
  }

  List<HabitScheduleRule> _sortRules({
    required Habit habit,
    required List<HabitScheduleRule> scheduleHistory,
  }) {
    final List<HabitScheduleRule> filtered =
        scheduleHistory
            .where((HabitScheduleRule r) => r.habitId == habit.id)
            .toList()
          ..sort(
            (HabitScheduleRule a, HabitScheduleRule b) =>
                a.effectiveFromDate.compareTo(b.effectiveFromDate),
          );
    return filtered;
  }

  TodayHabitStatus _resolveTodayStatus({
    required Habit habit,
    required List<HabitScheduleRule> sortedRules,
    required Set<LocalDate> completedDates,
    required LocalDate today,
  }) {
    if (!isScheduledOnDate(
      habit: habit,
      sortedRules: sortedRules,
      date: today,
    )) {
      return TodayHabitStatus.unscheduled;
    }
    return completedDates.contains(today)
        ? TodayHabitStatus.completed
        : TodayHabitStatus.pending;
  }
}
