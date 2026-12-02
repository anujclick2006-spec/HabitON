import 'package:flutter/material.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/constants/habit_icons.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Card displaying a persisted habit's identity, schedule, live streak, and completion action.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.onTap,
    required this.onArchiveOrRestore,
    required this.onDelete,
    this.streakResult,
    this.alarmDeliveryMode,
    this.isScheduledTodayFallback = true,
    this.onToggleCompletion,
  });

  final Habit habit;
  final HabitStreakResult? streakResult;
  final AlarmDeliveryMode? alarmDeliveryMode;
  final bool isScheduledTodayFallback;
  final VoidCallback onTap;
  final VoidCallback? onToggleCompletion;
  final VoidCallback onArchiveOrRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color habitColor = Color(habit.colorValue);
    final String formattedTime = TimeOfDay(
      hour: habit.scheduledHour,
      minute: habit.scheduledMinute,
    ).format(context);

    final TodayHabitStatus status =
        streakResult?.todayStatus ??
        (isScheduledTodayFallback
            ? TodayHabitStatus.pending
            : TodayHabitStatus.unscheduled);
    final int currentStreak = streakResult?.currentStreak ?? 0;
    final bool isCompletedToday =
        !habit.isArchived && status == TodayHabitStatus.completed;
    final bool isUnscheduledToday =
        !habit.isArchived && status == TodayHabitStatus.unscheduled;

    final Color borderColor;
    if (habit.isArchived) {
      borderColor = tokens.border;
    } else if (isCompletedToday) {
      borderColor = tokens.accentLime.withValues(alpha: 0.7);
    } else {
      borderColor = habitColor.withValues(alpha: 0.35);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isCompletedToday
            ? tokens.accentLime.withValues(alpha: 0.06)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      ),
      child: SectionCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        onTap: onTap,
        borderColor: borderColor,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: habitColor.withValues(
                  alpha: isCompletedToday ? 0.28 : 0.18,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                border: Border.all(color: habitColor.withValues(alpha: 0.45)),
              ),
              child: Icon(
                HabitIcons.resolve(habit.iconKey),
                color: habitColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          habit.name,
                          style: textTheme.titleMedium?.copyWith(
                            color: isCompletedToday
                                ? tokens.textSecondary
                                : tokens.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (habit.description != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      habit.description!,
                      style: textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _InfoChip(
                        icon: Icons.schedule_rounded,
                        label: '$formattedTime • ${habit.scheduleSummary}',
                        color: habitColor,
                      ),
                      if (!habit.isArchived)
                        _AnimatedStreakChip(
                          streak: currentStreak,
                          tokens: tokens,
                        ),
                      if (isCompletedToday)
                        _InfoChip(
                          icon: Icons.check_circle_rounded,
                          label: 'Completed',
                          color: tokens.accentLime,
                        )
                      else if (isUnscheduledToday)
                        _InfoChip(
                          icon: Icons.hotel_class_outlined,
                          label: 'Rest day',
                          color: tokens.textSecondary,
                        ),
                      if (!habit.isArchived && !habit.alarmEnabled)
                        _InfoChip(
                          icon: Icons.alarm_off_rounded,
                          label: 'Alarm off',
                          color: tokens.textSecondary,
                        )
                      else if (!habit.isArchived &&
                          habit.alarmEnabled &&
                          alarmDeliveryMode != null)
                        switch (alarmDeliveryMode!) {
                          AlarmDeliveryMode.nativeAlarm => const _InfoChip(
                            icon: Icons.alarm_on_rounded,
                            label: 'Native alarm',
                            color: AppColors.primaryLight,
                          ),
                          AlarmDeliveryMode.notificationFallback => _InfoChip(
                            icon: Icons.notifications_active_outlined,
                            label: 'Fallback alert',
                            color: tokens.warning,
                          ),
                          AlarmDeliveryMode.permissionDenied ||
                          AlarmDeliveryMode.schedulingError => _InfoChip(
                            icon: Icons.warning_amber_rounded,
                            label: 'Alarm permission off',
                            color: tokens.coral,
                          ),
                          AlarmDeliveryMode.disabled => _InfoChip(
                            icon: Icons.alarm_off_rounded,
                            label: 'Alarm off',
                            color: tokens.textSecondary,
                          ),
                        },
                    ],
                  ),
                ],
              ),
            ),
            if (!habit.isArchived) ...<Widget>[
              const SizedBox(width: 6),
              _CompletionToggleButton(
                habitName: habit.name,
                status: status,
                accentColor: tokens.accentLime,
                onAccentColor: tokens.onAccentLime,
                borderColor: tokens.border,
                mutedColor: tokens.textSecondary,
                onPressed: isUnscheduledToday ? null : onToggleCompletion,
              ),
            ],
            PopupMenuButton<String>(
              tooltip: 'Habit options for ${habit.name}',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: const Size(32, 36),
                padding: EdgeInsets.zero,
              ),
              onSelected: (String action) {
                switch (action) {
                  case 'edit':
                    onTap();
                  case 'archive_toggle':
                    onArchiveOrRestore();
                  case 'delete':
                    onDelete();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.edit_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'archive_toggle',
                  child: Row(
                    children: <Widget>[
                      Icon(
                        habit.isArchived
                            ? Icons.unarchive_rounded
                            : Icons.archive_outlined,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(habit.isArchived ? 'Restore' : 'Archive'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: tokens.coral,
                      ),
                      const SizedBox(width: 10),
                      Text('Delete', style: TextStyle(color: tokens.coral)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletionToggleButton extends StatelessWidget {
  const _CompletionToggleButton({
    required this.habitName,
    required this.status,
    required this.accentColor,
    required this.onAccentColor,
    required this.borderColor,
    required this.mutedColor,
    required this.onPressed,
  });

  final String habitName;
  final TodayHabitStatus status;
  final Color accentColor;
  final Color onAccentColor;
  final Color borderColor;
  final Color mutedColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = status == TodayHabitStatus.completed;
    final bool isUnscheduled = status == TodayHabitStatus.unscheduled;
    final String tooltip = switch (status) {
      TodayHabitStatus.completed => 'Undo completion for $habitName',
      TodayHabitStatus.pending => 'Mark $habitName completed',
      TodayHabitStatus.unscheduled => '$habitName is not scheduled today',
    };

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed == null ? () {} : null,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            child: TweenAnimationBuilder<double>(
              key: ValueKey<TodayHabitStatus>(status),
              tween: Tween<double>(begin: isCompleted ? 0.86 : 1.0, end: 1.0),
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutBack,
              builder: (BuildContext context, double scale, Widget? child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? accentColor : Colors.transparent,
                  border: Border.all(
                    color: isCompleted
                        ? accentColor
                        : (isUnscheduled
                              ? borderColor.withValues(alpha: 0.6)
                              : borderColor),
                    width: 2,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    isUnscheduled ? Icons.remove_rounded : Icons.check_rounded,
                    key: ValueKey<TodayHabitStatus>(status),
                    size: 20,
                    color: isCompleted
                        ? onAccentColor
                        : (isUnscheduled
                              ? mutedColor.withValues(alpha: 0.45)
                              : mutedColor),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedStreakChip extends StatelessWidget {
  const _AnimatedStreakChip({required this.streak, required this.tokens});

  final int streak;
  final HabitOnThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color flameColor = streak > 0
        ? AppColors.secondary
        : tokens.textSecondary;

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(streak),
      tween: Tween<double>(begin: streak > 0 ? 1.18 : 1.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: streak > 0
              ? AppColors.secondary.withValues(alpha: 0.14)
              : tokens.surfaceElevated,
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
          border: Border.all(
            color: streak > 0
                ? AppColors.secondary.withValues(alpha: 0.45)
                : tokens.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.local_fire_department_rounded,
              size: 13,
              color: flameColor,
            ),
            const SizedBox(width: 3),
            Text(
              '${streak}d',
              style: textTheme.labelMedium?.copyWith(
                color: streak > 0 ? tokens.textPrimary : tokens.textSecondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(color: tokens.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
