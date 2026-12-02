import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/database/database_provider.dart';
import 'package:habit_on/shared/models/habit.dart';

/// Persistence contract for habits and their effective-dated schedule history.
abstract interface class HabitRepository {
  Stream<List<Habit>> watchActiveHabits();
  Stream<List<Habit>> watchArchivedHabits();
  Stream<List<Habit>> watchAllHabits();
  Stream<List<HabitScheduleRule>> watchAllScheduleHistory();
  Future<List<Habit>> getAllHabits({bool includeArchived = true});
  Future<Habit?> getHabitById(String habitId);
  Future<List<HabitScheduleRule>> getScheduleHistory(String habitId);
  Future<HabitScheduleRule?> getEffectiveScheduleForDate(
    String habitId,
    LocalDate date,
  );
  Future<Habit> createHabit(HabitInput input);
  Future<Habit> updateHabit(String habitId, HabitInput input);
  Future<void> archiveHabit(String habitId);
  Future<void> restoreHabit(String habitId);
  Future<void> deleteHabit(String habitId);
}

/// Drift/SQLite implementation of [HabitRepository].
class DriftHabitRepository implements HabitRepository {
  DriftHabitRepository({
    required AppDatabase database,
    required Clock clock,
    required TimezoneService timezoneService,
    Uuid uuid = const Uuid(),
  }) : _db = database,
       _clock = clock,
       _timezoneService = timezoneService,
       _uuid = uuid;

  final AppDatabase _db;
  final Clock _clock;
  final TimezoneService _timezoneService;
  final Uuid _uuid;

  @override
  Stream<List<Habit>> watchActiveHabits() {
    return _watchByArchiveFlag(isArchived: false);
  }

  @override
  Stream<List<Habit>> watchArchivedHabits() {
    return _watchByArchiveFlag(isArchived: true);
  }

  @override
  Stream<List<Habit>> watchAllHabits() {
    final drift.SimpleSelectStatement<$HabitsTable, HabitRow> query =
        _db.select(_db.habits)
          ..orderBy(<drift.OrderingTerm Function($HabitsTable)>[
            ($HabitsTable t) => drift.OrderingTerm.asc(t.scheduledHour),
            ($HabitsTable t) => drift.OrderingTerm.asc(t.scheduledMinute),
            ($HabitsTable t) => drift.OrderingTerm.asc(t.name),
          ]);
    return query.watch().map(
      (List<HabitRow> rows) => rows.map(_mapHabit).toList(),
    );
  }

  @override
  Stream<List<HabitScheduleRule>> watchAllScheduleHistory() {
    final drift.SimpleSelectStatement<
      $HabitScheduleHistoryTable,
      HabitScheduleHistoryRow
    >
    query = _db.select(_db.habitScheduleHistory)
      ..orderBy(<drift.OrderingTerm Function($HabitScheduleHistoryTable)>[
        ($HabitScheduleHistoryTable t) =>
            drift.OrderingTerm.asc(t.effectiveFromDate),
      ]);
    return query.watch().map(
      (List<HabitScheduleHistoryRow> rows) =>
          rows.map(_mapScheduleRule).toList(),
    );
  }

  Stream<List<Habit>> _watchByArchiveFlag({required bool isArchived}) {
    final drift.SimpleSelectStatement<$HabitsTable, HabitRow> query =
        _db.select(_db.habits)
          ..where(($HabitsTable t) => t.isArchived.equals(isArchived))
          ..orderBy(<drift.OrderingTerm Function($HabitsTable)>[
            ($HabitsTable t) => drift.OrderingTerm.asc(t.scheduledHour),
            ($HabitsTable t) => drift.OrderingTerm.asc(t.scheduledMinute),
            ($HabitsTable t) => drift.OrderingTerm.asc(t.name),
          ]);
    return query.watch().map(
      (List<HabitRow> rows) => rows.map(_mapHabit).toList(),
    );
  }

  @override
  Future<List<Habit>> getAllHabits({bool includeArchived = true}) async {
    try {
      final drift.SimpleSelectStatement<$HabitsTable, HabitRow> query =
          _db.select(_db.habits)
            ..orderBy(<drift.OrderingTerm Function($HabitsTable)>[
              ($HabitsTable t) => drift.OrderingTerm.asc(t.scheduledHour),
              ($HabitsTable t) => drift.OrderingTerm.asc(t.scheduledMinute),
              ($HabitsTable t) => drift.OrderingTerm.asc(t.name),
            ]);
      if (!includeArchived) {
        query.where(($HabitsTable t) => t.isArchived.equals(false));
      }
      final List<HabitRow> rows = await query.get();
      return rows.map(_mapHabit).toList();
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed loading habits',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to read habits from local database.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<Habit?> getHabitById(String habitId) async {
    try {
      final HabitRow? row = await (_db.select(
        _db.habits,
      )..where(($HabitsTable t) => t.id.equals(habitId))).getSingleOrNull();
      return row == null ? null : _mapHabit(row);
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed loading habit $habitId',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to load habit details.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<List<HabitScheduleRule>> getScheduleHistory(String habitId) async {
    try {
      final List<HabitScheduleHistoryRow> rows =
          await (_db.select(_db.habitScheduleHistory)
                ..where(
                  ($HabitScheduleHistoryTable t) => t.habitId.equals(habitId),
                )
                ..orderBy(
                  <drift.OrderingTerm Function($HabitScheduleHistoryTable)>[
                    ($HabitScheduleHistoryTable t) =>
                        drift.OrderingTerm.asc(t.effectiveFromDate),
                  ],
                ))
              .get();
      return rows.map(_mapScheduleRule).toList();
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed loading schedule history for $habitId',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to load habit schedule history.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<HabitScheduleRule?> getEffectiveScheduleForDate(
    String habitId,
    LocalDate date,
  ) async {
    try {
      final HabitScheduleHistoryRow? row =
          await (_db.select(_db.habitScheduleHistory)
                ..where(
                  ($HabitScheduleHistoryTable t) =>
                      t.habitId.equals(habitId) &
                      t.effectiveFromDate.isSmallerOrEqualValue(
                        date.toIsoString(),
                      ),
                )
                ..orderBy(
                  <drift.OrderingTerm Function($HabitScheduleHistoryTable)>[
                    ($HabitScheduleHistoryTable t) =>
                        drift.OrderingTerm.desc(t.effectiveFromDate),
                  ],
                )
                ..limit(1))
              .getSingleOrNull();
      return row == null ? null : _mapScheduleRule(row);
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed resolving effective schedule for $habitId on $date',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to evaluate effective habit schedule.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<Habit> createHabit(HabitInput input) async {
    input.validate();
    final String habitId = input.id?.trim().isNotEmpty == true
        ? input.id!.trim()
        : _uuid.v4();
    final DateTime now = _clock.now();
    final int nowUtcMs = now.toUtc().millisecondsSinceEpoch;
    final String timezoneId = await _timezoneService.getLocalTimezoneId();
    final LocalDate today = _timezoneService
        .resolveInstant(now, timezoneId: timezoneId)
        .localDate;

    try {
      return await _db.transaction<Habit>(() async {
        final HabitRow? existing = await (_db.select(
          _db.habits,
        )..where(($HabitsTable t) => t.id.equals(habitId))).getSingleOrNull();
        if (existing != null) {
          throw DatabaseException(
            'A habit with identifier "$habitId" already exists.',
          );
        }

        await _db
            .into(_db.habits)
            .insert(
              HabitsCompanion.insert(
                id: habitId,
                name: input.name,
                description: drift.Value<String?>(input.description),
                iconKey: input.iconKey,
                colorValue: input.colorValue,
                scheduledHour: input.scheduledHour,
                scheduledMinute: input.scheduledMinute,
                repeatType: input.repeatType.storageValue,
                weekdaysMask: input.weekdaysMask,
                alarmEnabled: drift.Value<bool>(input.alarmEnabled),
                notificationEnabled: drift.Value<bool>(
                  input.notificationEnabled,
                ),
                snoozeMinutes: drift.Value<int>(input.snoozeMinutes),
                isArchived: const drift.Value<bool>(false),
                createdAtUtc: nowUtcMs,
                updatedAtUtc: nowUtcMs,
                createdLocalDate: today.toIsoString(),
                timezoneId: timezoneId,
              ),
            );

        await _db
            .into(_db.habitScheduleHistory)
            .insert(
              HabitScheduleHistoryCompanion.insert(
                id: _uuid.v4(),
                habitId: habitId,
                effectiveFromDate: today.toIsoString(),
                weekdaysMask: input.weekdaysMask,
                scheduledHour: input.scheduledHour,
                scheduledMinute: input.scheduledMinute,
                timezoneId: timezoneId,
                createdAtUtc: nowUtcMs,
              ),
            );

        final HabitRow created = await (_db.select(
          _db.habits,
        )..where(($HabitsTable t) => t.id.equals(habitId))).getSingle();
        return _mapHabit(created);
      });
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed creating habit "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Failed to save habit to local database.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<Habit> updateHabit(String habitId, HabitInput input) async {
    input.validate();
    final DateTime now = _clock.now();
    final int nowUtcMs = now.toUtc().millisecondsSinceEpoch;
    final String timezoneId = await _timezoneService.getLocalTimezoneId();
    final LocalDate today = _timezoneService
        .resolveInstant(now, timezoneId: timezoneId)
        .localDate;
    final String nextEffectiveDate = today.addDays(1).toIsoString();

    try {
      return await _db.transaction<Habit>(() async {
        final HabitRow? existing = await (_db.select(
          _db.habits,
        )..where(($HabitsTable t) => t.id.equals(habitId))).getSingleOrNull();
        if (existing == null) {
          throw DatabaseException('Habit "$habitId" was not found.');
        }

        final bool scheduleChanged =
            existing.weekdaysMask != input.weekdaysMask ||
            existing.scheduledHour != input.scheduledHour ||
            existing.scheduledMinute != input.scheduledMinute ||
            existing.timezoneId != timezoneId;

        await (_db.update(
          _db.habits,
        )..where(($HabitsTable t) => t.id.equals(habitId))).write(
          HabitsCompanion(
            name: drift.Value<String>(input.name),
            description: drift.Value<String?>(input.description),
            iconKey: drift.Value<String>(input.iconKey),
            colorValue: drift.Value<int>(input.colorValue),
            scheduledHour: drift.Value<int>(input.scheduledHour),
            scheduledMinute: drift.Value<int>(input.scheduledMinute),
            repeatType: drift.Value<String>(input.repeatType.storageValue),
            weekdaysMask: drift.Value<int>(input.weekdaysMask),
            alarmEnabled: drift.Value<bool>(input.alarmEnabled),
            notificationEnabled: drift.Value<bool>(input.notificationEnabled),
            snoozeMinutes: drift.Value<int>(input.snoozeMinutes),
            updatedAtUtc: drift.Value<int>(nowUtcMs),
            timezoneId: drift.Value<String>(timezoneId),
          ),
        );

        if (scheduleChanged) {
          final HabitScheduleHistoryRow? tomorrowRule =
              await (_db.select(_db.habitScheduleHistory)..where(
                    ($HabitScheduleHistoryTable t) =>
                        t.habitId.equals(habitId) &
                        t.effectiveFromDate.equals(nextEffectiveDate),
                  ))
                  .getSingleOrNull();

          if (tomorrowRule != null) {
            await (_db.update(_db.habitScheduleHistory)..where(
                  ($HabitScheduleHistoryTable t) =>
                      t.id.equals(tomorrowRule.id),
                ))
                .write(
                  HabitScheduleHistoryCompanion(
                    weekdaysMask: drift.Value<int>(input.weekdaysMask),
                    scheduledHour: drift.Value<int>(input.scheduledHour),
                    scheduledMinute: drift.Value<int>(input.scheduledMinute),
                    timezoneId: drift.Value<String>(timezoneId),
                    createdAtUtc: drift.Value<int>(nowUtcMs),
                  ),
                );
          } else {
            await _db
                .into(_db.habitScheduleHistory)
                .insert(
                  HabitScheduleHistoryCompanion.insert(
                    id: _uuid.v4(),
                    habitId: habitId,
                    effectiveFromDate: nextEffectiveDate,
                    weekdaysMask: input.weekdaysMask,
                    scheduledHour: input.scheduledHour,
                    scheduledMinute: input.scheduledMinute,
                    timezoneId: timezoneId,
                    createdAtUtc: nowUtcMs,
                  ),
                );
          }
        }

        final HabitRow updated = await (_db.select(
          _db.habits,
        )..where(($HabitsTable t) => t.id.equals(habitId))).getSingle();
        return _mapHabit(updated);
      });
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed updating habit "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Failed to update habit in local database.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> archiveHabit(String habitId) async {
    await _setArchived(habitId, isArchived: true);
  }

  @override
  Future<void> restoreHabit(String habitId) async {
    await _setArchived(habitId, isArchived: false);
  }

  Future<void> _setArchived(String habitId, {required bool isArchived}) async {
    final int nowUtcMs = _clock.now().toUtc().millisecondsSinceEpoch;
    try {
      await _db.transaction<void>(() async {
        final int updatedRows =
            await (_db.update(
              _db.habits,
            )..where(($HabitsTable t) => t.id.equals(habitId))).write(
              HabitsCompanion(
                isArchived: drift.Value<bool>(isArchived),
                updatedAtUtc: drift.Value<int>(nowUtcMs),
              ),
            );
        if (updatedRows == 0) {
          throw DatabaseException('Habit "$habitId" was not found.');
        }
      });
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed changing archive state for "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Failed to update habit archive status.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    try {
      await _db.transaction<void>(() async {
        final int deletedRows = await (_db.delete(
          _db.habits,
        )..where(($HabitsTable t) => t.id.equals(habitId))).go();
        if (deletedRows == 0) {
          throw DatabaseException('Habit "$habitId" was not found.');
        }
      });
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitRepository',
        'Failed deleting habit "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Failed to delete habit from local database.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  Habit _mapHabit(HabitRow row) {
    return Habit(
      id: row.id,
      name: row.name,
      description: row.description,
      iconKey: row.iconKey,
      colorValue: row.colorValue,
      scheduledHour: row.scheduledHour,
      scheduledMinute: row.scheduledMinute,
      repeatType: HabitRepeatType.fromStorage(row.repeatType),
      weekdaysMask: row.weekdaysMask,
      alarmEnabled: row.alarmEnabled,
      notificationEnabled: row.notificationEnabled,
      snoozeMinutes: row.snoozeMinutes,
      isArchived: row.isArchived,
      createdAtUtc: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtUtc,
        isUtc: true,
      ),
      updatedAtUtc: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAtUtc,
        isUtc: true,
      ),
      createdLocalDate: LocalDate.parse(row.createdLocalDate),
      timezoneId: row.timezoneId,
    );
  }

  HabitScheduleRule _mapScheduleRule(HabitScheduleHistoryRow row) {
    return HabitScheduleRule(
      id: row.id,
      habitId: row.habitId,
      effectiveFromDate: LocalDate.parse(row.effectiveFromDate),
      weekdaysMask: row.weekdaysMask,
      scheduledHour: row.scheduledHour,
      scheduledMinute: row.scheduledMinute,
      timezoneId: row.timezoneId,
      createdAtUtc: DateTime.fromMillisecondsSinceEpoch(
        row.createdAtUtc,
        isUtc: true,
      ),
    );
  }
}

/// Riverpod provider exposing [HabitRepository].
final Provider<HabitRepository> habitRepositoryProvider =
    Provider<HabitRepository>((Ref ref) {
      return DriftHabitRepository(
        database: ref.watch(appDatabaseProvider),
        clock: ref.watch(clockProvider),
        timezoneService: ref.watch(timezoneServiceProvider),
      );
    });
