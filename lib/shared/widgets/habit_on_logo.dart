import 'package:flutter/material.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';

/// Distinctive HabitON geometric badge combining an electric purple shell,
/// neon lime pulse ring, and bold check-bolt mark.
class HabitOnLogo extends StatelessWidget {
  const HabitOnLogo({
    super.key,
    this.size = 76,
    this.showWordmark = true,
    this.showShadow = true,
  });

  final double size;
  final bool showWordmark;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[AppColors.primary, AppColors.primaryDark],
            ),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.7),
              width: size < 40 ? 1.5 : 2.2,
            ),
            boxShadow: showShadow
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Center(
            child: Icon(
              Icons.alarm_on_rounded,
              size: size * 0.52,
              color: AppColors.accent,
            ),
          ),
        ),
        if (showWordmark) ...<Widget>[
          const SizedBox(height: AppConstants.spacingMd),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Habit',
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'ON',
                    style: textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
