import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

Habit _habit({
  required String id,
  required LocalDate createdDate,
  int weekdaysMask = WeekdayMask.allDays,
  bool isArchived = false,
  DateTime? updatedAtUtc,
}) {
  return Habit(
    id: id,
    name: 'Habit $id',
    iconKey: 'bolt',
    colorValue: 0xFF7C3AED,
    scheduledHour: 8,
    scheduledMinute: 0,
    repeatType: weekdaysMask == WeekdayMask.allDays
        ? HabitRepeatType.daily
        : HabitRepeatType.customWeekdays,
    weekdaysMask: weekdaysMask,
    alarmEnabled: true,
    notificationEnabled: true,
    snoozeMinutes: 5,
    isArchived: isArchived,
    createdAtUtc: DateTime.utc(
      createdDate.year,
      createdDate.month,
      createdDate.day,
      2,
    ),
    updatedAtUtc:
        updatedAtUtc ??
        DateTime.utc(createdDate.year, createdDate.month, createdDate.day, 2),
    createdLocalDate: createdDate,
    timezoneId: 'Asia/Kolkata',
  );
}

HabitCompletion _comp(String habitId, LocalDate date) {
  return HabitCompletion(
    id: '$habitId-${date.toIsoString()}',
    habitId: habitId,
    localDate: date,
    timezoneId: 'Asia/Kolkata',
    completedAtUtc: DateTime.utc(date.year, date.month, date.day, 4),
    timezoneOffsetMinutes: 330,
  );
}

void main() {
  const StatisticsCalculator calculator = StatisticsCalculator();

  group('StatisticsCalculator', () {
    test(
      'archived habits retain historical streaks & totals without post-archive misses',
      () {
        const LocalDate created = LocalDate(2026, 11, 20);
        const LocalDate archivedOn = LocalDate(2026, 11, 22);
        const LocalDate today = LocalDate(2026, 12, 2);

        final Habit archivedHabit = _habit(
          id: 'arch-1',
          createdDate: created,
          isArchived: true,
          updatedAtUtc: DateTime.utc(2026, 11, 22, 12),
        );
        final Habit activeHabit = _habit(
          id: 'act-1',
          createdDate: const LocalDate(2026, 12, 1),
        );

        final OverallStatisticsSummary summary = calculator.computeOverall(
          habits: <Habit>[archivedHabit, activeHabit],
          scheduleHistory: const <HabitScheduleRule>[],
          completions: <HabitCompletion>[
            _comp('arch-1', const LocalDate(2026, 11, 20)),
            _comp('arch-1', const LocalDate(2026, 11, 21)),
            _comp('arch-1', archivedOn),
            _comp('act-1', const LocalDate(2026, 12, 1)),
            _comp('act-1', today),
          ],
          today: today,
        );

        final HabitStreakResult archStats = summary.perHabit['arch-1']!;
        expect(archStats.longestStreak, 3);
        expect(archStats.totalCompletedDays, 3);
        expect(archStats.totalEligibleScheduledDays, 3);
        expect(archStats.completionPercentage, 100.0);

        // Active habit has 2d current streak; archived habit still preserves 3d longest!
        expect(summary.bestCurrentStreak, 2);
        expect(summary.bestLongestStreak, 3);
        expect(summary.totalCompletedDays, 5);
        expect(summary.overallCompletionPercentage, 100.0);
      },
    );

    test(
      'restoring an archived habit preserves historical completion records',
      () {
        const LocalDate created = LocalDate(2026, 11, 25);
        const LocalDate today = LocalDate(2026, 11, 27);

        final Habit restored = _habit(
          id: 'rest-1',
          createdDate: created,
          isArchived: false,
        );

        final OverallStatisticsSummary summary = calculator.computeOverall(
          habits: <Habit>[restored],
          scheduleHistory: const <HabitScheduleRule>[],
          completions: <HabitCompletion>[
            _comp('rest-1', const LocalDate(2026, 11, 25)),
            _comp('rest-1', const LocalDate(2026, 11, 26)),
          ],
          today: today,
        );

        expect(summary.perHabit['rest-1']!.currentStreak, 2);
        expect(summary.perHabit['rest-1']!.longestStreak, 2);
        expect(summary.perHabit['rest-1']!.totalCompletedDays, 2);
      },
    );

    test('computes weekly and monthly leap-year day summaries accurately', () {
      // February 2024 has 29 days (leap year).
      const LocalDate feb26 = LocalDate(2024, 2, 26); // Monday
      const LocalDate feb29 = LocalDate(2024, 2, 29); // Thursday

      final Habit habit = _habit(id: 'leap', createdDate: feb26);
      final OverallStatisticsSummary summary = calculator.computeOverall(
        habits: <Habit>[habit],
        scheduleHistory: const <HabitScheduleRule>[],
        completions: <HabitCompletion>[
          _comp('leap', const LocalDate(2024, 2, 26)),
          _comp('leap', const LocalDate(2024, 2, 27)),
          // Miss Feb 28
          _comp('leap', feb29),
        ],
        today: feb29,
      );

      expect(summary.monthlySummary.days, hasLength(29));
      expect(summary.monthlySummary.totalCompleted, 3);
      expect(summary.monthlySummary.totalScheduled, 4);
      expect(summary.monthlySummary.completionPercentage, 75.0);

      expect(summary.weeklySummary.startDate, feb26);
      expect(summary.weeklySummary.days, hasLength(7));
      expect(summary.weeklySummary.days[2].missedCount, 1); // Feb 28 missed
      expect(summary.weeklySummary.days[3].completedCount, 1); // Feb 29 done
    });
  });
}
