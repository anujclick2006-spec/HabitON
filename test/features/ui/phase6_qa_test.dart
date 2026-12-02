import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/database/database_provider.dart';
import 'package:habit_on/data/repositories/alarm_mapping_repository.dart';
import 'package:habit_on/data/repositories/completion_repository.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/alarm_platform_service.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_state.dart';
import 'package:habit_on/main.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

class _QaClock implements Clock {
  _QaClock(this._now);

  DateTime _now;

  void setNow(DateTime next) => _now = next;

  @override
  DateTime now() => _now;
}

class _QaTimezoneService implements TimezoneService {
  const _QaTimezoneService(this._tz);

  final String _tz;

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

class _QaAlarmService implements AlarmPlatformService {
  @override
  Future<AlarmPermissionState> checkAlarmPermissions() async {
    return const AlarmPermissionState(
      exactAlarmGranted: true,
      notificationsGranted: true,
      canScheduleNativeAlarm: true,
      requiresUserSettings: false,
      isSupported: true,
      platform: 'android',
      statusMessage: 'Exact alarms and notifications are active.',
    );
  }

  @override
  Future<AlarmPermissionState> requestAlarmPermissions() =>
      checkAlarmPermissions();

  @override
  Future<bool> openAlarmPermissionSettings() async => true;

  @override
  Future<AlarmScheduleResult> scheduleAlarm(HabitAlarmConfig config) async {
    return AlarmScheduleResult(
      habitId: config.habitId,
      platformAlarmId: config.habitId,
      deliveryMode: AlarmDeliveryMode.nativeAlarm,
      success: true,
      nextTriggerUtcMillis: config.nextTriggerUtcMillis,
      timezoneId: config.timezoneId,
    );
  }

  @override
  Future<AlarmScheduleResult> updateAlarm(HabitAlarmConfig config) =>
      scheduleAlarm(config);

  @override
  Future<bool> cancelAlarm(String habitId) async => true;

  @override
  Future<int> cancelAllHabitAlarms() async => 0;

  @override
  Future<List<ScheduledAlarmInfo>> getScheduledAlarms() async =>
      const <ScheduledAlarmInfo>[];

  @override
  Future<AlarmReconciliationResult> reconcileScheduledAlarms(
    List<HabitAlarmConfig> desiredAlarms,
  ) async {
    return AlarmReconciliationResult(
      results: <AlarmScheduleResult>[
        for (final HabitAlarmConfig item in desiredAlarms)
          await scheduleAlarm(item),
      ],
      cancelledHabitIds: const <String>[],
      scheduledAlarms: const <ScheduledAlarmInfo>[],
      permissionState: await checkAlarmPermissions(),
    );
  }
}

void main() {
  group('Phase 6 QA & Accessibility Suite', () {
    testWidgets(
      'Renders Onboarding, Home, HabitForm, Statistics, History, and Settings cleanly at 1.4x font scale on 360x800',
      (WidgetTester tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 800);
        await tester.binding.setSurfaceSize(const Size(360, 800));
        tester.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(() async {
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        bool dbClosed = false;
        addTearDown(() async {
          if (!dbClosed) {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(Duration.zero);
            await db.close();
          }
        });
        final _QaClock clock = _QaClock(DateTime(2026, 12, 2, 9, 30));
        const _QaTimezoneService tz = _QaTimezoneService('Asia/Kolkata');

        final DriftHabitRepository habitRepo = DriftHabitRepository(
          database: db,
          clock: clock,
          timezoneService: tz,
        );
        final DriftCompletionRepository completionRepo =
            DriftCompletionRepository(
              database: db,
              clock: clock,
              timezoneService: tz,
            );

        final Habit h1 = await habitRepo.createHabit(
          HabitInput(
            name: 'Morning Mobility Stretch Routine',
            description: 'Spine decompression & hip openers',
            iconKey: 'fitness',
            colorValue: AppColors.primary.toARGB32(),
            scheduledHour: 7,
            scheduledMinute: 0,
            repeatType: HabitRepeatType.daily,
            weekdaysMask: WeekdayMask.allDays,
            alarmEnabled: true,
            notificationEnabled: true,
            snoozeMinutes: 5,
          ),
        );
        await completionRepo.markCompleted(habitId: h1.id);

        final Widget app = ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            splashDelayProvider.overrideWithValue(
              const Duration(milliseconds: 10),
            ),
            clockProvider.overrideWithValue(clock),
            timezoneServiceProvider.overrideWithValue(tz),
            alarmPlatformServiceProvider.overrideWithValue(_QaAlarmService()),
          ],
          child: const HabitOnApp(),
        );

        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpAndSettle();

        // Onboarding slides 1..4 at 1.4x font scaling.
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Get Started'));
        await tester.pumpAndSettle();

        // Home screen at 1.4x font scaling (scroll to verify habit card below the fold).
        await tester.scrollUntilVisible(
          find.text('Morning Mobility Stretch Routine'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Morning Mobility Stretch Routine'), findsOneWidget);

        // Habit Form screen at 1.4x font scaling.
        await tester.tap(find.text('Add Habit'));
        await tester.pumpAndSettle();
        expect(find.text('New Habit'), findsOneWidget);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Cancel'));
        await tester.pumpAndSettle();

        // Statistics screen (scroll through charts & heatmap).
        await tester.tap(find.text('Statistics'));
        await tester.pumpAndSettle();
        expect(find.text('Statistics'), findsWidgets);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
        await tester.pumpAndSettle();

        // History screen (opened via Calendar & History action on Statistics).
        await tester.tap(find.byTooltip('Calendar & History'));
        await tester.pumpAndSettle();
        expect(find.text('Calendar & History'), findsOneWidget);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Settings screen (scroll through preferences & diagnostics).
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(find.text('Settings'), findsWidgets);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
        await tester.pumpAndSettle();

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
        dbClosed = true;
        await db.close();
      },
    );

    test(
      'Permanent habit deletion cascades to completions, schedule history, and alarm mappings',
      () async {
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        final _QaClock clock = _QaClock(DateTime(2026, 12, 2, 8, 0));
        const _QaTimezoneService tz = _QaTimezoneService('Asia/Kolkata');

        final DriftHabitRepository habitRepo = DriftHabitRepository(
          database: db,
          clock: clock,
          timezoneService: tz,
        );
        final DriftCompletionRepository completionRepo =
            DriftCompletionRepository(
              database: db,
              clock: clock,
              timezoneService: tz,
            );
        final DriftAlarmMappingRepository mappingRepo =
            DriftAlarmMappingRepository(database: db, clock: clock);

        final Habit habit = await habitRepo.createHabit(
          HabitInput(
            name: 'Cascade Check',
            description: null,
            iconKey: 'water',
            colorValue: AppColors.cyan.toARGB32(),
            scheduledHour: 8,
            scheduledMinute: 0,
            repeatType: HabitRepeatType.daily,
            weekdaysMask: WeekdayMask.allDays,
            alarmEnabled: true,
            notificationEnabled: true,
            snoozeMinutes: 5,
          ),
        );
        await completionRepo.markCompleted(habitId: habit.id);
        await mappingRepo.upsertFromResult(
          AlarmScheduleResult(
            habitId: habit.id,
            platformAlarmId: '12345',
            deliveryMode: AlarmDeliveryMode.nativeAlarm,
            success: true,
            nextTriggerUtcMillis: clock.now().millisecondsSinceEpoch + 3600000,
            timezoneId: 'Asia/Kolkata',
          ),
        );

        expect(await habitRepo.getScheduleHistory(habit.id), hasLength(1));
        expect(
          await completionRepo.getCompletionsForHabit(habit.id),
          hasLength(1),
        );
        expect(await mappingRepo.getMapping(habit.id), isNotNull);

        await habitRepo.deleteHabit(habit.id);

        expect(await habitRepo.getHabitById(habit.id), isNull);
        expect(await habitRepo.getScheduleHistory(habit.id), isEmpty);
        expect(await completionRepo.getCompletionsForHabit(habit.id), isEmpty);
        expect(await mappingRepo.getMapping(habit.id), isNull);

        await db.close();
      },
    );

    test(
      'StreakCalculator preserves streak across unscheduled days and evaluation end cutoff',
      () {
        const StreakCalculator calculator = StreakCalculator();
        final LocalDate created = LocalDate(2026, 11, 23); // Monday
        final DateTime utcNow = DateTime.utc(2026, 11, 23, 6, 0);
        final int monWedFriMask = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);

        final Habit habit = Habit(
          id: 'habit-mwf',
          name: 'MWF Workout',
          description: null,
          iconKey: 'fitness',
          colorValue: AppColors.primary.toARGB32(),
          scheduledHour: 7,
          scheduledMinute: 0,
          repeatType: HabitRepeatType.customWeekdays,
          weekdaysMask: monWedFriMask,
          alarmEnabled: true,
          notificationEnabled: true,
          snoozeMinutes: 5,
          isArchived: false,
          createdAtUtc: utcNow,
          updatedAtUtc: utcNow,
          createdLocalDate: created,
          timezoneId: 'Asia/Kolkata',
        );
        final List<HabitScheduleRule> rules = <HabitScheduleRule>[
          HabitScheduleRule(
            id: 'rule-1',
            habitId: habit.id,
            effectiveFromDate: created,
            weekdaysMask: monWedFriMask,
            scheduledHour: 7,
            scheduledMinute: 0,
            timezoneId: 'Asia/Kolkata',
            createdAtUtc: utcNow,
          ),
        ];

        final List<HabitCompletion> completions = <HabitCompletion>[
          HabitCompletion(
            id: 'c1',
            habitId: habit.id,
            localDate: LocalDate(2026, 11, 23),
            completedAtUtc: utcNow,
            timezoneId: 'Asia/Kolkata',
            timezoneOffsetMinutes: 330,
          ),
          HabitCompletion(
            id: 'c2',
            habitId: habit.id,
            localDate: LocalDate(2026, 11, 25),
            completedAtUtc: utcNow,
            timezoneId: 'Asia/Kolkata',
            timezoneOffsetMinutes: 330,
          ),
        ];

        // On Thursday (unscheduled), streak of 2 (Mon + Wed) stays intact without incrementing.
        final HabitStreakResult thursdayResult = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: completions,
          today: LocalDate(2026, 11, 26),
        );
        expect(thursdayResult.currentStreak, 2);
        expect(thursdayResult.longestStreak, 2);
        expect(thursdayResult.todayStatus, TodayHabitStatus.unscheduled);
        expect(thursdayResult.totalEligibleScheduledDays, 2);
        expect(thursdayResult.completionPercentage, 100.0);

        // On Friday before completion, streak remains 2 because Friday hasn't ended yet.
        final HabitStreakResult fridayPending = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: completions,
          today: LocalDate(2026, 11, 27),
        );
        expect(fridayPending.currentStreak, 2);
        expect(fridayPending.todayStatus, TodayHabitStatus.pending);
      },
    );
  });
}
