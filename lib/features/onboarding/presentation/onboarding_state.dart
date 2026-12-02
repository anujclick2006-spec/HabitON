import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/shared/models/habit.dart';

/// Reactive stream of persisted application preferences from SQLite.
final StreamProvider<AppPreferencesData> appPreferencesProvider =
    StreamProvider<AppPreferencesData>((Ref ref) {
      return ref.watch(preferencesRepositoryProvider).watchPreferences();
    });

/// Convenience selector for active [AppThemePreference].
final Provider<AppThemePreference> activeThemePreferenceProvider =
    Provider<AppThemePreference>((Ref ref) {
      final AsyncValue<AppPreferencesData> prefs = ref.watch(
        appPreferencesProvider,
      );
      return prefs.value?.themePreference ?? AppThemePreference.dark;
    });

/// Convenience selector for persisted default snooze duration (5 or 10 minutes).
final Provider<int> persistedDefaultSnoozeMinutesProvider = Provider<int>((
  Ref ref,
) {
  final AsyncValue<AppPreferencesData> prefs = ref.watch(
    appPreferencesProvider,
  );
  return prefs.value?.defaultSnoozeMinutes ?? AppConstants.defaultSnoozeMinutes;
});

/// Configurable splash transition delay (overridable in widget tests).
final Provider<Duration> splashDelayProvider = Provider<Duration>(
  (Ref ref) => const Duration(milliseconds: 900),
);
