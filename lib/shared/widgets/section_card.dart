import 'package:flutter/material.dart';

import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/theme/app_theme.dart';

/// Rounded elevated card container consistent across all HabitON screens.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.spacingMd),
    this.borderColor,
    this.gradient,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final BorderRadius radius = BorderRadius.circular(AppConstants.radiusMd);

    final Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? tokens.surface : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? tokens.border, width: 1),
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
  }
}
