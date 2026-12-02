import 'package:flutter/material.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';

/// Semantic theme tokens attached to [ThemeData.extensions].
@immutable
class HabitOnThemeTokens extends ThemeExtension<HabitOnThemeTokens> {
  const HabitOnThemeTokens({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.accentLime,
    required this.onAccentLime,
    required this.coral,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.warning,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color accentLime;
  final Color onAccentLime;
  final Color coral;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color warning;

  static const HabitOnThemeTokens dark = HabitOnThemeTokens(
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceElevated: AppColors.surfaceElevated,
    border: AppColors.border,
    accentLime: AppColors.accent,
    onAccentLime: Color(0xFF0F172A),
    coral: AppColors.secondary,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    success: AppColors.success,
    warning: AppColors.warning,
  );

  static const HabitOnThemeTokens midnight = HabitOnThemeTokens(
    background: AppColors.midnightBackground,
    surface: AppColors.midnightSurface,
    surfaceElevated: AppColors.midnightSurfaceElevated,
    border: Color(0xFF283548),
    accentLime: AppColors.accent,
    onAccentLime: Color(0xFF0F172A),
    coral: AppColors.secondary,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    success: AppColors.success,
    warning: AppColors.warning,
  );

  static const HabitOnThemeTokens light = HabitOnThemeTokens(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceElevated: AppColors.lightSurfaceElevated,
    border: AppColors.lightBorder,
    accentLime: Color(0xFF65A30D),
    onAccentLime: Colors.white,
    coral: Color(0xFFE11D48),
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
  );

  @override
  HabitOnThemeTokens copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? accentLime,
    Color? onAccentLime,
    Color? coral,
    Color? textPrimary,
    Color? textSecondary,
    Color? success,
    Color? warning,
  }) {
    return HabitOnThemeTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      accentLime: accentLime ?? this.accentLime,
      onAccentLime: onAccentLime ?? this.onAccentLime,
      coral: coral ?? this.coral,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  HabitOnThemeTokens lerp(
    covariant ThemeExtension<HabitOnThemeTokens>? other,
    double t,
  ) {
    if (other is! HabitOnThemeTokens) return this;
    return HabitOnThemeTokens(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      accentLime: Color.lerp(accentLime, other.accentLime, t)!,
      onAccentLime: Color.lerp(onAccentLime, other.onAccentLime, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

/// Convenience accessor for [HabitOnThemeTokens] on [BuildContext].
extension HabitOnThemeContext on BuildContext {
  HabitOnThemeTokens get habitTokens =>
      Theme.of(this).extension<HabitOnThemeTokens>() ?? HabitOnThemeTokens.dark;
}

/// Builds Material 3 [ThemeData] instances for HabitON theme presets.
abstract final class AppTheme {
  static ThemeData build(AppThemePreference preference) {
    return switch (preference) {
      AppThemePreference.dark => _createTheme(
        brightness: Brightness.dark,
        tokens: HabitOnThemeTokens.dark,
      ),
      AppThemePreference.midnight => _createTheme(
        brightness: Brightness.dark,
        tokens: HabitOnThemeTokens.midnight,
      ),
      AppThemePreference.light => _createTheme(
        brightness: Brightness.light,
        tokens: HabitOnThemeTokens.light,
      ),
    };
  }

  static ThemeData _createTheme({
    required Brightness brightness,
    required HabitOnThemeTokens tokens,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final Color primaryColor = isDark
        ? AppColors.primary
        : const Color(0xFF6D28D9);

    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: isDark
          ? AppColors.primaryDark
          : const Color(0xFFEDE9FE),
      onPrimaryContainer: isDark
          ? AppColors.textPrimary
          : const Color(0xFF4C1D95),
      secondary: tokens.accentLime,
      onSecondary: tokens.onAccentLime,
      secondaryContainer: isDark
          ? const Color(0xFF283618)
          : const Color(0xFFECFCCB),
      onSecondaryContainer: isDark
          ? tokens.accentLime
          : const Color(0xFF365314),
      tertiary: tokens.coral,
      onTertiary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.border,
      outlineVariant: tokens.border.withValues(alpha: 0.55),
      surfaceContainerHighest: tokens.surfaceElevated,
    );

    final TextTheme textTheme = _buildTextTheme(tokens);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Roboto',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.background,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          side: BorderSide(color: tokens.border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.textPrimary,
          minimumSize: const Size(0, 50),
          side: BorderSide(color: tokens.border),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceElevated,
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        labelStyle: textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: tokens.accentLime, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: primaryColor.withValues(alpha: isDark ? 0.25 : 0.14),
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? tokens.textPrimary : tokens.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark ? tokens.accentLime : primaryColor)
                : tokens.textSecondary,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.accentLime,
        foregroundColor: tokens.onAccentLime,
        elevation: 1.5,
        highlightElevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: tokens.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          side: BorderSide(color: tokens.border),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(HabitOnThemeTokens tokens) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 34,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.9,
        height: 1.1,
        color: tokens.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.15,
        color: tokens.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        height: 1.2,
        color: tokens.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: tokens.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: tokens.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: tokens.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: tokens.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: tokens.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: tokens.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: tokens.textSecondary,
      ),
    );
  }
}
