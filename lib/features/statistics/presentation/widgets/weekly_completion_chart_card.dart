import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Monday-to-Sunday bar chart summarizing daily scheduled habit completions.
class WeeklyCompletionChartCard extends StatelessWidget {
  const WeeklyCompletionChartCard({
    super.key,
    required this.summary,
    required this.today,
  });

  final WeeklyCompletionSummary summary;
  final LocalDate today;

  static const List<String> _dayLetters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final String rangeText =
        '${DateFormat('MMM d').format(DateTime(summary.startDate.year, summary.startDate.month, summary.startDate.day))} – '
        '${DateFormat('MMM d').format(DateTime(summary.endDate.year, summary.endDate.month, summary.endDate.day))}';
    final int overallPct = summary.completionPercentage.round();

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
                    Text('Weekly Completion', style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '$rangeText • ${summary.totalCompleted} of ${summary.totalScheduled} completed',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: tokens.accentLime.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  border: Border.all(
                    color: tokens.accentLime.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  '$overallPct%',
                  style: textTheme.labelLarge?.copyWith(
                    color: tokens.accentLime,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingLg),
          SizedBox(
            height: 158,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List<Widget>.generate(summary.days.length, (int index) {
                final DailyCompletionSummary day = summary.days[index];
                final bool isToday = day.date == today;
                final bool isFuture = day.date > today;
                final bool hasScheduled = day.scheduledCount > 0;
                final int pct = day.completionRate.round();
                final double ratio = hasScheduled
                    ? (day.completedCount / day.scheduledCount).clamp(0.0, 1.0)
                    : 0.0;

                final Color barColor;
                if (isFuture || !hasScheduled) {
                  barColor = tokens.surfaceElevated;
                } else if (day.completedCount == day.scheduledCount) {
                  barColor = tokens.accentLime;
                } else if (day.completedCount > 0) {
                  barColor = AppColors.primaryLight;
                } else if (isToday) {
                  barColor = AppColors.primary.withValues(alpha: 0.45);
                } else {
                  barColor = tokens.coral.withValues(alpha: 0.72);
                }

                final String topLabel = isFuture
                    ? '–'
                    : hasScheduled
                    ? '${day.completedCount}/${day.scheduledCount}'
                    : 'Off';

                final String pctLabel = !isFuture && hasScheduled
                    ? '$pct%'
                    : '';

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          topLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: hasScheduled && !isFuture
                                ? tokens.textPrimary
                                : tokens.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: LayoutBuilder(
                              builder:
                                  (
                                    BuildContext context,
                                    BoxConstraints constraints,
                                  ) {
                                    final double maxHeight =
                                        constraints.maxHeight;
                                    final double targetHeight = isFuture
                                        ? 10
                                        : !hasScheduled
                                        ? 14
                                        : (maxHeight * ratio).clamp(
                                            14.0,
                                            maxHeight,
                                          );
                                    return Container(
                                      width: 24,
                                      height: maxHeight,
                                      alignment: Alignment.bottomCenter,
                                      decoration: BoxDecoration(
                                        color: tokens.surfaceElevated
                                            .withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: targetHeight,
                                        ),
                                        duration: Duration(
                                          milliseconds: 300 + (index * 35),
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder:
                                            (
                                              BuildContext context,
                                              double animatedHeight,
                                              Widget? _,
                                            ) {
                                              return Container(
                                                width: 24,
                                                height: animatedHeight,
                                                decoration: BoxDecoration(
                                                  color: barColor,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: isToday
                                                      ? Border.all(
                                                          color:
                                                              tokens.accentLime,
                                                          width: 1.5,
                                                        )
                                                      : null,
                                                ),
                                              );
                                            },
                                      ),
                                    );
                                  },
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: isToday
                              ? BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.25,
                                  ),
                                  shape: BoxShape.circle,
                                )
                              : null,
                          child: Text(
                            _dayLetters[index],
                            style: textTheme.labelMedium?.copyWith(
                              color: isToday
                                  ? tokens.accentLime
                                  : tokens.textSecondary,
                              fontWeight: isToday
                                  ? FontWeight.w900
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 14,
                          child: Text(
                            pctLabel,
                            maxLines: 1,
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
