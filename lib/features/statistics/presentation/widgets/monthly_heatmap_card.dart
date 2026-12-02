import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Calendar-style monthly consistency heatmap differentiating completed,
/// partial, missed, pending today, unscheduled, and future dates.
class MonthlyConsistencyHeatmapCard extends StatelessWidget {
  const MonthlyConsistencyHeatmapCard({
    super.key,
    required this.summary,
    required this.today,
    required this.onOpenHistory,
  });

  final MonthlyCompletionSummary summary;
  final LocalDate today;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final DateTime firstOfMonth = DateTime(summary.year, summary.month, 1);
    final String monthTitle = DateFormat('MMMM yyyy').format(firstOfMonth);
    final int leadingEmptyCells = firstOfMonth.weekday - DateTime.monday;
    final int totalCells = leadingEmptyCells + summary.days.length;
    final int monthPct = summary.completionPercentage.round();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Monthly Consistency', style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '$monthTitle • $monthPct% (${summary.totalCompleted}/${summary.totalScheduled})',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onOpenHistory,
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: const Text('History'),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (String letter) => Expanded(
                    child: Center(
                      child: Text(
                        letter,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemBuilder: (BuildContext context, int index) {
              if (index < leadingEmptyCells) {
                return const SizedBox.shrink();
              }
              final DailyCompletionSummary day =
                  summary.days[index - leadingEmptyCells];
              final bool isFuture = day.date > today;
              final bool isToday = day.date == today;

              final _HeatmapCellVisual visual = _resolveCellVisual(
                tokens: tokens,
                day: day,
                isToday: isToday,
                isFuture: isFuture,
              );

              return Tooltip(
                message: _tooltipForDay(
                  day,
                  isToday: isToday,
                  isFuture: isFuture,
                ),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: visual.fillColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: visual.borderColor,
                      width: isToday ? 1.8 : 1,
                    ),
                  ),
                  child: Text(
                    '${day.date.day}',
                    style: textTheme.labelMedium?.copyWith(
                      color: visual.textColor,
                      fontWeight: isToday ? FontWeight.w900 : FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: <Widget>[
              _LegendDot(
                color: tokens.accentLime.withValues(alpha: 0.35),
                borderColor: tokens.accentLime,
                label: 'Completed',
              ),
              _LegendDot(
                color: AppColors.primaryLight.withValues(alpha: 0.30),
                borderColor: AppColors.primaryLight,
                label: 'Partial',
              ),
              _LegendDot(
                color: tokens.coral.withValues(alpha: 0.25),
                borderColor: tokens.coral,
                label: 'Missed',
              ),
              _LegendDot(
                color: AppColors.primary.withValues(alpha: 0.16),
                borderColor: AppColors.primaryLight,
                label: 'Today pending',
              ),
              _LegendDot(
                color: tokens.surfaceElevated,
                borderColor: tokens.border,
                label: 'Rest / Future',
              ),
            ],
          ),
        ],
      ),
    );
  }

  _HeatmapCellVisual _resolveCellVisual({
    required HabitOnThemeTokens tokens,
    required DailyCompletionSummary day,
    required bool isToday,
    required bool isFuture,
  }) {
    if (isFuture) {
      return _HeatmapCellVisual(
        fillColor: tokens.surfaceElevated.withValues(alpha: 0.35),
        borderColor: tokens.border.withValues(alpha: 0.4),
        textColor: tokens.textSecondary.withValues(alpha: 0.55),
      );
    }
    if (day.scheduledCount == 0) {
      return _HeatmapCellVisual(
        fillColor: tokens.surfaceElevated,
        borderColor: isToday ? AppColors.primaryLight : tokens.border,
        textColor: tokens.textSecondary,
      );
    }
    if (day.completedCount == day.scheduledCount) {
      return _HeatmapCellVisual(
        fillColor: tokens.accentLime.withValues(alpha: 0.32),
        borderColor: isToday
            ? tokens.accentLime
            : tokens.accentLime.withValues(alpha: 0.8),
        textColor: tokens.textPrimary,
      );
    }
    if (day.completedCount > 0) {
      return _HeatmapCellVisual(
        fillColor: AppColors.primaryLight.withValues(alpha: 0.28),
        borderColor: AppColors.primaryLight,
        textColor: tokens.textPrimary,
      );
    }
    if (isToday) {
      return _HeatmapCellVisual(
        fillColor: AppColors.primary.withValues(alpha: 0.20),
        borderColor: AppColors.primaryLight,
        textColor: tokens.textPrimary,
      );
    }
    return _HeatmapCellVisual(
      fillColor: tokens.coral.withValues(alpha: 0.22),
      borderColor: tokens.coral.withValues(alpha: 0.75),
      textColor: tokens.coral,
    );
  }

  String _tooltipForDay(
    DailyCompletionSummary day, {
    required bool isToday,
    required bool isFuture,
  }) {
    final String label = day.date.toIsoString();
    if (isFuture) return '$label • Future date';
    if (day.scheduledCount == 0) return '$label • Unscheduled';
    if (isToday && day.completedCount < day.scheduledCount) {
      return '$label • ${day.completedCount}/${day.scheduledCount} completed (pending today)';
    }
    return '$label • ${day.completedCount}/${day.scheduledCount} completed';
  }
}

class _HeatmapCellVisual {
  const _HeatmapCellVisual({
    required this.fillColor,
    required this.borderColor,
    required this.textColor,
  });

  final Color fillColor;
  final Color borderColor;
  final Color textColor;
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.borderColor,
    required this.label,
  });

  final Color color;
  final Color borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
