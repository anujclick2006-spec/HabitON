import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/constants/habit_icons.dart';
import 'package:habit_on/core/routing/app_routes.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/features/habits/presentation/completion_providers.dart';
import 'package:habit_on/features/habits/presentation/habit_providers.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/features/statistics/presentation/statistics_providers.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';
import 'package:habit_on/shared/widgets/empty_state_card.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Read-only monthly Calendar & History view backed by effective-dated
/// [HabitScheduleRule] history and persisted [HabitCompletion] records.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late int _visibleYear;
  late int _visibleMonth;
  late LocalDate _selectedDate;
  String? _selectedHabitFilterId;

  @override
  void initState() {
    super.initState();
    final LocalDate today = ref.read(todayLocalDateProvider);
    _visibleYear = today.year;
    _visibleMonth = today.month;
    _selectedDate = today;
  }

  void _changeMonth(int delta, LocalDate today) {
    final DateTime shifted = DateTime(_visibleYear, _visibleMonth + delta, 1);
    setState(() {
      _visibleYear = shifted.year;
      _visibleMonth = shifted.month;
      if (_visibleYear == today.year && _visibleMonth == today.month) {
        _selectedDate = today;
      } else {
        _selectedDate = LocalDate(_visibleYear, _visibleMonth, 1);
      }
    });
  }

  void _jumpToToday(LocalDate today) {
    setState(() {
      _visibleYear = today.year;
      _visibleMonth = today.month;
      _selectedDate = today;
    });
  }

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final LocalDate today = ref.watch(todayLocalDateProvider);
    final StatisticsCalculator statsCalculator = ref.watch(
      statisticsCalculatorProvider,
    );
    final StreakCalculator streakCalculator = ref.watch(
      streakCalculatorProvider,
    );

    final AsyncValue<List<Habit>> habitsAsync = ref.watch(allHabitsProvider);
    final AsyncValue<List<HabitScheduleRule>> rulesAsync = ref.watch(
      allScheduleHistoryProvider,
    );
    final AsyncValue<List<HabitCompletion>> completionsAsync = ref.watch(
      allCompletionsProvider,
    );

    final bool hasError =
        habitsAsync.hasError ||
        rulesAsync.hasError ||
        completionsAsync.hasError;
    final List<Habit>? allHabits = habitsAsync.value;
    final List<HabitScheduleRule>? allRules = rulesAsync.value;
    final List<HabitCompletion>? allCompletions = completionsAsync.value;
    final bool isLoading =
        allHabits == null || allRules == null || allCompletions == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar & History'),
        actions: <Widget>[
          if (_visibleYear != today.year || _visibleMonth != today.month)
            TextButton(
              onPressed: () => _jumpToToday(today),
              child: const Text('Today'),
            ),
        ],
      ),
      body: SafeArea(
        child: hasError
            ? Padding(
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
                          'Unable to load historical completion data.',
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
              )
            : isLoading
            ? const Center(child: CircularProgressIndicator())
            : allHabits.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                children: <Widget>[
                  EmptyStateCard(
                    icon: Icons.event_available_rounded,
                    title: 'No habit history yet',
                    message:
                        'Create a habit first. Completed, missed, and unscheduled dates will populate automatically using historical schedules.',
                    actionLabel: 'Create First Habit',
                    onAction: () => context.push(AppRoutes.newHabit),
                  ),
                ],
              )
            : _buildLoadedBody(
                context: context,
                tokens: tokens,
                textTheme: textTheme,
                today: today,
                allHabits: allHabits,
                allRules: allRules,
                allCompletions: allCompletions,
                statsCalculator: statsCalculator,
                streakCalculator: streakCalculator,
              ),
      ),
    );
  }

  Widget _buildLoadedBody({
    required BuildContext context,
    required HabitOnThemeTokens tokens,
    required TextTheme textTheme,
    required LocalDate today,
    required List<Habit> allHabits,
    required List<HabitScheduleRule> allRules,
    required List<HabitCompletion> allCompletions,
    required StatisticsCalculator statsCalculator,
    required StreakCalculator streakCalculator,
  }) {
    final List<Habit> filteredHabits = _selectedHabitFilterId == null
        ? allHabits
        : allHabits.where((Habit h) => h.id == _selectedHabitFilterId).toList();
    if (_selectedHabitFilterId != null && filteredHabits.isEmpty) {
      _selectedHabitFilterId = null;
    }

    final Map<String, List<HabitScheduleRule>> rulesByHabit =
        <String, List<HabitScheduleRule>>{};
    for (final HabitScheduleRule rule in allRules) {
      rulesByHabit
          .putIfAbsent(rule.habitId, () => <HabitScheduleRule>[])
          .add(rule);
    }

    final Map<String, Set<LocalDate>> completedByHabit =
        <String, Set<LocalDate>>{};
    for (final HabitCompletion completion in allCompletions) {
      completedByHabit
          .putIfAbsent(completion.habitId, () => <LocalDate>{})
          .add(completion.localDate);
    }

    final MonthlyCompletionSummary monthSummary = statsCalculator
        .computeMonthlySummary(
          habits: filteredHabits,
          rulesByHabit: rulesByHabit,
          completedByHabit: completedByHabit,
          today: today,
          year: _visibleYear,
          month: _visibleMonth,
        );

    final DateTime visibleFirstDay = DateTime(_visibleYear, _visibleMonth, 1);
    final int leadingEmptyCells = visibleFirstDay.weekday - DateTime.monday;
    final int totalCells = leadingEmptyCells + monthSummary.days.length;
    final String monthTitle = DateFormat('MMMM yyyy').format(visibleFirstDay);

    final List<_HistoricalHabitRowData> selectedDateRows =
        _evaluateSelectedDate(
          habits: filteredHabits,
          rulesByHabit: rulesByHabit,
          completedByHabit: completedByHabit,
          selectedDate: _selectedDate,
          today: today,
          streakCalculator: streakCalculator,
        );

    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              FilterChip(
                label: const Text('All Habits'),
                selected: _selectedHabitFilterId == null,
                onSelected: (_) =>
                    setState(() => _selectedHabitFilterId = null),
              ),
              ...allHabits.map((Habit habit) {
                final bool selected = _selectedHabitFilterId == habit.id;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    avatar: CircleAvatar(
                      backgroundColor: Color(habit.colorValue),
                      radius: 6,
                    ),
                    label: Text(habit.name),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedHabitFilterId = selected ? null : habit.id;
                      });
                    },
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        SectionCard(
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => _changeMonth(-1, today),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        Text(
                          monthTitle,
                          style: textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          '${monthSummary.totalCompleted}/${monthSummary.totalScheduled} completed (${monthSummary.completionPercentage.round()}%)',
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => _changeMonth(1, today),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingSm),
              Row(
                children: const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map(
                      (String day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                child: GridView.builder(
                  key: ValueKey<String>(
                    '$_visibleYear-$_visibleMonth-${_selectedHabitFilterId ?? 'all'}',
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalCells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 0.9,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    if (index < leadingEmptyCells) {
                      return const SizedBox.shrink();
                    }
                    final DailyCompletionSummary summary =
                        monthSummary.days[index - leadingEmptyCells];
                    final LocalDate date = summary.date;
                    final bool isToday = date == today;
                    final bool isSelected = date == _selectedDate;
                    final bool isFuture = date > today;

                    final Color? dotColor;
                    if (isFuture || summary.scheduledCount == 0) {
                      dotColor = null;
                    } else if (summary.completedCount ==
                        summary.scheduledCount) {
                      dotColor = tokens.accentLime;
                    } else if (summary.completedCount > 0) {
                      dotColor = AppColors.primaryLight;
                    } else if (isToday) {
                      dotColor = AppColors.cyan;
                    } else {
                      dotColor = tokens.coral;
                    }

                    final Color bgColor = isSelected
                        ? AppColors.primary.withValues(alpha: 0.28)
                        : (isFuture
                              ? tokens.surfaceElevated.withValues(alpha: 0.45)
                              : tokens.surfaceElevated);
                    final Color borderColor = isSelected
                        ? tokens.accentLime
                        : (isToday ? AppColors.primaryLight : tokens.border);

                    return InkWell(
                      onTap: () => setState(() => _selectedDate = date),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: borderColor,
                            width: isSelected ? 2 : (isToday ? 1.5 : 1),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 2,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  '${date.day}',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: isSelected
                                        ? tokens.accentLime
                                        : (isFuture
                                              ? tokens.textSecondary.withValues(
                                                  alpha: 0.55,
                                                )
                                              : tokens.textPrimary),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                if (dotColor != null)
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: dotColor,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                else
                                  const SizedBox(height: 6),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spacingMd),
        _SelectedDateDetailsSection(
          selectedDate: _selectedDate,
          today: today,
          rows: selectedDateRows,
          hasAnyCompletionsEver: allCompletions.isNotEmpty,
        ),
      ],
    );
  }

  List<_HistoricalHabitRowData> _evaluateSelectedDate({
    required List<Habit> habits,
    required Map<String, List<HabitScheduleRule>> rulesByHabit,
    required Map<String, Set<LocalDate>> completedByHabit,
    required LocalDate selectedDate,
    required LocalDate today,
    required StreakCalculator streakCalculator,
  }) {
    final List<_HistoricalHabitRowData> rows = <_HistoricalHabitRowData>[];

    for (final Habit habit in habits) {
      if (selectedDate < habit.createdLocalDate) {
        continue;
      }
      final Set<LocalDate> completedDates =
          completedByHabit[habit.id] ?? const <LocalDate>{};
      if (habit.isArchived) {
        LocalDate archiveCutoff = TimezoneHelper.resolveInstant(
          habit.updatedAtUtc,
          timezoneId: habit.timezoneId,
        ).localDate;
        for (final LocalDate d in completedDates) {
          if (d > archiveCutoff) archiveCutoff = d;
        }
        if (selectedDate > archiveCutoff) {
          continue;
        }
      }

      final List<HabitScheduleRule> rules =
          rulesByHabit[habit.id] ?? const <HabitScheduleRule>[];
      final List<HabitScheduleRule> sorted = List<HabitScheduleRule>.from(rules)
        ..sort(
          (HabitScheduleRule a, HabitScheduleRule b) =>
              a.effectiveFromDate.compareTo(b.effectiveFromDate),
        );
      final HabitScheduleRule? effectiveRule = streakCalculator
          .effectiveRuleForDate(
            habit: habit,
            sortedRules: sorted,
            date: selectedDate,
          );

      final DayHabitStatus status = streakCalculator.statusForDate(
        habit: habit,
        scheduleHistory: rules,
        completedDates: completedDates,
        date: selectedDate,
        today: today,
      );

      rows.add(
        _HistoricalHabitRowData(
          habit: habit,
          status: status,
          effectiveHour: effectiveRule?.scheduledHour ?? habit.scheduledHour,
          effectiveMinute:
              effectiveRule?.scheduledMinute ?? habit.scheduledMinute,
          effectiveWeekdaysMask:
              effectiveRule?.weekdaysMask ?? habit.weekdaysMask,
        ),
      );
    }

    return rows;
  }
}

class _HistoricalHabitRowData {
  const _HistoricalHabitRowData({
    required this.habit,
    required this.status,
    required this.effectiveHour,
    required this.effectiveMinute,
    required this.effectiveWeekdaysMask,
  });

  final Habit habit;
  final DayHabitStatus status;
  final int effectiveHour;
  final int effectiveMinute;
  final int effectiveWeekdaysMask;
}

class _SelectedDateDetailsSection extends StatelessWidget {
  const _SelectedDateDetailsSection({
    required this.selectedDate,
    required this.today,
    required this.rows,
    required this.hasAnyCompletionsEver,
  });

  final LocalDate selectedDate;
  final LocalDate today;
  final List<_HistoricalHabitRowData> rows;
  final bool hasAnyCompletionsEver;

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formattedDate = DateFormat(
      'EEEE, MMM d, y',
    ).format(DateTime(selectedDate.year, selectedDate.month, selectedDate.day));

    final int completedCount = rows
        .where((r) => r.status == DayHabitStatus.completed)
        .length;
    final int scheduledCount = rows
        .where(
          (r) =>
              r.status == DayHabitStatus.completed ||
              r.status == DayHabitStatus.missed ||
              r.status == DayHabitStatus.pending,
        )
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(formattedDate, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      selectedDate > today
                          ? 'Future date • scheduled habits shown in preview'
                          : scheduledCount == 0
                          ? 'No habits scheduled on this date'
                          : '$completedCount of $scheduledCount scheduled habits completed (read-only)',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.lock_clock_outlined,
                size: 18,
                color: tokens.textSecondary,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        if (rows.isEmpty)
          EmptyStateCard(
            icon: Icons.event_busy_rounded,
            title: 'No habits active on this date',
            message: hasAnyCompletionsEver
                ? 'None of your habits were active on $formattedDate.'
                : 'Habits created on or before a calendar date appear here with their effective schedule.',
          )
        else
          ...rows.map((_HistoricalHabitRowData row) {
            final Color habitColor = Color(row.habit.colorValue);
            final String timeText = TimeOfDay(
              hour: row.effectiveHour,
              minute: row.effectiveMinute,
            ).format(context);
            final String scheduleLabel = WeekdayMask.formatSummary(
              row.effectiveWeekdaysMask,
            );
            final (
              String statusLabel,
              Color statusColor,
              IconData statusIcon,
            ) = switch (row.status) {
              DayHabitStatus.completed => (
                'Completed',
                tokens.accentLime,
                Icons.check_circle_rounded,
              ),
              DayHabitStatus.missed => (
                'Missed',
                tokens.coral,
                Icons.cancel_outlined,
              ),
              DayHabitStatus.pending => (
                'Pending today',
                AppColors.primaryLight,
                Icons.schedule_rounded,
              ),
              DayHabitStatus.unscheduled => (
                'Rest day',
                tokens.textSecondary,
                Icons.hotel_class_outlined,
              ),
              DayHabitStatus.future => (
                'Upcoming',
                tokens.textSecondary,
                Icons.upcoming_outlined,
              ),
            };

            return Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),
              child: SectionCard(
                borderColor: row.status == DayHabitStatus.completed
                    ? tokens.accentLime.withValues(alpha: 0.45)
                    : row.status == DayHabitStatus.missed
                    ? tokens.coral.withValues(alpha: 0.40)
                    : null,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: habitColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSm,
                        ),
                      ),
                      child: Icon(
                        HabitIcons.resolve(row.habit.iconKey),
                        color: habitColor,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            row.habit.name,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$timeText • $scheduleLabel',
                            style: textTheme.bodySmall?.copyWith(
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.42),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(statusIcon, size: 14, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: textTheme.labelMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
