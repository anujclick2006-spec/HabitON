import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/habit_icons.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';

void main() {
  group('AppTheme', () {
    test('dark preset matches HabitON specification color tokens', () {
      final ThemeData theme = AppTheme.build(AppThemePreference.dark);
      final HabitOnThemeTokens? tokens = theme.extension<HabitOnThemeTokens>();

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(tokens, isNotNull);
      expect(tokens!.surface, AppColors.surface);
      expect(tokens.accentLime, AppColors.accent);
      expect(tokens.coral, AppColors.secondary);
      expect(tokens.textPrimary, AppColors.textPrimary);
    });

    test('midnight and light presets expose distinct surface palettes', () {
      final ThemeData midnight = AppTheme.build(AppThemePreference.midnight);
      final ThemeData light = AppTheme.build(AppThemePreference.light);

      expect(midnight.brightness, Brightness.dark);
      expect(midnight.scaffoldBackgroundColor, AppColors.midnightBackground);
      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, AppColors.lightBackground);
    });
  });

  group('HabitIcons', () {
    test('all habit icon keys are unique and resolve safely', () {
      final Set<String> keys = HabitIcons.options.map((o) => o.key).toSet();
      expect(keys.length, HabitIcons.options.length);
      expect(HabitIcons.resolve('unknown_key'), HabitIcons.options.first.icon);
      expect(HabitIcons.resolve('book'), Icons.menu_book_rounded);
    });
  });
}
