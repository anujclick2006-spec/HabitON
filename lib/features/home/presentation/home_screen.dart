import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/routing/app_routes.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/repositories/alarm_mapping_repository.dart';
import 'package:habit_on/data/repositories/completion_repository.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/next_alarm_calculator.dart';
import 'package:habit_on/features/alarms/presentation/alarm_permission_ui.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/features/habits/presentation/completion_providers.dart';
import 'package:habit_on/features/habits/presentation/habit_actions.dart';
import 'package:habit_on/features/habits/presentation/habit_providers.dart';
import 'package:habit_on/features/home/presentation/widgets/habit_card.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/features/statistics/presentation/statistics_providers.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/widgets/empty_state_card.dart';
import 'package:habit_on/shared/widgets/habit_on_logo.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Home dashboard displaying today's progress, habits, live streaks, and completions.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _showArchived = false;

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _handleToggleCompletion({
    required Habit habit,
    required HabitStreakResult? currentResult,
    required LocalDate today,
  }) async {
    final CompletionRepository repo = ref.read(completionRepositoryProvider);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool currentlyCompleted =
        currentResult?.todayStatus == TodayHabitStatus.completed;

    try {
      messenger.clearSnackBars();
      if (currentlyCompleted) {
        await repo.undoCompletion(habitId: habit.id, date: today);
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text('Undid completion for "${habit.name}".')),
        );
      } else {
        final int previousStreak = currentResult?.currentStreak ?? 0;
        await repo.markCompleted(habitId: habit.id, date: today);
        if (!mounted) return;
        final int updatedStreak = previousStreak + 1;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Completed "${habit.name}" • ${updatedStreak}d streak!',
            ),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                repo.undoCompletion(habitId: habit.id, date: today).catchError((
                  Object error,
                  StackTrace stackTrace,
                ) {
                  AppLogger.error(
                    'HomeScreen',
                    'Failed undoing completion from snackbar',
                    error,
                    stackTrace,
                  );
                  return false;
                });
              },
            ),
          ),
        );
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'HomeScreen',
        'Failed toggling completion for "${habit.id}"',
        error,
        stackTrace,
      );
      if (!mounted) return;
      final String message = error is AppException
          ? error.message
          : 'Could not update habit completion.';
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = ref.watch(clockProvider).now();
    final LocalDate today = ref.watch(todayLocalDateProvider);
    final AsyncValue<List<Habit>> activeAsync = ref.watch(activeHabitsProvider);
    final AsyncValue<List<Habit>> archivedAsync = ref.watch(
      archivedHabitsProvider,
    );
    final AsyncValue<OverallStatisticsSummary> statsAsync = ref.watch(
      overallStatisticsProvider,
    );
    final Map<String, HabitAlarmMapping> mappingsByHabit =
        ref.watch(alarmMappingsByHabitProvider).value ??
        const <String, HabitAlarmMapping>{};
    final AlarmPermissionState? permissionState = ref
        .watch(alarmPermissionProvider)
        .value;

    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formattedDate = DateFormat(
      'EEEE, MMM d',
    ).format(DateTime(today.year, today.month, today.day));

    final List<Habit> activeHabits = activeAsync.value ?? const <Habit>[];
    final List<Habit> archivedHabits = archivedAsync.value ?? const <Habit>[];
    final Map<String, HabitStreakResult> perHabitStats =
        statsAsync.value?.perHabit ?? const <String, HabitStreakResult>{};

    final List<Habit> scheduledToday = activeHabits
        .where(
          (Habit h) =>
              WeekdayMask.containsWeekday(h.weekdaysMask, today.weekday),
        )
        .toList();
    final int completedTodayCount = scheduledToday.where((Habit h) {
      return perHabitStats[h.id]?.todayStatus == TodayHabitStatus.completed;
    }).length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacingMd,
                AppConstants.spacingMd,
                AppConstants.spacingMd,
                100,
              ),
              sliver: SliverList.list(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              formattedDate.toUpperCase(),
                              style: textTheme.labelMedium?.copyWith(
                                color: tokens.accentLime,
                                letterSpacing: 1.0,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _greetingForHour(now.hour),
                              style: textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusPill,
                          ),
                          border: Border.all(color: tokens.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const HabitOnLogo(
                              size: 22,
                              showWordmark: false,
                              showShadow: false,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              AppConstants.appName,
                              style: textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  if (statsAsync.hasError) ...<Widget>[
                    SectionCard(
                      borderColor: tokens.coral,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            color: tokens.coral,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text('Unable to refresh streak metrics.'),
                          ),
                          TextButton(
                            onPressed: () =>
                                ref.invalidate(allCompletionsProvider),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                  ],
                  _DailyProgressCard(
                    tokens: tokens,
                    completedCount: completedTodayCount,
                    scheduledCount: scheduledToday.length,
                    totalActiveCount: activeHabits.length,
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  _UpcomingAlarmCard(
                    tokens: tokens,
                    activeHabits: activeHabits,
                    now: now,
                    today: today,
                    mappingsByHabit: mappingsByHabit,
                    permissionState: permissionState,
                    onFixPermissions: () =>
                        AlarmPermissionUi.showRationaleAndRequest(
                          context: context,
                          ref: ref,
                        ),
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          "Today's Habits",
                          style: textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${activeHabits.length} active',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  activeAsync.when(
                    data: (List<Habit> habits) {
                      if (habits.isEmpty) {
                        return EmptyStateCard(
                          icon: Icons.rocket_launch_rounded,
                          title: 'No habits created yet',
                          message:
                              'Create your first daily ritual and configure its schedule so you can track streaks and completions.',
                          actionLabel: 'Create First Habit',
                          onAction: () => context.push(AppRoutes.newHabit),
                        );
                      }
                      return Column(
                        children: habits
                            .map(
                              (Habit habit) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppConstants.spacingSm,
                                ),
                                child: HabitCard(
                                  habit: habit,
                                  streakResult: perHabitStats[habit.id],
                                  alarmDeliveryMode:
                                      mappingsByHabit[habit.id]?.deliveryMode,
                                  isScheduledTodayFallback:
                                      WeekdayMask.containsWeekday(
                                        habit.weekdaysMask,
                                        today.weekday,
                                      ),
                                  onTap: () => context.push(
                                    AppRoutes.editHabit(habit.id),
                                  ),
                                  onToggleCompletion: () =>
                                      _handleToggleCompletion(
                                        habit: habit,
                                        currentResult: perHabitStats[habit.id],
                                        today: today,
                                      ),
                                  onArchiveOrRestore: () =>
                                      HabitUiActions.toggleArchiveHabit(
                                        context: context,
                                        ref: ref,
                                        habit: habit,
                                      ),
                                  onDelete: () =>
                                      HabitUiActions.confirmAndDeleteHabit(
                                        context: context,
                                        ref: ref,
                                        habit: habit,
                                      ),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (Object error, StackTrace _) => SectionCard(
                      borderColor: tokens.coral,
                      child: Column(
                        children: <Widget>[
                          Text(
                            'Failed to load habits from local database.',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () =>
                                ref.invalidate(activeHabitsProvider),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (archivedHabits.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppConstants.spacingLg),
                    InkWell(
                      onTap: () {
                        setState(() => _showArchived = !_showArchived);
                      },
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSm,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Archived Habits (${archivedHabits.length})',
                              style: textTheme.titleMedium?.copyWith(
                                color: tokens.textSecondary,
                              ),
                            ),
                            Icon(
                              _showArchived
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              color: tokens.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showArchived) ...<Widget>[
                      const SizedBox(height: AppConstants.spacingSm),
                      ...archivedHabits.map(
                        (Habit habit) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppConstants.spacingSm,
                          ),
                          child: HabitCard(
                            habit: habit,
                            streakResult: perHabitStats[habit.id],
                            onTap: () =>
                                context.push(AppRoutes.editHabit(habit.id)),
                            onArchiveOrRestore: () =>
                                HabitUiActions.toggleArchiveHabit(
                                  context: context,
                                  ref: ref,
                                  habit: habit,
                                ),
                            onDelete: () =>
                                HabitUiActions.confirmAndDeleteHabit(
                                  context: context,
                                  ref: ref,
                                  habit: habit,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newHabit),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Habit',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.tokens,
    required this.completedCount,
    required this.scheduledCount,
    required this.totalActiveCount,
  });

  final HabitOnThemeTokens tokens;
  final int completedCount;
  final int scheduledCount;
  final int totalActiveCount;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double ratio = scheduledCount == 0
        ? 0.0
        : (completedCount / scheduledCount).clamp(0.0, 1.0);
    final int percent = (ratio * 100).round();

    final String helperText;
    if (totalActiveCount == 0) {
      helperText = 'Add your first habit below to start building your routine.';
    } else if (scheduledCount == 0) {
      helperText = 'No habits scheduled today — enjoy your rest day.';
    } else if (completedCount == scheduledCount) {
      helperText = 'Every scheduled habit for today is locked in!';
    } else {
      helperText =
          'Tap the check button on any scheduled habit to mark it done.';
    }

    return SectionCard(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      borderColor: AppColors.primary.withValues(alpha: 0.45),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          AppColors.primary.withValues(alpha: 0.24),
          tokens.surface,
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Today's Progress",
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$completedCount of $scheduledCount completed',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(helperText, style: textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingMd),
          SizedBox(
            width: 70,
            height: 70,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double animatedRatio, Widget? _) {
                return Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: CircularProgressIndicator(
                        value: animatedRatio,
                        strokeWidth: 7,
                        backgroundColor: tokens.surfaceElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          tokens.accentLime,
                        ),
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingAlarmCard extends StatelessWidget {
  const _UpcomingAlarmCard({
    required this.tokens,
    required this.activeHabits,
    required this.now,
    required this.today,
    required this.mappingsByHabit,
    required this.permissionState,
    required this.onFixPermissions,
  });

  final HabitOnThemeTokens tokens;
  final List<Habit> activeHabits;
  final DateTime now;
  final LocalDate today;
  final Map<String, HabitAlarmMapping> mappingsByHabit;
  final AlarmPermissionState? permissionState;
  final VoidCallback onFixPermissions;

  ({Habit habit, DateTime triggerUtc})? _findEarliestUpcoming() {
    final DateTime utcNow = now.isUtc ? now : now.toUtc();
    ({Habit habit, DateTime triggerUtc})? best;

    for (final Habit habit in activeHabits) {
      if (!habit.alarmEnabled) continue;
      final HabitAlarmMapping? mapping = mappingsByHabit[habit.id];
      final DateTime? candidate =
          (mapping?.nextTriggerUtc != null &&
              mapping!.nextTriggerUtc!.isAfter(utcNow))
          ? mapping.nextTriggerUtc
          : NextAlarmCalculator.computeNextTriggerUtc(
              now: now,
              timezoneId: habit.timezoneId,
              hour: habit.scheduledHour,
              minute: habit.scheduledMinute,
              weekdaysMask: habit.weekdaysMask,
            );
      if (candidate == null) continue;
      if (best == null || candidate.isBefore(best.triggerUtc)) {
        best = (habit: habit, triggerUtc: candidate);
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Habit> alarmHabits = activeHabits
        .where((Habit h) => h.alarmEnabled)
        .toList();
    final ({Habit habit, DateTime triggerUtc})? nextEntry =
        _findEarliestUpcoming();

    final String subtitle;
    final AlarmDeliveryBadgeInfo badge;
    if (activeHabits.isEmpty) {
      subtitle = 'No active habits scheduled yet';
      badge = AlarmPermissionUi.describeDeliveryMode(
        tokens: tokens,
        alarmEnabled: false,
      );
    } else if (alarmHabits.isEmpty || nextEntry == null) {
      subtitle = 'All active habit alarms are currently disabled';
      badge = AlarmPermissionUi.describeDeliveryMode(
        tokens: tokens,
        alarmEnabled: false,
      );
    } else {
      final Habit next = nextEntry.habit;
      final HabitAlarmMapping? mapping = mappingsByHabit[next.id];
      final String formatted = TimeOfDay(
        hour: next.scheduledHour,
        minute: next.scheduledMinute,
      ).format(context);
      final LocalDate localTriggerDate = LocalDate.fromDateTime(
        nextEntry.triggerUtc.toLocal(),
      );
      final String dayPrefix;
      if (localTriggerDate == today) {
        dayPrefix = 'Today';
      } else if (localTriggerDate == today.addDays(1)) {
        dayPrefix = 'Tomorrow';
      } else {
        dayPrefix = DateFormat('EEE').format(
          DateTime(
            localTriggerDate.year,
            localTriggerDate.month,
            localTriggerDate.day,
          ),
        );
      }
      badge = AlarmPermissionUi.describeDeliveryMode(
        tokens: tokens,
        alarmEnabled: true,
        mode: mapping?.deliveryMode,
      );
      subtitle = '${next.name} • $dayPrefix at $formatted • ${badge.label}';
    }

    final bool showFixAction =
        alarmHabits.isNotEmpty &&
        permissionState != null &&
        permissionState!.isSupported &&
        !permissionState!.canScheduleNativeAlarm;

    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderColor: badge.isFallbackOrError
          ? badge.color.withValues(alpha: 0.45)
          : null,
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: badge.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: Icon(badge.icon, color: badge.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Upcoming Alarm', style: textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
          if (showFixAction)
            TextButton(onPressed: onFixPermissions, child: const Text('Fix')),
        ],
      ),
    );
  }
}
