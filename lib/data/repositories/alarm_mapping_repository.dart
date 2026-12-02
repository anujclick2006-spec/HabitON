import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/database/database_provider.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';

/// Persisted synchronization state linking a habit to its native OS alarm ID.
class HabitAlarmMapping {
  const HabitAlarmMapping({
    required this.habitId,
    required this.platformAlarmId,
    required this.deliveryMode,
    this.lastScheduledUtc,
    this.nextTriggerUtc,
    this.timezoneId,
    required this.updatedAtUtc,
  });

  final String habitId;
  final String platformAlarmId;
  final AlarmDeliveryMode deliveryMode;
  final DateTime? lastScheduledUtc;
  final DateTime? nextTriggerUtc;
  final String? timezoneId;
  final DateTime updatedAtUtc;
}

/// Persistence contract for `habit_alarm_mappings` rows in SQLite.
abstract interface class AlarmMappingRepository {
  Stream<List<HabitAlarmMapping>> watchAllMappings();
  Future<List<HabitAlarmMapping>> getAllMappings();
  Future<HabitAlarmMapping?> getMapping(String habitId);
  Future<void> upsertFromResult(AlarmScheduleResult result);
  Future<void> markDisabled(
    String habitId, {
    String? platformAlarmId,
    String? timezoneId,
  });
  Future<void> deleteMapping(String habitId);
  Future<void> syncMappingsBatch({
    required List<AlarmScheduleResult> scheduledResults,
    required Set<String> disabledHabitIds,
    required Set<String> validHabitIds,
    required String timezoneId,
  });
}

/// Drift/SQLite implementation of [AlarmMappingRepository].
class DriftAlarmMappingRepository implements AlarmMappingRepository {
  DriftAlarmMappingRepository({
    required AppDatabase database,
    required Clock clock,
  }) : _db = database,
       _clock = clock;

  final AppDatabase _db;
  final Clock _clock;

  @override
  Stream<List<HabitAlarmMapping>> watchAllMappings() {
    return _db
        .select(_db.habitAlarmMappings)
        .watch()
        .map(
          (List<HabitAlarmMappingRow> rows) =>
              rows.map(_mapRow).toList(growable: false),
        );
  }

  @override
  Future<List<HabitAlarmMapping>> getAllMappings() async {
    try {
      final List<HabitAlarmMappingRow> rows = await _db
          .select(_db.habitAlarmMappings)
          .get();
      return rows.map(_mapRow).toList(growable: false);
    } catch (error, stackTrace) {
      AppLogger.error(
        'AlarmMappingRepository',
        'Failed querying alarm mappings',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to read alarm synchronization mappings.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<HabitAlarmMapping?> getMapping(String habitId) async {
    try {
      final HabitAlarmMappingRow? row =
          await (_db.select(_db.habitAlarmMappings)..where(
                ($HabitAlarmMappingsTable t) => t.habitId.equals(habitId),
              ))
              .getSingleOrNull();
      return row == null ? null : _mapRow(row);
    } catch (error, stackTrace) {
      AppLogger.error(
        'AlarmMappingRepository',
        'Failed loading alarm mapping for "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to load alarm mapping for habit.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> upsertFromResult(AlarmScheduleResult result) async {
    final int nowUtcMs = _clock.now().toUtc().millisecondsSinceEpoch;
    try {
      await _db.transaction<void>(() async {
        final bool habitExists =
            await (_db.select(_db.habits)
                  ..where(($HabitsTable t) => t.id.equals(result.habitId)))
                .getSingleOrNull() !=
            null;
        if (!habitExists) {
          return;
        }
        await _db
            .into(_db.habitAlarmMappings)
            .insertOnConflictUpdate(
              _companionFromResult(result, nowUtcMs: nowUtcMs),
            );
      });
    } catch (error, stackTrace) {
      AppLogger.error(
        'AlarmMappingRepository',
        'Failed saving alarm mapping for "${result.habitId}"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to store alarm synchronization state.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> markDisabled(
    String habitId, {
    String? platformAlarmId,
    String? timezoneId,
  }) async {
    final int nowUtcMs = _clock.now().toUtc().millisecondsSinceEpoch;
    try {
      await _db.transaction<void>(() async {
        final bool habitExists =
            await (_db.select(_db.habits)
                  ..where(($HabitsTable t) => t.id.equals(habitId)))
                .getSingleOrNull() !=
            null;
        if (!habitExists) {
          return;
        }
        await _db
            .into(_db.habitAlarmMappings)
            .insertOnConflictUpdate(
              HabitAlarmMappingsCompanion(
                habitId: drift.Value<String>(habitId),
                platformAlarmId: drift.Value<String>(
                  platformAlarmId ?? habitId,
                ),
                deliveryMode: drift.Value<String>(
                  AlarmDeliveryMode.disabled.wireName,
                ),
                lastScheduledUtc: const drift.Value<int?>(null),
                nextTriggerUtc: const drift.Value<int?>(null),
                timezoneId: drift.Value<String?>(timezoneId),
                updatedAtUtc: drift.Value<int>(nowUtcMs),
              ),
            );
      });
    } catch (error, stackTrace) {
      AppLogger.error(
        'AlarmMappingRepository',
        'Failed marking alarm mapping disabled for "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to update disabled alarm state.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> deleteMapping(String habitId) async {
    try {
      await (_db.delete(
        _db.habitAlarmMappings,
      )..where(($HabitAlarmMappingsTable t) => t.habitId.equals(habitId))).go();
    } catch (error, stackTrace) {
      AppLogger.error(
        'AlarmMappingRepository',
        'Failed deleting alarm mapping for "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to remove alarm mapping.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> syncMappingsBatch({
    required List<AlarmScheduleResult> scheduledResults,
    required Set<String> disabledHabitIds,
    required Set<String> validHabitIds,
    required String timezoneId,
  }) async {
    final int nowUtcMs = _clock.now().toUtc().millisecondsSinceEpoch;
    try {
      await _db.transaction<void>(() async {
        for (final AlarmScheduleResult result in scheduledResults) {
          if (!validHabitIds.contains(result.habitId)) {
            continue;
          }
          await _db
              .into(_db.habitAlarmMappings)
              .insertOnConflictUpdate(
                _companionFromResult(result, nowUtcMs: nowUtcMs),
              );
        }

        for (final String disabledId in disabledHabitIds) {
          if (!validHabitIds.contains(disabledId)) {
            continue;
          }
          await _db
              .into(_db.habitAlarmMappings)
              .insertOnConflictUpdate(
                HabitAlarmMappingsCompanion(
                  habitId: drift.Value<String>(disabledId),
                  platformAlarmId: drift.Value<String>(disabledId),
                  deliveryMode: drift.Value<String>(
                    AlarmDeliveryMode.disabled.wireName,
                  ),
                  lastScheduledUtc: const drift.Value<int?>(null),
                  nextTriggerUtc: const drift.Value<int?>(null),
                  timezoneId: drift.Value<String?>(timezoneId),
                  updatedAtUtc: drift.Value<int>(nowUtcMs),
                ),
              );
        }

        if (validHabitIds.isEmpty) {
          await _db.delete(_db.habitAlarmMappings).go();
        } else {
          await (_db.delete(_db.habitAlarmMappings)..where(
                ($HabitAlarmMappingsTable t) =>
                    t.habitId.isNotIn(validHabitIds),
              ))
              .go();
        }
      });
    } catch (error, stackTrace) {
      AppLogger.error(
        'AlarmMappingRepository',
        'Failed batch syncing alarm mappings',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to persist batch alarm synchronization.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  HabitAlarmMappingsCompanion _companionFromResult(
    AlarmScheduleResult result, {
    required int nowUtcMs,
  }) {
    final bool isActiveMode = result.deliveryMode.isScheduled;
    return HabitAlarmMappingsCompanion(
      habitId: drift.Value<String>(result.habitId),
      platformAlarmId: drift.Value<String>(
        result.platformAlarmId.isEmpty
            ? result.habitId
            : result.platformAlarmId,
      ),
      deliveryMode: drift.Value<String>(result.deliveryMode.wireName),
      lastScheduledUtc: drift.Value<int?>(isActiveMode ? nowUtcMs : null),
      nextTriggerUtc: drift.Value<int?>(result.nextTriggerUtcMillis),
      timezoneId: drift.Value<String?>(result.timezoneId),
      updatedAtUtc: drift.Value<int>(nowUtcMs),
    );
  }

  HabitAlarmMapping _mapRow(HabitAlarmMappingRow row) {
    final AlarmDeliveryMode mode =
        AlarmDeliveryMode.tryFromWireName(row.deliveryMode) ??
        AlarmDeliveryMode.disabled;
    return HabitAlarmMapping(
      habitId: row.habitId,
      platformAlarmId: row.platformAlarmId,
      deliveryMode: mode,
      lastScheduledUtc: row.lastScheduledUtc == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              row.lastScheduledUtc!,
              isUtc: true,
            ),
      nextTriggerUtc: row.nextTriggerUtc == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              row.nextTriggerUtc!,
              isUtc: true,
            ),
      timezoneId: row.timezoneId,
      updatedAtUtc: DateTime.fromMillisecondsSinceEpoch(
        row.updatedAtUtc,
        isUtc: true,
      ),
    );
  }
}

/// Riverpod provider exposing [AlarmMappingRepository].
final Provider<AlarmMappingRepository> alarmMappingRepositoryProvider =
    Provider<AlarmMappingRepository>((Ref ref) {
      return DriftAlarmMappingRepository(
        database: ref.watch(appDatabaseProvider),
        clock: ref.watch(clockProvider),
      );
    });
