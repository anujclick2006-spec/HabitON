import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/data/database/tables.dart';

part 'app_database.g.dart';

/// Primary local SQLite database for HabitON powered by Drift.
@DriftDatabase(
  tables: <Type>[
    Habits,
    HabitScheduleHistory,
    HabitCompletions,
    HabitAlarmMappings,
    AppPreferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openProductionDatabase());

  static const int currentSchemaVersion = 1;

  static QueryExecutor _openProductionDatabase() {
    return driftDatabase(name: 'habit_on');
  }

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _ensureDefaultPreferencesRow();
      if (details.wasCreated) {
        AppLogger.info(
          'AppDatabase',
          'Created HabitON SQLite database (v${details.versionNow})',
        );
      } else if (details.hadUpgrade) {
        AppLogger.info(
          'AppDatabase',
          'Upgraded HabitON SQLite database (${details.versionBefore} -> ${details.versionNow})',
        );
      }
    },
    onCreate: (Migrator m) async {
      await m.createAll();
      await _ensureDefaultPreferencesRow();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      await runUpgrade(m, from, to);
    },
  );

  /// Structured schema migration entrypoint supporting deterministic upgrades.
  @visibleForTesting
  Future<void> runUpgrade(Migrator m, int from, int to) async {
    if (from < 1) {
      await m.createAll();
    }
    await _ensureDefaultPreferencesRow();
  }

  Future<void> _ensureDefaultPreferencesRow() async {
    await into(appPreferences).insert(
      AppPreferencesCompanion.insert(
        id: const Value<int>(1),
        onboardingCompleted: const Value<bool>(false),
        themePreference: Value<String>(AppThemePreference.dark.name),
        defaultSnoozeMinutes: const Value<int>(
          AppConstants.defaultSnoozeMinutes,
        ),
        notificationsEnabled: const Value<bool>(true),
        updatedAtUtc: DateTime.now().toUtc().millisecondsSinceEpoch,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }
}
