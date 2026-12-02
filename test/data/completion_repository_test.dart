import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/database/database_provider.dart';
import 'package:habit_on/data/repositories/completion_repository.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/features/habits/presentation/completion_providers.dart';
import 'package:habit_on/features/habits/presentation/habit_providers.dart';
import 'package:habit_on/features/statistics/domain/statistics_calculator.dart';
import 'package:habit_on/features/statistics/presentation/statistics_providers.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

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

HabitInput _habitInput({
  String name = 'Evening Journal',
  int hour = 21,
  int minute = 0,
  int weekdaysMask = WeekdayMask.allDays,
}) {
  return HabitInput(
    name: name,
    iconKey: 'journal',
    colorValue: 0xFF7C3AED,
    scheduledHour: hour,
    scheduledMinute: minute,
    repeatType: weekdaysMask == WeekdayMask.allDays
        ? HabitRepeatType.daily
        : HabitRepeatType.customWeekdays,
    weekdaysMask: weekdaysMask,
    alarmEnabled: true,
    notificationEnabled: true,
    snoozeMinutes: 5,
  );
}

void main() {
  group('DriftCompletionRepository & historical rules', () {
    late AppDatabase db;
    late _MutableClock clock;
    late _MutableTimezoneService tz;
    late DriftHabitRepository habitRepo;
    late DriftCompletionRepository completionRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      // 2026-12-01 07:00 IST (01:30 UTC) — well before 21:00 alarm time.
      clock = _MutableClock(DateTime.utc(2026, 12, 1, 1, 30));
      tz = _MutableTimezoneService('Asia/Kolkata');
      habitRepo = DriftHabitRepository(
        database: db,
        clock: clock,
        timezoneService: tz,
      );
      completionRepo = DriftCompletionRepository(
        database: db,
        clock: clock,
        timezoneService: tz,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'completes habit before alarm time, prevents duplicates, and supports undo',
      () async {
        final Habit habit = await habitRepo.createHabit(_habitInput(hour: 21));

        final HabitCompletion created = await completionRepo.markCompleted(
          habitId: habit.id,
        );
        expect(created.localDate, const LocalDate(2026, 12, 1));
        expect(created.timezoneId, 'Asia/Kolkata');
        expect(created.timezoneOffsetMinutes, 330);

        // Duplicate attempt on the same local date is rejected and keeps 1 record.
        await expectLater(
          completionRepo.markCompleted(habitId: habit.id),
          throwsA(isA<ValidationException>()),
        );
        expect(
          await completionRepo.getCompletionsForHabit(habit.id),
          hasLength(1),
        );

        // Undo deletes the completion record safely; undoing again returns false.
        expect(await completionRepo.undoCompletion(habitId: habit.id), isTrue);
        expect(await completionRepo.getCompletionsForHabit(habit.id), isEmpty);
        expect(await completionRepo.undoCompletion(habitId: habit.id), isFalse);

        // Can re-complete after undo.
        await completionRepo.markCompleted(habitId: habit.id);
        expect(
          await completionRepo.getCompletionsForHabit(habit.id),
          hasLength(1),
        );
      },
    );

    test(
      'rejects future dates, pre-creation dates, archived habits, and unscheduled days',
      () async {
        final int monWedFri = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);
        // Created Tuesday Dec 1, 2026 (unscheduled on Tuesday!).
        final Habit habit = await habitRepo.createHabit(
          _habitInput(weekdaysMask: monWedFri),
        );

        // Future date rejected.
        await expectLater(
          completionRepo.markCompleted(
            habitId: habit.id,
            date: const LocalDate(2026, 12, 2),
          ),
          throwsA(isA<ValidationException>()),
        );

        // Unscheduled Tuesday rejected.
        await expectLater(
          completionRepo.markCompleted(habitId: habit.id),
          throwsA(isA<ValidationException>()),
        );

        // Advance to Wednesday Dec 2 -> eligible.
        clock.setNow(DateTime.utc(2026, 12, 2, 4, 0));
        await completionRepo.markCompleted(habitId: habit.id);

        // Pre-creation date (Nov 30) rejected.
        await expectLater(
          completionRepo.markCompleted(
            habitId: habit.id,
            date: const LocalDate(2026, 11, 30),
          ),
          throwsA(isA<ValidationException>()),
        );

        // Archived habit cannot be completed until restored; history preserved.
        await habitRepo.archiveHabit(habit.id);
        clock.setNow(DateTime.utc(2026, 12, 4, 4, 0)); // Friday
        await expectLater(
          completionRepo.markCompleted(habitId: habit.id),
          throwsA(isA<ValidationException>()),
        );

        await habitRepo.restoreHabit(habit.id);
        await completionRepo.markCompleted(habitId: habit.id);
        expect(
          await completionRepo.getCompletionsForHabit(habit.id),
          hasLength(2),
        );
      },
    );

    test(
      'timezone switch preserves past local completion dates while storing new timezone',
      () async {
        final Habit habit = await habitRepo.createHabit(_habitInput());
        await completionRepo.markCompleted(habitId: habit.id);

        // Travel to America/New_York on Dec 2 (EST -05:00 -> -300 min).
        tz.setTimezone('America/New_York');
        clock.setNow(DateTime.utc(2026, 12, 2, 15, 0));
        await completionRepo.markCompleted(habitId: habit.id);

        final List<HabitCompletion> records = await completionRepo
            .getCompletionsForHabit(habit.id);
        expect(records, hasLength(2));

        expect(records[0].localDate, const LocalDate(2026, 12, 1));
        expect(records[0].timezoneId, 'Asia/Kolkata');
        expect(records[0].timezoneOffsetMinutes, 330);

        expect(records[1].localDate, const LocalDate(2026, 12, 2));
        expect(records[1].timezoneId, 'America/New_York');
        expect(records[1].timezoneOffsetMinutes, -300);
      },
    );

    test(
      'schedule changes affect completion eligibility starting next local day only',
      () async {
        // Tuesday Dec 1 created as Daily.
        final Habit habit = await habitRepo.createHabit(
          _habitInput(weekdaysMask: WeekdayMask.allDays),
        );
        await completionRepo.markCompleted(habitId: habit.id);

        // On Tuesday Dec 1, change schedule to Mon/Wed/Fri (effective Wednesday Dec 2).
        final int mwf = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);
        await habitRepo.updateHabit(habit.id, _habitInput(weekdaysMask: mwf));

        // Tuesday Dec 1 historical completion remains valid; undo & re-complete still follows Dec 1's Daily rule!
        await completionRepo.undoCompletion(
          habitId: habit.id,
          date: const LocalDate(2026, 12, 1),
        );
        await completionRepo.markCompleted(
          habitId: habit.id,
          date: const LocalDate(2026, 12, 1),
        );

        // On Thursday Dec 3 (now under MWF rule), completion must be rejected as unscheduled.
        clock.setNow(DateTime.utc(2026, 12, 3, 5, 0));
        await expectLater(
          completionRepo.markCompleted(habitId: habit.id),
          throwsA(isA<ValidationException>()),
        );
      },
    );
  });

  group('StatisticsCalculator, Riverpod providers, and restart persistence', () {
    test(
      'persists completions across DB close/reopen and computes weekly/monthly statistics',
      () async {
        final Directory tempDir = await Directory.systemTemp.createTemp(
          'habit_on_phase3_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final File dbFile = File('${tempDir.path}/phase3_test.sqlite');
        final _MutableClock clock = _MutableClock(
          DateTime.utc(2026, 11, 30, 4, 0),
        );
        final _MutableTimezoneService tz = _MutableTimezoneService(
          'Asia/Kolkata',
        );

        final AppDatabase firstDb = AppDatabase(NativeDatabase(dbFile));
        final DriftHabitRepository habitRepo = DriftHabitRepository(
          database: firstDb,
          clock: clock,
          timezoneService: tz,
        );
        final DriftCompletionRepository completionRepo =
            DriftCompletionRepository(
              database: firstDb,
              clock: clock,
              timezoneService: tz,
            );

        final Habit h1 = await habitRepo.createHabit(
          _habitInput(name: 'Meditate', weekdaysMask: WeekdayMask.allDays),
        );
        // Complete Mon Nov 30, Tue Dec 1, Wed Dec 2.
        await completionRepo.markCompleted(habitId: h1.id);
        clock.setNow(DateTime.utc(2026, 12, 1, 4, 0));
        await completionRepo.markCompleted(habitId: h1.id);
        clock.setNow(DateTime.utc(2026, 12, 2, 4, 0));
        await completionRepo.markCompleted(habitId: h1.id);

        await firstDb.close();

        // Reopen DB on disk & verify via Riverpod providers.
        final AppDatabase reopenedDb = AppDatabase(NativeDatabase(dbFile));
        addTearDown(reopenedDb.close);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(reopenedDb),
            clockProvider.overrideWithValue(clock),
            timezoneServiceProvider.overrideWithValue(tz),
          ],
        );
        addTearDown(container.dispose);

        final ProviderSubscription<AsyncValue<OverallStatisticsSummary>> sub =
            container.listen(
              overallStatisticsProvider,
              (
                AsyncValue<OverallStatisticsSummary>? previous,
                AsyncValue<OverallStatisticsSummary> next,
              ) {},
              fireImmediately: true,
            );
        addTearDown(sub.close);

        await container.read(localTimezoneIdProvider.future);
        await container.read(allHabitsProvider.future);
        await container.read(allScheduleHistoryProvider.future);
        await container.read(allCompletionsProvider.future);

        final AsyncValue<OverallStatisticsSummary> statsAsync = container.read(
          overallStatisticsProvider,
        );
        expect(statsAsync.hasValue, isTrue);

        final OverallStatisticsSummary summary = statsAsync.value!;
        expect(summary.bestCurrentStreak, 3);
        expect(summary.bestLongestStreak, 3);
        expect(summary.totalCompletedDays, 3);
        expect(summary.overallCompletionPercentage, 100.0);

        final HabitStreakResult? habitStats = container.read(
          habitStreakProvider(h1.id),
        );
        expect(habitStats?.todayStatus, TodayHabitStatus.completed);

        final WeeklyCompletionSummary? weekly = container.read(
          weeklySummaryProvider,
        );
        expect(weekly?.startDate, const LocalDate(2026, 11, 30));
        expect(weekly?.totalCompleted, 3);
        expect(weekly?.completionPercentage, 100.0);

        final MonthlyCompletionSummary? monthly = container.read(
          monthlySummaryProvider,
        );
        expect(monthly?.year, 2026);
        expect(monthly?.month, 12);
        expect(monthly?.days, hasLength(31));
        expect(monthly?.totalCompleted, 2); // Dec 1 & Dec 2
      },
    );
  });
}
