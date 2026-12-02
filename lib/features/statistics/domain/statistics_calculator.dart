import 'package:flutter/foundation.dart';

import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

/// Per-day aggregate completion summary across scheduled habits.
@immutable
class DailyCompletionSummary {
  const DailyCompletionSummary({
    required this.date,
    required this.scheduledCount,
    required this.completedCount,
    required this.missedCount,
    required this.completionRate,
  });

  final LocalDate date;
  final int scheduledCount;
  final int completedCount;
  final int missedCount;
  final double completionRate;
}

/// 7-day Monday-to-Sunday completion breakdown.
@immutable
class WeeklyCompletionSummary {
  const WeeklyCompletionSummary({
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.totalScheduled,
    required this.totalCompleted,
    required this.completionPercentage,
  });

  final LocalDate startDate;
  final LocalDate endDate;
  final List<DailyCompletionSummary> days;
  final int totalScheduled;
  final int totalCompleted;
  final double completionPercentage;
}

/// Calendar-month completion breakdown.
@immutable
class MonthlyCompletionSummary {
  const MonthlyCompletionSummary({
    required this.year,
    required this.month,
    required this.days,
    required this.totalScheduled,
    required this.totalCompleted,
    required this.completionPercentage,
  });

  final int year;
  final int month;
  final List<DailyCompletionSummary> days;
  final int totalScheduled;
  final int totalCompleted;
  final double completionPercentage;
}

/// Overall aggregated analytics across all habits.
@immutable
class OverallStatisticsSummary {
  const OverallStatisticsSummary({
    required this.bestCurrentStreak,
    required this.bestLongestStreak,
    required this.totalCompletedDays,
    required this.totalEligibleScheduledDays,
    required this.overallCompletionPercentage,
    required this.perHabit,
    required this.weeklySummary,
    required this.monthlySummary,
  });

  final int bestCurrentStreak;
  final int bestLongestStreak;
  final int totalCompletedDays;
  final int totalEligibleScheduledDays;
  final double overallCompletionPercentage;
  final Map<String, HabitStreakResult> perHabit;
  final WeeklyCompletionSummary weeklySummary;
  final MonthlyCompletionSummary monthlySummary;
}

/// Computes per-habit and aggregate weekly/monthly statistics purely from
/// persisted habits, schedule rules, and completion records.
class StatisticsCalculator {
  const StatisticsCalculator({
    StreakCalculator streakCalculator = const StreakCalculator(),
  }) : _streakCalculator = streakCalculator;

  final StreakCalculator _streakCalculator;

  OverallStatisticsSummary computeOverall({
    required List<Habit> habits,
    required List<HabitScheduleRule> scheduleHistory,
    required List<HabitCompletion> completions,
    required LocalDate today,
    int? monthYear,
    int? monthNumber,
  }) {
    final Map<String, List<HabitScheduleRule>> rulesByHabit = _groupRules(
      scheduleHistory,
    );
    final Map<String, Set<LocalDate>> completedByHabit = _groupCompletedDates(
      completions,
    );

    final Map<String, HabitStreakResult> perHabit =
        <String, HabitStreakResult>{};
    int bestCurrentStreak = 0;
    int bestLongestStreak = 0;
    int totalCompletedDays = 0;
    int totalEligibleScheduledDays = 0;

    for (final Habit habit in habits) {
      final List<HabitScheduleRule> habitRules =
          rulesByHabit[habit.id] ?? const <HabitScheduleRule>[];
      final List<HabitCompletion> habitCompletions = completions
          .where((HabitCompletion c) => c.habitId == habit.id)
          .toList();

      // Archived habits retain historical completions up to their archive date
      // without accumulating artificial misses after being archived.
      final LocalDate? archiveCutoff = habit.isArchived
          ? _archiveCutoffDate(habit, habitCompletions, today)
          : null;

      final HabitStreakResult result = _streakCalculator.calculate(
        habit: habit,
        scheduleHistory: habitRules,
        completions: habitCompletions,
        today: today,
        evaluationEndDate: archiveCutoff,
      );

      perHabit[habit.id] = result;
      if (!habit.isArchived && result.currentStreak > bestCurrentStreak) {
        bestCurrentStreak = result.currentStreak;
      }
      if (result.longestStreak > bestLongestStreak) {
        bestLongestStreak = result.longestStreak;
      }
      totalCompletedDays += result.totalCompletedDays;
      totalEligibleScheduledDays += result.totalEligibleScheduledDays;
    }

    final double overallCompletionPercentage = totalEligibleScheduledDays == 0
        ? 0.0
        : (totalCompletedDays / totalEligibleScheduledDays) * 100.0;

    final WeeklyCompletionSummary weeklySummary = computeWeeklySummary(
      habits: habits,
      rulesByHabit: rulesByHabit,
      completedByHabit: completedByHabit,
      today: today,
    );

    final MonthlyCompletionSummary monthlySummary = computeMonthlySummary(
      habits: habits,
      rulesByHabit: rulesByHabit,
      completedByHabit: completedByHabit,
      today: today,
      year: monthYear ?? today.year,
      month: monthNumber ?? today.month,
    );

    return OverallStatisticsSummary(
      bestCurrentStreak: bestCurrentStreak,
      bestLongestStreak: bestLongestStreak,
      totalCompletedDays: totalCompletedDays,
      totalEligibleScheduledDays: totalEligibleScheduledDays,
      overallCompletionPercentage: overallCompletionPercentage,
      perHabit: perHabit,
      weeklySummary: weeklySummary,
      monthlySummary: monthlySummary,
    );
  }

  /// Computes Monday..Sunday summary for the week containing [today].
  WeeklyCompletionSummary computeWeeklySummary({
    required List<Habit> habits,
    required Map<String, List<HabitScheduleRule>> rulesByHabit,
    required Map<String, Set<LocalDate>> completedByHabit,
    required LocalDate today,
  }) {
    final int offsetFromMonday = today.weekday - DateTime.monday;
    final LocalDate weekStart = today.addDays(-offsetFromMonday);
    final LocalDate weekEnd = weekStart.addDays(6);

    final List<DailyCompletionSummary> days = <DailyCompletionSummary>[];
    int totalScheduled = 0;
    int totalCompleted = 0;

    for (int i = 0; i < 7; i++) {
      final LocalDate day = weekStart.addDays(i);
      final DailyCompletionSummary summary = _summarizeDay(
        habits: habits,
        rulesByHabit: rulesByHabit,
        completedByHabit: completedByHabit,
        date: day,
        today: today,
      );
      days.add(summary);
      if (day <= today) {
        totalCompleted += summary.completedCount;
        // Pending occurrences on today are only counted in totalScheduled when
        // completed or once the day ends.
        totalScheduled += day < today
            ? summary.scheduledCount
            : summary.completedCount;
      }
    }

    final double percentage = totalScheduled == 0
        ? 0.0
        : (totalCompleted / totalScheduled) * 100.0;

    return WeeklyCompletionSummary(
      startDate: weekStart,
      endDate: weekEnd,
      days: days,
      totalScheduled: totalScheduled,
      totalCompleted: totalCompleted,
      completionPercentage: percentage,
    );
  }

  /// Computes per-day summary for every calendar day of [year]-[month].
  MonthlyCompletionSummary computeMonthlySummary({
    required List<Habit> habits,
    required Map<String, List<HabitScheduleRule>> rulesByHabit,
    required Map<String, Set<LocalDate>> completedByHabit,
    required LocalDate today,
    required int year,
    required int month,
  }) {
    final int daysInMonth = _daysInMonth(year, month);
    final List<DailyCompletionSummary> days = <DailyCompletionSummary>[];
    int totalScheduled = 0;
    int totalCompleted = 0;

    for (int dayNum = 1; dayNum <= daysInMonth; dayNum++) {
      final LocalDate date = LocalDate(year, month, dayNum);
      final DailyCompletionSummary summary = _summarizeDay(
        habits: habits,
        rulesByHabit: rulesByHabit,
        completedByHabit: completedByHabit,
        date: date,
        today: today,
      );
      days.add(summary);
      if (date <= today) {
        totalCompleted += summary.completedCount;
        totalScheduled += date < today
            ? summary.scheduledCount
            : summary.completedCount;
      }
    }

    final double percentage = totalScheduled == 0
        ? 0.0
        : (totalCompleted / totalScheduled) * 100.0;

    return MonthlyCompletionSummary(
      year: year,
      month: month,
      days: days,
      totalScheduled: totalScheduled,
      totalCompleted: totalCompleted,
      completionPercentage: percentage,
    );
  }

  DailyCompletionSummary _summarizeDay({
    required List<Habit> habits,
    required Map<String, List<HabitScheduleRule>> rulesByHabit,
    required Map<String, Set<LocalDate>> completedByHabit,
    required LocalDate date,
    required LocalDate today,
  }) {
    if (date > today) {
      return DailyCompletionSummary(
        date: date,
        scheduledCount: 0,
        completedCount: 0,
        missedCount: 0,
        completionRate: 0.0,
      );
    }

    int scheduledCount = 0;
    int completedCount = 0;
    int missedCount = 0;

    for (final Habit habit in habits) {
      if (date < habit.createdLocalDate) continue;
      if (habit.isArchived) {
        final Set<LocalDate> dates =
            completedByHabit[habit.id] ?? const <LocalDate>{};
        LocalDate archiveCutoff = TimezoneHelper.resolveInstant(
          habit.updatedAtUtc,
          timezoneId: habit.timezoneId,
        ).localDate;
        for (final LocalDate d in dates) {
          if (d > archiveCutoff) archiveCutoff = d;
        }
        if (date > archiveCutoff) continue;
      }

      final List<HabitScheduleRule> rules =
          rulesByHabit[habit.id] ?? const <HabitScheduleRule>[];
      final Set<LocalDate> completedDates =
          completedByHabit[habit.id] ?? const <LocalDate>{};

      final DayHabitStatus status = _streakCalculator.statusForDate(
        habit: habit,
        scheduleHistory: rules,
        completedDates: completedDates,
        date: date,
        today: today,
      );

      switch (status) {
        case DayHabitStatus.completed:
          scheduledCount += 1;
          completedCount += 1;
        case DayHabitStatus.pending:
          scheduledCount += 1;
        case DayHabitStatus.missed:
          scheduledCount += 1;
          missedCount += 1;
        case DayHabitStatus.unscheduled:
        case DayHabitStatus.future:
          break;
      }
    }

    final double rate = scheduledCount == 0
        ? 0.0
        : (completedCount / scheduledCount) * 100.0;

    return DailyCompletionSummary(
      date: date,
      scheduledCount: scheduledCount,
      completedCount: completedCount,
      missedCount: missedCount,
      completionRate: rate,
    );
  }

  LocalDate _archiveCutoffDate(
    Habit habit,
    List<HabitCompletion> completions,
    LocalDate today,
  ) {
    LocalDate cutoff = TimezoneHelper.resolveInstant(
      habit.updatedAtUtc,
      timezoneId: habit.timezoneId,
    ).localDate;
    for (final HabitCompletion completion in completions) {
      if (completion.localDate > cutoff) {
        cutoff = completion.localDate;
      }
    }
    return cutoff < today ? cutoff : today;
  }

  Map<String, List<HabitScheduleRule>> _groupRules(
    List<HabitScheduleRule> scheduleHistory,
  ) {
    final Map<String, List<HabitScheduleRule>> map =
        <String, List<HabitScheduleRule>>{};
    for (final HabitScheduleRule rule in scheduleHistory) {
      map.putIfAbsent(rule.habitId, () => <HabitScheduleRule>[]).add(rule);
    }
    for (final List<HabitScheduleRule> rules in map.values) {
      rules.sort(
        (HabitScheduleRule a, HabitScheduleRule b) =>
            a.effectiveFromDate.compareTo(b.effectiveFromDate),
      );
    }
    return map;
  }

  Map<String, Set<LocalDate>> _groupCompletedDates(
    List<HabitCompletion> completions,
  ) {
    final Map<String, Set<LocalDate>> map = <String, Set<LocalDate>>{};
    for (final HabitCompletion completion in completions) {
      map
          .putIfAbsent(completion.habitId, () => <LocalDate>{})
          .add(completion.localDate);
    }
    return map;
  }

  static int _daysInMonth(int year, int month) {
    final DateTime firstOfNext = month == 12
        ? DateTime.utc(year + 1, 1, 1)
        : DateTime.utc(year, month + 1, 1);
    return firstOfNext.subtract(const Duration(days: 1)).day;
  }
}
