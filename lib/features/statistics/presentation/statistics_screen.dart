import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/routing/app_routes.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/habits/presentation/completion_providers.dart';
import 'package:habit_on/features/habits/presentation/habit_providers.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/features/statistics/presentation/statistics_providers.dart';
import 'package:habit_on/features/statistics/presentation/widgets/habit_stats_list_card.dart';
import 'package:habit_on/features/statistics/presentation/widgets/monthly_heatmap_card.dart';
import 'package:habit_on/features/statistics/presentation/widgets/weekly_completion_chart_card.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';
import 'package:habit_on/shared/widgets/empty_state_card.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Statistics screen displaying real SQLite-derived streaks, weekly bar chart,
/// monthly consistency heatmap, per-habit metrics, and History entry point.
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final LocalDate today = ref.watch(todayLocalDateProvider);

    final AsyncValue<OverallStatisticsSummary> statsAsync = ref.watch(
      overallStatisticsProvider,
    );
    final AsyncValue<List<Habit>> habitsAsync = ref.watch(allHabitsProvider);
    final AsyncValue<List<HabitScheduleRule>> rulesAsync = ref.watch(
      allScheduleHistoryProvider,
    );
    final AsyncValue<List<HabitCompletion>> completionsAsync = ref.watch(
      allCompletionsProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Calendar & History',
            onPressed: () => context.push(AppRoutes.history),
            icon: const Icon(Icons.calendar_month_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: statsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace _) => Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            child: Center(
              child: SectionCard(
                borderColor: tokens.coral,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: 38,
                      color: tokens.coral,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Unable to calculate statistics right now.',
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        ref.invalidate(allHabitsProvider);
                        ref.invalidate(allScheduleHistoryProvider);
                        ref.invalidate(allCompletionsProvider);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (OverallStatisticsSummary stats) {
            final List<Habit> habits = habitsAsync.value ?? const <Habit>[];
            final List<HabitScheduleRule> rules =
                rulesAsync.value ?? const <HabitScheduleRule>[];
            final List<HabitCompletion> completions =
                completionsAsync.value ?? const <HabitCompletion>[];

            if (habits.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                children: <Widget>[
                  _HistoryShortcutCard(tokens: tokens),
                  const SizedBox(height: AppConstants.spacingLg),
                  EmptyStateCard(
                    icon: Icons.insights_rounded,
                    title: 'No habit analytics yet',
                    message:
                        'Create your first habit to start tracking streaks, weekly bars, and monthly consistency.',
                    accentColor: AppColors.primaryLight,
                    actionLabel: 'Create First Habit',
                    onAction: () => context.push(AppRoutes.newHabit),
                  ),
                ],
              );
            }

            final int overallPct = stats.overallCompletionPercentage.round();

            return ListView(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.local_fire_department_rounded,
                        color: tokens.coral,
                        label: 'Current Streak',
                        value: '${stats.bestCurrentStreak} days',
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingMd),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.emoji_events_rounded,
                        color: tokens.accentLime,
                        label: 'Longest Streak',
                        value: '${stats.bestLongestStreak} days',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingMd),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.cyan,
                        label: 'Total Completed',
                        value: '${stats.totalCompletedDays}',
                        subtitle:
                            'of ${stats.totalEligibleScheduledDays} scheduled',
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingMd),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.percent_rounded,
                        color: AppColors.primaryLight,
                        label: 'Consistency',
                        value: '$overallPct%',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingMd),
                _HistoryShortcutCard(tokens: tokens),
                if (completions.isEmpty) ...<Widget>[
                  const SizedBox(height: AppConstants.spacingMd),
                  EmptyStateCard(
                    icon: Icons.touch_app_rounded,
                    title: 'No completions recorded yet',
                    message:
                        'Check off any scheduled habit on Home today to start filling your charts and streaks.',
                    accentColor: tokens.accentLime,
                  ),
                ],
                const SizedBox(height: AppConstants.spacingMd),
                WeeklyCompletionChartCard(
                  summary: stats.weeklySummary,
                  today: today,
                ),
                const SizedBox(height: AppConstants.spacingMd),
                MonthlyConsistencyHeatmapCard(
                  summary: stats.monthlySummary,
                  today: today,
                  onOpenHistory: () => context.push(AppRoutes.history),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                HabitStatsListSection(
                  habits: habits,
                  perHabitStats: stats.perHabit,
                  rules: rules,
                  completions: completions,
                  today: today,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HistoryShortcutCard extends StatelessWidget {
  const _HistoryShortcutCard({required this.tokens});

  final HabitOnThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return SectionCard(
      onTap: () => context.push(AppRoutes.history),
      borderColor: AppColors.primary.withValues(alpha: 0.45),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.primaryLight,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Calendar & History', style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  'Inspect completed and missed scheduled days by month',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: tokens.textSecondary),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(label, style: textTheme.bodyMedium),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
