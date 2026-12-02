import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/shared/models/habit.dart';

class _MutableClock implements Clock {
  _MutableClock(this._now);
  DateTime _now;

  void setNow(DateTime next) => _now = next;

  @override
  DateTime now() => _now;
}

class _MutableTimezoneService implements TimezoneService {
  _MutableTimezoneService(this._tz);
  String _tz;

  void setTimezone(String next) => _tz = next;

  @override
  Future<String> getLocalTimezoneId() async => _tz;

  @override
  ZonedDateTimeResolution resolveInstant(
    DateTime instant, {
    required String timezoneId,
  }) {
    return TimezoneHelper.resolveInstant(instant, timezoneId: timezoneId);
  }
}

HabitInput _sampleInput({
  String? id,
  String name = 'Morning Reading',
  String? description = 'Read 15 pages',
  String iconKey = 'book',
  int colorValue = 0xFF7C3AED,
  int hour = 7,
  int minute = 30,
  HabitRepeatType repeatType = HabitRepeatType.daily,
  int weekdaysMask = WeekdayMask.allDays,
  bool alarmEnabled = true,
  bool notificationEnabled = true,
  int snoozeMinutes = 5,
}) {
  return HabitInput(
    id: id,
    name: name,
    description: description,
    iconKey: iconKey,
    colorValue: colorValue,
    scheduledHour: hour,
    scheduledMinute: minute,
    repeatType: repeatType,
    weekdaysMask: weekdaysMask,
    alarmEnabled: alarmEnabled,
    notificationEnabled: notificationEnabled,
    snoozeMinutes: snoozeMinutes,
  );
}

void main() {
  group('AppDatabase schema and migrations', () {
    test(
      'creates all 5 tables, indexes, foreign keys, and default preferences',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final List<QueryRow> tables = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
            )
            .get();
        final Set<String> tableNames = tables
            .map((QueryRow r) => r.read<String>('name'))
            .toSet();

        expect(
          tableNames,
          containsAll(<String>[
            'habits',
            'habit_schedule_history',
            'habit_completions',
            'habit_alarm_mappings',
            'app_preferences',
          ]),
        );

        final List<QueryRow> indexes = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
            )
            .get();
        final Set<String> indexNames = indexes
            .map((QueryRow r) => r.read<String>('name'))
            .toSet();

        expect(
          indexNames,
          containsAll(<String>[
            'idx_habits_archived_time',
            'idx_schedule_history_habit_date',
            'idx_completions_habit_date',
            'idx_completions_local_date',
            'idx_alarm_mappings_platform_id',
          ]),
        );

        final QueryRow fkRow = await db
            .customSelect('PRAGMA foreign_keys')
            .getSingle();
        expect(fkRow.data.values.first, 1);

        final QueryRow versionRow = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(versionRow.data.values.first, AppDatabase.currentSchemaVersion);

        final PreferencesRepository prefsRepo = DriftPreferencesRepository(
          database: db,
          clock: _MutableClock(DateTime(2026, 12, 2, 8, 0)),
        );
        final AppPreferencesData prefs = await prefsRepo.getPreferences();
        expect(prefs.onboardingCompleted, isFalse);
        expect(prefs.themePreference, AppThemePreference.dark);
        expect(prefs.defaultSnoozeMinutes, 5);
      },
    );

    test(
      'runUpgrade initializes missing tables and preferences from version 0',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await db.customStatement('DROP TABLE IF EXISTS habit_alarm_mappings');
        await db.customStatement('DROP TABLE IF EXISTS habit_completions');
        await db.customStatement('DROP TABLE IF EXISTS habit_schedule_history');
        await db.customStatement('DROP TABLE IF EXISTS habits');
        await db.customStatement('DROP TABLE IF EXISTS app_preferences');

        final Migrator migrator = Migrator(db);
        await db.runUpgrade(migrator, 0, AppDatabase.currentSchemaVersion);

        final List<QueryRow> tables = await db
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
            .get();
        final Set<String> tableNames = tables
            .map((QueryRow r) => r.read<String>('name'))
            .toSet();
        expect(
          tableNames,
          containsAll(<String>[
            'habits',
            'habit_schedule_history',
            'habit_completions',
            'habit_alarm_mappings',
            'app_preferences',
          ]),
        );

        final List<AppPreferenceRow> prefs = await db
            .select(db.appPreferences)
            .get();
        expect(prefs, hasLength(1));
        expect(prefs.first.id, 1);
      },
    );

    test(
      'persists habits, schedule history, and preferences across reopen',
      () async {
        final Directory tempDir = await Directory.systemTemp.createTemp(
          'habit_on_persist_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final File dbFile = File('${tempDir.path}/habit_on_test.sqlite');
        final _MutableClock clock = _MutableClock(DateTime(2026, 12, 2, 7, 15));
        final _MutableTimezoneService tz = _MutableTimezoneService(
          'Asia/Kolkata',
        );

        final AppDatabase firstDb = AppDatabase(NativeDatabase(dbFile));
        final HabitRepository firstHabitRepo = DriftHabitRepository(
          database: firstDb,
          clock: clock,
          timezoneService: tz,
        );
        final PreferencesRepository firstPrefsRepo = DriftPreferencesRepository(
          database: firstDb,
          clock: clock,
        );

        final Habit created = await firstHabitRepo.createHabit(
          _sampleInput(name: 'Hydrate', snoozeMinutes: 10),
        );
        await firstPrefsRepo.setOnboardingCompleted(true);
        await firstPrefsRepo.setThemePreference(AppThemePreference.midnight);
        await firstPrefsRepo.setDefaultSnoozeMinutes(10);
        await firstDb.close();

        // Reopen database from disk simulating application restart.
        final AppDatabase reopenedDb = AppDatabase(NativeDatabase(dbFile));
        addTearDown(reopenedDb.close);
        final HabitRepository reopenedHabitRepo = DriftHabitRepository(
          database: reopenedDb,
          clock: clock,
          timezoneService: tz,
        );
        final PreferencesRepository reopenedPrefsRepo =
            DriftPreferencesRepository(database: reopenedDb, clock: clock);

        final Habit? loaded = await reopenedHabitRepo.getHabitById(created.id);
        expect(loaded, isNotNull);
        expect(loaded!.name, 'Hydrate');
        expect(loaded.snoozeMinutes, 10);
        expect(loaded.timezoneId, 'Asia/Kolkata');

        final List<HabitScheduleRule> history = await reopenedHabitRepo
            .getScheduleHistory(created.id);
        expect(history, hasLength(1));
        expect(history.first.effectiveFromDate, const LocalDate(2026, 12, 2));

        final AppPreferencesData prefs = await reopenedPrefsRepo
            .getPreferences();
        expect(prefs.onboardingCompleted, isTrue);
        expect(prefs.themePreference, AppThemePreference.midnight);
        expect(prefs.defaultSnoozeMinutes, 10);
      },
    );
  });

  group('DriftHabitRepository CRUD, validation, and schedule history', () {
    late AppDatabase db;
    late _MutableClock clock;
    late _MutableTimezoneService tz;
    late DriftHabitRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      clock = _MutableClock(DateTime(2026, 12, 1, 9, 0));
      tz = _MutableTimezoneService('Asia/Kolkata');
      repo = DriftHabitRepository(
        database: db,
        clock: clock,
        timezoneService: tz,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('creates, retrieves, and updates a habit', () async {
      final Habit created = await repo.createHabit(_sampleInput());
      final Habit? fetched = await repo.getHabitById(created.id);

      expect(fetched, isNotNull);
      expect(fetched!.name, 'Morning Reading');
      expect(fetched.description, 'Read 15 pages');
      expect(fetched.timezoneId, 'Asia/Kolkata');

      final Habit updated = await repo.updateHabit(
        created.id,
        _sampleInput(
          name: 'Evening Reading',
          description: 'Read 20 pages',
          snoozeMinutes: 10,
          alarmEnabled: false,
        ),
      );

      expect(updated.name, 'Evening Reading');
      expect(updated.description, 'Read 20 pages');
      expect(updated.snoozeMinutes, 10);
      expect(updated.alarmEnabled, isFalse);

      // Non-schedule edit should not spawn extra schedule history rows.
      final List<HabitScheduleRule> history = await repo.getScheduleHistory(
        created.id,
      );
      expect(history, hasLength(1));
    });

    test(
      'schedule changes take effect next local calendar day and retain history',
      () async {
        final Habit created = await repo.createHabit(
          _sampleInput(hour: 7, minute: 30, weekdaysMask: WeekdayMask.allDays),
        );

        clock.setNow(DateTime(2026, 12, 5, 18, 0));
        tz.setTimezone('America/New_York');

        final int mwfMask = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);

        await repo.updateHabit(
          created.id,
          _sampleInput(
            hour: 8,
            minute: 15,
            repeatType: HabitRepeatType.customWeekdays,
            weekdaysMask: mwfMask,
          ),
        );

        // A second edit on the same day updates tomorrow's pending rule cleanly.
        await repo.updateHabit(
          created.id,
          _sampleInput(
            hour: 9,
            minute: 0,
            repeatType: HabitRepeatType.customWeekdays,
            weekdaysMask: mwfMask,
          ),
        );

        final List<HabitScheduleRule> history = await repo.getScheduleHistory(
          created.id,
        );
        expect(history, hasLength(2));

        expect(history[0].effectiveFromDate, const LocalDate(2026, 12, 1));
        expect(history[0].weekdaysMask, WeekdayMask.allDays);
        expect(history[0].scheduledHour, 7);
        expect(history[0].scheduledMinute, 30);
        expect(history[0].timezoneId, 'Asia/Kolkata');

        expect(history[1].effectiveFromDate, const LocalDate(2026, 12, 6));
        expect(history[1].weekdaysMask, mwfMask);
        expect(history[1].scheduledHour, 9);
        expect(history[1].scheduledMinute, 0);
        expect(history[1].timezoneId, 'America/New_York');

        final HabitScheduleRule? onEditDay = await repo
            .getEffectiveScheduleForDate(
              created.id,
              const LocalDate(2026, 12, 5),
            );
        final HabitScheduleRule? onNextDay = await repo
            .getEffectiveScheduleForDate(
              created.id,
              const LocalDate(2026, 12, 6),
            );

        expect(onEditDay?.scheduledHour, 7);
        expect(onEditDay?.weekdaysMask, WeekdayMask.allDays);
        expect(onNextDay?.scheduledHour, 9);
        expect(onNextDay?.weekdaysMask, mwfMask);
      },
    );

    test(
      'archives, restores, and permanently deletes with cascade cleanup',
      () async {
        final Habit h = await repo.createHabit(_sampleInput());
        expect(await repo.watchActiveHabits().first, hasLength(1));
        expect(await repo.watchArchivedHabits().first, isEmpty);

        await repo.archiveHabit(h.id);
        expect(await repo.watchActiveHabits().first, isEmpty);
        expect(await repo.watchArchivedHabits().first, hasLength(1));

        await repo.restoreHabit(h.id);
        expect(await repo.watchActiveHabits().first, hasLength(1));
        expect(await repo.watchArchivedHabits().first, isEmpty);

        // Seed related completion & alarm mapping rows to verify FK cascade.
        await db
            .into(db.habitCompletions)
            .insert(
              HabitCompletionsCompanion.insert(
                id: 'comp-1',
                habitId: h.id,
                localDate: '2026-12-01',
                timezoneId: 'Asia/Kolkata',
                completedAtUtc: 1700000000000,
                timezoneOffsetMinutes: 330,
              ),
            );
        await db
            .into(db.habitAlarmMappings)
            .insert(
              HabitAlarmMappingsCompanion.insert(
                habitId: h.id,
                platformAlarmId: 'alarm-1',
                updatedAtUtc: 1700000000000,
              ),
            );

        await repo.deleteHabit(h.id);
        expect(await repo.getHabitById(h.id), isNull);
        expect(await repo.getScheduleHistory(h.id), isEmpty);
        expect(await db.select(db.habitCompletions).get(), isEmpty);
        expect(await db.select(db.habitAlarmMappings).get(), isEmpty);
      },
    );

    test('rejects invalid inputs with ValidationException', () async {
      expect(
        () => _sampleInput(name: '   '),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => _sampleInput(name: 'a' * 61),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => _sampleInput(description: 'd' * 201),
        throwsA(isA<ValidationException>()),
      );
      expect(() => _sampleInput(hour: 24), throwsA(isA<ValidationException>()));
      expect(
        () => _sampleInput(minute: 60),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => _sampleInput(weekdaysMask: 0),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => _sampleInput(snoozeMinutes: 15),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects duplicate habit IDs and missing targets cleanly', () async {
      await repo.createHabit(_sampleInput(id: 'fixed-id-1', name: 'Original'));

      await expectLater(
        repo.createHabit(_sampleInput(id: 'fixed-id-1', name: 'Duplicate')),
        throwsA(isA<DatabaseException>()),
      );

      final Habit? preserved = await repo.getHabitById('fixed-id-1');
      expect(preserved?.name, 'Original');
      expect(await repo.getScheduleHistory('fixed-id-1'), hasLength(1));

      await expectLater(
        repo.updateHabit('missing-id', _sampleInput()),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        repo.archiveHabit('missing-id'),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        repo.deleteHabit('missing-id'),
        throwsA(isA<DatabaseException>()),
      );
    });

    test(
      'rolls back transaction and throws DatabaseException on DB failure',
      () async {
        // Simulate an atomic mid-transaction failure when writing schedule history.
        await db.customStatement('''
        CREATE TRIGGER fail_schedule_insert
        BEFORE INSERT ON habit_schedule_history
        BEGIN
          SELECT RAISE(ABORT, 'simulated schedule write failure');
        END;
      ''');

        await expectLater(
          repo.createHabit(
            _sampleInput(id: 'rollback-test', name: 'Should Rollback'),
          ),
          throwsA(isA<DatabaseException>()),
        );

        // Verify the initial insert into `habits` was rolled back atomically.
        expect(await repo.getHabitById('rollback-test'), isNull);
        expect(await repo.getAllHabits(), isEmpty);

        await db.customStatement('DROP TRIGGER fail_schedule_insert');
        await db.customStatement('DROP TABLE habits');

        await expectLater(
          repo.getAllHabits(),
          throwsA(isA<DatabaseException>()),
        );
      },
    );
  });
}
