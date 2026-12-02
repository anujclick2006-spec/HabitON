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
import 'package:habit_on/shared/models/habit_completion.dart';

/// Persistence contract for daily habit completion records.
abstract interface class CompletionRepository {
  Stream<List<HabitCompletion>> watchAllCompletions();
  Stream<List<HabitCompletion>> watchCompletionsForDate(LocalDate date);
  Future<List<HabitCompletion>> getCompletionsForHabit(String habitId);
  Future<List<HabitCompletion>> getCompletionsInRange(
    LocalDate startDate,
    LocalDate endDate, {
    String? habitId,
  });

  /// Records a single completion for [habitId] on [date] (defaults to today in
  /// the current local IANA timezone). Throws [ValidationException] if the habit
  /// is archived, the date is in the future/before creation, the habit is not
  /// scheduled on that date per its schedule history, or a completion already
  /// exists for `(habitId, date)`.
  Future<HabitCompletion> markCompleted({
    required String habitId,
    LocalDate? date,
  });

  /// Removes the completion record for `(habitId, date)` (defaults to today).
  /// Returns `true` if a record existed and was deleted.
  Future<bool> undoCompletion({required String habitId, LocalDate? date});
}

/// Drift/SQLite implementation of [CompletionRepository].
class DriftCompletionRepository implements CompletionRepository {
  DriftCompletionRepository({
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
  Stream<List<HabitCompletion>> watchAllCompletions() {
    final drift.SimpleSelectStatement<
      $HabitCompletionsTable,
      HabitCompletionRow
    >
    query = _db.select(_db.habitCompletions)
      ..orderBy(<drift.OrderingTerm Function($HabitCompletionsTable)>[
        ($HabitCompletionsTable t) => drift.OrderingTerm.asc(t.localDate),
      ]);
    return query.watch().map(
      (List<HabitCompletionRow> rows) => rows.map(_mapRow).toList(),
    );
  }

  @override
  Stream<List<HabitCompletion>> watchCompletionsForDate(LocalDate date) {
    final drift.SimpleSelectStatement<
      $HabitCompletionsTable,
      HabitCompletionRow
    >
    query = _db.select(_db.habitCompletions)
      ..where(
        ($HabitCompletionsTable t) => t.localDate.equals(date.toIsoString()),
      );
    return query.watch().map(
      (List<HabitCompletionRow> rows) => rows.map(_mapRow).toList(),
    );
  }

  @override
  Future<List<HabitCompletion>> getCompletionsForHabit(String habitId) async {
    try {
      final List<HabitCompletionRow> rows =
          await (_db.select(_db.habitCompletions)
                ..where(($HabitCompletionsTable t) => t.habitId.equals(habitId))
                ..orderBy(<drift.OrderingTerm Function($HabitCompletionsTable)>[
                  ($HabitCompletionsTable t) =>
                      drift.OrderingTerm.asc(t.localDate),
                ]))
              .get();
      return rows.map(_mapRow).toList();
    } catch (error, stackTrace) {
      AppLogger.error(
        'CompletionRepository',
        'Failed loading completions for habit "$habitId"',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to read completion records.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<List<HabitCompletion>> getCompletionsInRange(
    LocalDate startDate,
    LocalDate endDate, {
    String? habitId,
  }) async {
    try {
      final drift.SimpleSelectStatement<
        $HabitCompletionsTable,
        HabitCompletionRow
      >
      query = _db.select(_db.habitCompletions)
        ..where(($HabitCompletionsTable t) {
          final drift.Expression<bool> rangeExpr =
              t.localDate.isBiggerOrEqualValue(startDate.toIsoString()) &
              t.localDate.isSmallerOrEqualValue(endDate.toIsoString());
          if (habitId == null) return rangeExpr;
          return rangeExpr & t.habitId.equals(habitId);
        })
        ..orderBy(<drift.OrderingTerm Function($HabitCompletionsTable)>[
          ($HabitCompletionsTable t) => drift.OrderingTerm.asc(t.localDate),
        ]);
      final List<HabitCompletionRow> rows = await query.get();
      return rows.map(_mapRow).toList();
    } catch (error, stackTrace) {
      AppLogger.error(
        'CompletionRepository',
        'Failed loading completions in range $startDate..$endDate',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Unable to load completion history.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<HabitCompletion> markCompleted({
    required String habitId,
    LocalDate? date,
  }) async {
    final DateTime now = _clock.now();
    final String activeTimezoneId = await _timezoneService.getLocalTimezoneId();
    final ZonedDateTimeResolution resolvedNow = _timezoneService.resolveInstant(
      now,
      timezoneId: activeTimezoneId,
    );
    final LocalDate todayLocal = resolvedNow.localDate;
    final LocalDate targetDate = date ?? todayLocal;

    if (targetDate > todayLocal) {
      throw ValidationException(
        'Cannot complete a habit for a future date ($targetDate).',
      );
    }

    try {
      return await _db.transaction<HabitCompletion>(() async {
        final HabitRow? habit = await (_db.select(
          _db.habits,
        )..where(($HabitsTable t) => t.id.equals(habitId))).getSingleOrNull();
        if (habit == null) {
          throw DatabaseException('Habit "$habitId" was not found.');
        }
        if (habit.isArchived) {
          throw const ValidationException(
            'Archived habits cannot be completed. Restore the habit first.',
          );
        }

        final LocalDate createdDate = LocalDate.parse(habit.createdLocalDate);
        if (targetDate < createdDate) {
          throw ValidationException(
            'Cannot complete a habit before its creation date ($createdDate).',
          );
        }

        final HabitScheduleHistoryRow? effectiveRule =
            await (_db.select(_db.habitScheduleHistory)
                  ..where(
                    ($HabitScheduleHistoryTable t) =>
                        t.habitId.equals(habitId) &
                        t.effectiveFromDate.isSmallerOrEqualValue(
                          targetDate.toIsoString(),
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

        final int effectiveMask =
            effectiveRule?.weekdaysMask ?? habit.weekdaysMask;
        if (!WeekdayMask.containsWeekday(effectiveMask, targetDate.weekday)) {
          throw ValidationException(
            'Habit "${habit.name}" is not scheduled on $targetDate.',
          );
        }

        final HabitCompletionRow? existing =
            await (_db.select(_db.habitCompletions)..where(
                  ($HabitCompletionsTable t) =>
                      t.habitId.equals(habitId) &
                      t.localDate.equals(targetDate.toIsoString()),
                ))
                .getSingleOrNull();
        if (existing != null) {
          throw ValidationException(
            'Habit "${habit.name}" is already completed for $targetDate.',
          );
        }

        final String completionId = _uuid.v4();
        final int completedAtUtcMs = now.toUtc().millisecondsSinceEpoch;

        await _db
            .into(_db.habitCompletions)
            .insert(
              HabitCompletionsCompanion.insert(
                id: completionId,
                habitId: habitId,
                localDate: targetDate.toIsoString(),
                timezoneId: resolvedNow.timezoneId,
                completedAtUtc: completedAtUtcMs,
                timezoneOffsetMinutes: resolvedNow.offsetMinutes,
              ),
            );

        final HabitCompletionRow inserted =
            await (_db.select(_db.habitCompletions)..where(
                  ($HabitCompletionsTable t) => t.id.equals(completionId),
                ))
                .getSingle();
        return _mapRow(inserted);
      });
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        'CompletionRepository',
        'Failed marking habit "$habitId" complete on $targetDate',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Failed to save completion record.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<bool> undoCompletion({
    required String habitId,
    LocalDate? date,
  }) async {
    final DateTime now = _clock.now();
    final String activeTimezoneId = await _timezoneService.getLocalTimezoneId();
    final ZonedDateTimeResolution resolvedNow = _timezoneService.resolveInstant(
      now,
      timezoneId: activeTimezoneId,
    );
    final LocalDate targetDate = date ?? resolvedNow.localDate;

    try {
      return await _db.transaction<bool>(() async {
        final int deletedRows =
            await (_db.delete(_db.habitCompletions)..where(
                  ($HabitCompletionsTable t) =>
                      t.habitId.equals(habitId) &
                      t.localDate.equals(targetDate.toIsoString()),
                ))
                .go();
        return deletedRows > 0;
      });
    } catch (error, stackTrace) {
      AppLogger.error(
        'CompletionRepository',
        'Failed undoing completion for "$habitId" on $targetDate',
        error,
        stackTrace,
      );
      throw DatabaseException(
        'Failed to undo habit completion.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  HabitCompletion _mapRow(HabitCompletionRow row) {
    return HabitCompletion(
      id: row.id,
      habitId: row.habitId,
      localDate: LocalDate.parse(row.localDate),
      timezoneId: row.timezoneId,
      completedAtUtc: DateTime.fromMillisecondsSinceEpoch(
        row.completedAtUtc,
        isUtc: true,
      ),
      timezoneOffsetMinutes: row.timezoneOffsetMinutes,
    );
  }
}

/// Riverpod provider exposing [CompletionRepository].
final Provider<CompletionRepository> completionRepositoryProvider =
    Provider<CompletionRepository>((Ref ref) {
      return DriftCompletionRepository(
        database: ref.watch(appDatabaseProvider),
        clock: ref.watch(clockProvider),
        timezoneService: ref.watch(timezoneServiceProvider),
      );
    });
