import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/features/habits/presentation/completion_providers.dart';
import 'package:habit_on/features/habits/presentation/habit_providers.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

final Provider<StreakCalculator> streakCalculatorProvider =
    Provider<StreakCalculator>((Ref ref) => const StreakCalculator());

final Provider<StatisticsCalculator> statisticsCalculatorProvider =
    Provider<StatisticsCalculator>(
      (Ref ref) => StatisticsCalculator(
        streakCalculator: ref.watch(streakCalculatorProvider),
      ),
    );

/// Reactive overall statistics, per-habit streaks, and weekly/monthly summaries.
final Provider<AsyncValue<OverallStatisticsSummary>> overallStatisticsProvider =
    Provider<AsyncValue<OverallStatisticsSummary>>((Ref ref) {
      final AsyncValue<List<Habit>> habitsAsync = ref.watch(allHabitsProvider);
      final AsyncValue<List<HabitScheduleRule>> rulesAsync = ref.watch(
        allScheduleHistoryProvider,
      );
      final AsyncValue<List<HabitCompletion>> completionsAsync = ref.watch(
        allCompletionsProvider,
      );
      final LocalDate today = ref.watch(todayLocalDateProvider);
      final StatisticsCalculator calculator = ref.watch(
        statisticsCalculatorProvider,
      );

      if (habitsAsync.hasError) {
        return AsyncValue<OverallStatisticsSummary>.error(
          habitsAsync.error!,
          habitsAsync.stackTrace!,
        );
      }
      if (rulesAsync.hasError) {
        return AsyncValue<OverallStatisticsSummary>.error(
          rulesAsync.error!,
          rulesAsync.stackTrace!,
        );
      }
      if (completionsAsync.hasError) {
        return AsyncValue<OverallStatisticsSummary>.error(
          completionsAsync.error!,
          completionsAsync.stackTrace!,
        );
      }

      final List<Habit>? habits = habitsAsync.value;
      final List<HabitScheduleRule>? rules = rulesAsync.value;
      final List<HabitCompletion>? completions = completionsAsync.value;

      if (habits == null || rules == null || completions == null) {
        return const AsyncValue<OverallStatisticsSummary>.loading();
      }

      return AsyncValue<OverallStatisticsSummary>.data(
        calculator.computeOverall(
          habits: habits,
          scheduleHistory: rules,
          completions: completions,
          today: today,
        ),
      );
    });

/// Convenience selector exposing [HabitStreakResult] for a single habit.
final habitStreakProvider = Provider.family<HabitStreakResult?, String>((
  Ref ref,
  String habitId,
) {
  final AsyncValue<OverallStatisticsSummary> stats = ref.watch(
    overallStatisticsProvider,
  );
  return stats.value?.perHabit[habitId];
});

/// Convenience selector exposing the current week's 7-day completion summary.
final Provider<WeeklyCompletionSummary?> weeklySummaryProvider =
    Provider<WeeklyCompletionSummary?>((Ref ref) {
      return ref.watch(overallStatisticsProvider).value?.weeklySummary;
    });

/// Convenience selector exposing the current month's completion summary.
final Provider<MonthlyCompletionSummary?> monthlySummaryProvider =
    Provider<MonthlyCompletionSummary?>((Ref ref) {
      return ref.watch(overallStatisticsProvider).value?.monthlySummary;
    });
