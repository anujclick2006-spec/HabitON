import 'package:drift/drift.dart';

/// Core habits table persisting user-configured habits and schedules.
@DataClassName('HabitRow')
@TableIndex(
  name: 'idx_habits_archived_time',
  columns: {#isArchived, #scheduledHour, #scheduledMinute},
)
class Habits extends Table {
  TextColumn get id => text()();

  TextColumn get name => text().withLength(min: 1, max: 60)();

  TextColumn get description => text().nullable()();

  TextColumn get iconKey => text()();

  IntColumn get colorValue => integer()();

  IntColumn get scheduledHour => integer()();

  IntColumn get scheduledMinute => integer()();

  TextColumn get repeatType => text()();

  IntColumn get weekdaysMask => integer()();

  BoolColumn get alarmEnabled => boolean().withDefault(const Constant(true))();

  BoolColumn get notificationEnabled =>
      boolean().withDefault(const Constant(true))();

  IntColumn get snoozeMinutes => integer().withDefault(const Constant(5))();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  IntColumn get createdAtUtc => integer()();

  IntColumn get updatedAtUtc => integer()();

  TextColumn get createdLocalDate => text()();

  TextColumn get timezoneId => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (scheduled_hour BETWEEN 0 AND 23)',
    'CHECK (scheduled_minute BETWEEN 0 AND 59)',
    'CHECK (weekdays_mask BETWEEN 1 AND 127)',
    'CHECK (snooze_minutes IN (5, 10))',
  ];
}

/// Effective-dated schedule rules ensuring schedule edits never rewrite history.
@DataClassName('HabitScheduleHistoryRow')
@TableIndex(
  name: 'idx_schedule_history_habit_date',
  columns: {#habitId, #effectiveFromDate},
)
class HabitScheduleHistory extends Table {
  TextColumn get id => text()();

  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  TextColumn get effectiveFromDate => text()();

  IntColumn get weekdaysMask => integer()();

  IntColumn get scheduledHour => integer()();

  IntColumn get scheduledMinute => integer()();

  TextColumn get timezoneId => text()();

  IntColumn get createdAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{habitId, effectiveFromDate},
  ];

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (scheduled_hour BETWEEN 0 AND 23)',
    'CHECK (scheduled_minute BETWEEN 0 AND 59)',
    'CHECK (weekdays_mask BETWEEN 1 AND 127)',
  ];
}

/// Daily completion records keyed uniquely by (habitId, localDate).
@DataClassName('HabitCompletionRow')
@TableIndex(name: 'idx_completions_habit_date', columns: {#habitId, #localDate})
@TableIndex(name: 'idx_completions_local_date', columns: {#localDate})
class HabitCompletions extends Table {
  TextColumn get id => text()();

  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  TextColumn get localDate => text()();

  TextColumn get timezoneId => text()();

  IntColumn get completedAtUtc => integer()();

  IntColumn get timezoneOffsetMinutes => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{habitId, localDate},
  ];
}

/// Maps HabitON habit IDs to native platform alarm identifiers and delivery states.
@DataClassName('HabitAlarmMappingRow')
@TableIndex(name: 'idx_alarm_mappings_platform_id', columns: {#platformAlarmId})
class HabitAlarmMappings extends Table {
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  TextColumn get platformAlarmId => text()();

  TextColumn get deliveryMode =>
      text().withDefault(const Constant('pending'))();

  IntColumn get lastScheduledUtc => integer().nullable()();

  IntColumn get nextTriggerUtc => integer().nullable()();

  TextColumn get timezoneId => text().nullable()();

  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{habitId};
}

/// Singleton application preferences persisted locally in SQLite.
@DataClassName('AppPreferenceRow')
class AppPreferences extends Table {
  IntColumn get id => integer()();

  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();

  TextColumn get themePreference =>
      text().withDefault(const Constant('dark'))();

  IntColumn get defaultSnoozeMinutes =>
      integer().withDefault(const Constant(5))();

  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();

  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (default_snooze_minutes IN (5, 10))',
  ];
}
