import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/database/database_provider.dart';
import 'package:habit_on/shared/models/habit.dart';

/// Persistence contract for application preferences stored in SQLite.
abstract interface class PreferencesRepository {
  Stream<AppPreferencesData> watchPreferences();
  Future<AppPreferencesData> getPreferences();
  Future<void> setOnboardingCompleted(bool completed);
  Future<void> setThemePreference(AppThemePreference preference);
  Future<void> setDefaultSnoozeMinutes(int minutes);
  Future<void> setNotificationsEnabled(bool enabled);
}

/// Drift/SQLite implementation of [PreferencesRepository].
class DriftPreferencesRepository implements PreferencesRepository {
  DriftPreferencesRepository({
    required AppDatabase database,
    required Clock clock,
  }) : _db = database,
       _clock = clock;

  final AppDatabase _db;
  final Clock _clock;

  static const int _singletonRowId = 1;

  @override
  Stream<AppPreferencesData> watchPreferences() {
    final drift.SimpleSelectStatement<$AppPreferencesTable, AppPreferenceRow>
    query = _db.select(_db.appPreferences)
      ..where(($AppPreferencesTable t) => t.id.equals(_singletonRowId));
    return query.watchSingleOrNull().map((AppPreferenceRow? row) {
      if (row == null) {
        return AppPreferencesData(
          onboardingCompleted: false,
          themePreference: AppThemePreference.dark,
          defaultSnoozeMinutes: AppConstants.defaultSnoozeMinutes,
          notificationsEnabled: true,
          updatedAtUtc: _clock.now().toUtc(),
        );
      }
      return _mapRow(row);
    });
  }

  @override
  Future<AppPreferencesData> getPreferences() async {
    try {
      final AppPreferenceRow? row =
          await (_db.select(_db.appPreferences)..where(
                ($AppPreferencesTable t) => t.id.equals(_singletonRowId),
              ))
              .getSingleOrNull();
      if (row == null) {
        return AppPreferencesData(
          onboardingCompleted: false,
          themePreference: AppThemePreference.dark,
          defaultSnoozeMinutes: AppConstants.defaultSnoozeMinutes,
          notificationsEnabled: true,
          updatedAtUtc: _clock.now().toUtc(),
        );
      }
      return _mapRow(row);
    } catch (error, stackTrace) {
      AppLogger.error(
        'PreferencesRepository',
        'Failed loading preferences',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to read application preferences.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) {
    return _updateRow(
      AppPreferencesCompanion(
        onboardingCompleted: drift.Value<bool>(completed),
      ),
    );
  }

  @override
  Future<void> setThemePreference(AppThemePreference preference) {
    return _updateRow(
      AppPreferencesCompanion(
        themePreference: drift.Value<String>(preference.name),
      ),
    );
  }

  @override
  Future<void> setDefaultSnoozeMinutes(int minutes) {
    if (!AppConstants.snoozeDurationsMinutes.contains(minutes)) {
      throw const ValidationException(
        'Default snooze duration must be either 5 or 10 minutes.',
      );
    }
    return _updateRow(
      AppPreferencesCompanion(defaultSnoozeMinutes: drift.Value<int>(minutes)),
    );
  }

  @override
  Future<void> setNotificationsEnabled(bool enabled) {
    return _updateRow(
      AppPreferencesCompanion(notificationsEnabled: drift.Value<bool>(enabled)),
    );
  }

  Future<void> _updateRow(AppPreferencesCompanion companion) async {
    final int nowUtcMs = _clock.now().toUtc().millisecondsSinceEpoch;
    try {
      await _db.transaction<void>(() async {
        final int updated =
            await (_db.update(_db.appPreferences)..where(
                  ($AppPreferencesTable t) => t.id.equals(_singletonRowId),
                ))
                .write(
                  companion.copyWith(updatedAtUtc: drift.Value<int>(nowUtcMs)),
                );
        if (updated == 0) {
          await _db
              .into(_db.appPreferences)
              .insert(
                AppPreferencesCompanion.insert(
                  id: const drift.Value<int>(_singletonRowId),
                  onboardingCompleted: companion.onboardingCompleted,
                  themePreference: companion.themePreference,
                  defaultSnoozeMinutes: companion.defaultSnoozeMinutes,
                  notificationsEnabled: companion.notificationsEnabled,
                  updatedAtUtc: nowUtcMs,
                ),
              );
        }
      });
    } catch (error, stackTrace) {
      AppLogger.error(
        'PreferencesRepository',
        'Failed updating preferences',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to save application preferences.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  AppPreferencesData _mapRow(AppPreferenceRow row) {
    final AppThemePreference theme = AppThemePreference.values.firstWhere(
      (AppThemePreference p) => p.name == row.themePreference,
      orElse: () => AppThemePreference.dark,
    );
    return AppPreferencesData(
      onboardingCompleted: row.onboardingCompleted,
      themePreference: theme,
      defaultSnoozeMinutes: row.defaultSnoozeMinutes,
      notificationsEnabled: row.notificationsEnabled,
      updatedAtUtc: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAtUtc,
        isUtc: true,
      ),
    );
  }
}

/// Riverpod provider exposing [PreferencesRepository].
final Provider<PreferencesRepository> preferencesRepositoryProvider =
    Provider<PreferencesRepository>((Ref ref) {
      return DriftPreferencesRepository(
        database: ref.watch(appDatabaseProvider),
        clock: ref.watch(clockProvider),
      );
    });
