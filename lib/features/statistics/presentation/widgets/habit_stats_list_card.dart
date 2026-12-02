import 'package:flutter/material.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/constants/habit_icons.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Displays per-habit streak and consistency breakdown cards with an
/// interactive historical inspection bottom sheet.
class HabitStatsListSection extends StatelessWidget {
  const HabitStatsListSection({
    super.key,
    required this.habits,
    required this.perHabitStats,
    required this.rules,
    required this.completions,
    required this.today,
  });

  final List<Habit> habits;
  final Map<String, HabitStreakResult> perHabitStats;
  final List<HabitScheduleRule> rules;
  final List<HabitCompletion> completions;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Habit Breakdown', style: textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Tap any habit to inspect its 28-day historical consistency.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: AppConstants.spacingSm),
        ...habits.map((Habit habit) {
          final HabitStreakResult? stat = perHabitStats[habit.id];
          final int current = stat?.currentStreak ?? 0;
          final int longest = stat?.longestStreak ?? 0;
          final int completed = stat?.totalCompletedDays ?? 0;
          final int eligible = stat?.totalEligibleScheduledDays ?? 0;
          final double pct = stat?.completionPercentage ?? 0.0;
          final Color habitColor = Color(habit.colorValue);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),
            child: SectionCard(
              onTap: () => _showHabitDetailSheet(
                context: context,
                habit: habit,
                stat: stat,
              ),
              borderColor: habitColor.withValues(alpha: 0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: habitColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSm,
                          ),
                        ),
                        child: Icon(
                          HabitIcons.resolve(habit.iconKey),
                          color: habitColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    habit.name,
                                    style: textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (habit.isArchived)
                                  Container(
                                    margin: const EdgeInsets.only(left: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tokens.surfaceElevated,
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.radiusPill,
                                      ),
                                    ),
                                    child: Text(
                                      'Archived',
                                      style: textTheme.labelSmall,
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              habit.scheduleSummary,
                              style: textTheme.bodySmall?.copyWith(
                                color: tokens.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${pct.round()}%',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: habitColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: (pct / 100.0).clamp(0.0, 1.0),
                      ),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      builder: (BuildContext context, double value, Widget? _) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 7,
                          backgroundColor: tokens.surfaceElevated,
                          valueColor: AlwaysStoppedAnimation<Color>(habitColor),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: <Widget>[
                      _MiniStat(
                        icon: Icons.local_fire_department_rounded,
                        color: tokens.coral,
                        text: 'Current: ${current}d',
                      ),
                      _MiniStat(
                        icon: Icons.emoji_events_rounded,
                        color: tokens.accentLime,
                        text: 'Longest: ${longest}d',
                      ),
                      _MiniStat(
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.cyan,
                        text: 'Done: $completed/$eligible',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showHabitDetailSheet({
    required BuildContext context,
    required Habit habit,
    required HabitStreakResult? stat,
  }) {
    const StreakCalculator calculator = StreakCalculator();
    final List<HabitScheduleRule> habitRules = rules
        .where((HabitScheduleRule r) => r.habitId == habit.id)
        .toList();
    final Set<LocalDate> completedDates = completions
        .where((HabitCompletion c) => c.habitId == habit.id)
        .map((HabitCompletion c) => c.localDate)
        .toSet();

    final LocalDate startWindow = today.addDays(-27);
    final List<({LocalDate date, DayHabitStatus status})> trail =
        List<({LocalDate date, DayHabitStatus status})>.generate(28, (int i) {
          final LocalDate date = startWindow.addDays(i);
          return (
            date: date,
            status: calculator.statusForDate(
              habit: habit,
              scheduleHistory: habitRules,
              completedDates: completedDates,
              date: date,
              today: today,
            ),
          );
        });

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final HabitOnThemeTokens tokens = sheetContext.habitTokens;
        final TextTheme textTheme = Theme.of(sheetContext).textTheme;
        final Color habitColor = Color(habit.colorValue);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        HabitIcons.resolve(habit.iconKey),
                        color: habitColor,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(habit.name, style: textTheme.headlineSmall),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Current: ${stat?.currentStreak ?? 0}d • Longest: ${stat?.longestStreak ?? 0}d • Rate: ${(stat?.completionPercentage ?? 0).round()}%',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Last 28 Days (Effective-Dated Schedule)',
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: trail.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                        ),
                    itemBuilder: (BuildContext context, int idx) {
                      final item = trail[idx];
                      final (Color bg, Color fg) = switch (item.status) {
                        DayHabitStatus.completed => (
                          tokens.accentLime.withValues(alpha: 0.30),
                          tokens.accentLime,
                        ),
                        DayHabitStatus.missed => (
                          tokens.coral.withValues(alpha: 0.24),
                          tokens.coral,
                        ),
                        DayHabitStatus.pending => (
                          AppColors.primary.withValues(alpha: 0.22),
                          AppColors.primaryLight,
                        ),
                        DayHabitStatus.unscheduled || DayHabitStatus.future => (
                          tokens.surfaceElevated,
                          tokens.textSecondary,
                        ),
                      };
                      return Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: item.date == today
                                ? tokens.accentLime
                                : tokens.border,
                          ),
                        ),
                        child: Text(
                          '${item.date.day}',
                          style: textTheme.labelMedium?.copyWith(color: fg),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
