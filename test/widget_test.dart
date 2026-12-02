import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/database/database_provider.dart';
import 'package:habit_on/data/repositories/alarm_mapping_repository.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/alarm_platform_service.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_state.dart';
import 'package:habit_on/main.dart';
import 'package:habit_on/shared/models/habit.dart';

class _FixedClock implements Clock {
  const _FixedClock(this._now);
  final DateTime _now;

  @override
  DateTime now() => _now;
}

class _FixedTimezoneService implements TimezoneService {
  const _FixedTimezoneService(this._tz);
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

void main() {
  Future<({AppDatabase db, Widget app})> createTestApp({
    bool onboardingCompleted = false,
    DateTime? fixedNow,
    AlarmPlatformService? alarmPlatformService,
  }) async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    if (onboardingCompleted) {
      await DriftPreferencesRepository(
        database: db,
        clock: _FixedClock(fixedNow ?? DateTime(2026, 12, 2, 9, 0)),
      ).setOnboardingCompleted(true);
    }

    final Widget app = ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        splashDelayProvider.overrideWithValue(const Duration(milliseconds: 20)),
        clockProvider.overrideWithValue(
          _FixedClock(fixedNow ?? DateTime(2026, 12, 2, 9, 0)),
        ),
        timezoneServiceProvider.overrideWithValue(
          const _FixedTimezoneService('Asia/Kolkata'),
        ),
        alarmPlatformServiceProvider.overrideWithValue(
          alarmPlatformService ?? _WidgetFakeAlarmPlatformService(),
        ),
      ],
      child: const HabitOnApp(),
    );

    return (db: db, app: app);
  }

  Future<void> cleanupTestApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await db.close();
  }

  testWidgets(
    'Splash transitions to Onboarding on first run and persists completion',
    (WidgetTester tester) async {
      final setup = await createTestApp(onboardingCompleted: false);

      await tester.pumpWidget(setup.app);

      expect(find.text('Habit'), findsOneWidget);
      expect(find.text('ON'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.text('Habits that actually fire on time.'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('No habits created yet'), findsOneWidget);

      final AppPreferencesData persistedPrefs =
          await DriftPreferencesRepository(
            database: setup.db,
            clock: _FixedClock(DateTime(2026, 12, 2, 9, 0)),
          ).getPreferences();
      expect(persistedPrefs.onboardingCompleted, isTrue);

      await cleanupTestApp(tester, setup.db);
    },
  );

  testWidgets(
    'Bottom navigation switches tabs and persists theme/snooze preferences',
    (WidgetTester tester) async {
      final setup = await createTestApp(
        onboardingCompleted: true,
        fixedNow: DateTime(2026, 12, 2, 14, 0),
      );

      await tester.pumpWidget(setup.app);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.text('Good afternoon'), findsOneWidget);

      await tester.tap(find.text('Statistics'));
      await tester.pumpAndSettle();
      expect(find.text('Calendar & History'), findsOneWidget);

      await tester.tap(find.text('Calendar & History'));
      await tester.pumpAndSettle();
      expect(find.text('No habit history yet'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppThemePreference.light.label));
      await tester.pumpAndSettle();

      final MaterialApp appWidget = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );
      expect(appWidget.theme?.brightness, Brightness.light);
      expect(
        appWidget.theme?.scaffoldBackgroundColor,
        AppColors.lightBackground,
      );

      await tester.ensureVisible(find.text('10 min'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10 min'));
      await tester.pumpAndSettle();

      final AppPreferencesData persisted = await DriftPreferencesRepository(
        database: setup.db,
        clock: _FixedClock(DateTime(2026, 12, 2, 14, 0)),
      ).getPreferences();
      expect(persisted.themePreference, AppThemePreference.light);
      expect(persisted.defaultSnoozeMinutes, 10);

      await cleanupTestApp(tester, setup.db);
    },
  );

  testWidgets(
    'Full UI habit CRUD flow: create, edit, archive, restore, and delete with confirmation',
    (WidgetTester tester) async {
      final setup = await createTestApp(onboardingCompleted: true);

      await tester.pumpWidget(setup.app);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      // 1. Navigate to New Habit form and test empty validation.
      await tester.tap(find.text('Add Habit'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Habit'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a habit name.'), findsOneWidget);

      // 2. Create habit in SQLite.
      await tester.enterText(find.byType(TextFormField).first, 'Morning Read');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Read 10 pages after waking up',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Habit'));
      await tester.pumpAndSettle();

      expect(find.text('Morning Read'), findsOneWidget);
      expect(find.text('Read 10 pages after waking up'), findsOneWidget);
      expect(find.text('0 of 1 completed'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('0d'), findsOneWidget);

      // 2b. Complete habit from HomeCard, verify streak & Undo snackbar, then undo.
      await tester.tap(find.byTooltip('Mark Morning Read completed'));
      await tester.pumpAndSettle();

      expect(find.text('1 of 1 completed'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('1d'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('0 of 1 completed'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('0d'), findsOneWidget);

      // 3. Tap card to open Edit Habit form and verify saved values load.
      await tester.tap(find.text('Morning Read'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Habit'), findsOneWidget);
      expect(find.text('Update Habit'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Deep Reading');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update Habit'));
      await tester.pumpAndSettle();

      expect(find.text('Deep Reading'), findsOneWidget);
      expect(find.text('Morning Read'), findsNothing);

      // 4. Archive and Restore habit via card options menu.
      ScaffoldMessenger.of(
        tester.element(find.text('Deep Reading')),
      ).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byTooltip('Habit options for Deep Reading'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Habit options for Deep Reading'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();

      expect(find.text('No habits created yet'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Archived Habits (1)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Archived Habits (1)'), findsOneWidget);

      await tester.tap(find.text('Archived Habits (1)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Deep Reading'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Deep Reading'), findsOneWidget);

      ScaffoldMessenger.of(
        tester.element(find.text('Deep Reading')),
      ).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byTooltip('Habit options for Deep Reading'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Habit options for Deep Reading'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();

      expect(find.text('0 of 1 completed'), findsOneWidget);
      expect(find.text('Deep Reading'), findsOneWidget);

      // 5. Delete habit with confirmation dialog (cancel first, then confirm).
      ScaffoldMessenger.of(
        tester.element(find.text('Deep Reading')),
      ).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byTooltip('Habit options for Deep Reading'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Habit options for Deep Reading'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Habit Permanently?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Deep Reading'), findsOneWidget);

      await tester.ensureVisible(
        find.byTooltip('Habit options for Deep Reading'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Habit options for Deep Reading'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Deep Reading'), findsNothing);
      expect(find.text('No habits created yet'), findsOneWidget);

      await cleanupTestApp(tester, setup.db);
    },
  );

  testWidgets(
    'Unscheduled habit displays Rest day state and disables completion button',
    (WidgetTester tester) async {
      // 2026-12-02 is Wednesday; schedule habit for Mondays only.
      final DateTime wednesday = DateTime.utc(2026, 12, 2, 4, 0);
      final setup = await createTestApp(
        onboardingCompleted: true,
        fixedNow: wednesday,
      );

      await DriftHabitRepository(
        database: setup.db,
        clock: _FixedClock(wednesday),
        timezoneService: const _FixedTimezoneService('Asia/Kolkata'),
      ).createHabit(
        HabitInput(
          name: 'Monday Review',
          iconKey: 'bolt',
          colorValue: AppColors.primary.toARGB32(),
          scheduledHour: 9,
          scheduledMinute: 0,
          repeatType: HabitRepeatType.customWeekdays,
          weekdaysMask: WeekdayMask.bitForWeekday(DateTime.monday),
          alarmEnabled: false,
          notificationEnabled: true,
          snoozeMinutes: 5,
        ),
      );

      await tester.pumpWidget(setup.app);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.text('Monday Review'), findsOneWidget);
      expect(find.text('Rest day'), findsOneWidget);
      expect(find.text('0 of 0 completed'), findsOneWidget);

      final Finder disabledToggle = find.byTooltip(
        'Monday Review is not scheduled today',
      );
      expect(disabledToggle, findsOneWidget);

      // Tapping disabled toggle must not mark it completed.
      await tester.tap(disabledToggle);
      await tester.pumpAndSettle();
      expect(find.text('Rest day'), findsOneWidget);
      expect(find.text('Completed'), findsNothing);

      await cleanupTestApp(tester, setup.db);
    },
  );

  testWidgets(
    'Habit alarm UI honestly shows fallback mode and upgrades via Settings rationale flow',
    (WidgetTester tester) async {
      final _WidgetFakeAlarmPlatformService fakeAlarm =
          _WidgetFakeAlarmPlatformService(exactGranted: false);
      final setup = await createTestApp(
        onboardingCompleted: true,
        alarmPlatformService: fakeAlarm,
      );

      final Habit created =
          await DriftHabitRepository(
            database: setup.db,
            clock: _FixedClock(DateTime(2026, 12, 2, 9, 0)),
            timezoneService: const _FixedTimezoneService('Asia/Kolkata'),
          ).createHabit(
            HabitInput(
              name: 'Morning Run',
              iconKey: 'bolt',
              colorValue: AppColors.primary.toARGB32(),
              scheduledHour: 10,
              scheduledMinute: 0,
              repeatType: HabitRepeatType.daily,
              weekdaysMask: WeekdayMask.allDays,
              alarmEnabled: true,
              notificationEnabled: true,
              snoozeMinutes: 5,
            ),
          );

      await tester.pumpWidget(setup.app);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      // Startup reconciliation syncs fallback honestly without false native claim.
      expect(find.text('Fallback alert'), findsOneWidget);
      expect(find.text('Native alarm'), findsNothing);
      final HabitAlarmMapping? beforeMapping =
          await DriftAlarmMappingRepository(
            database: setup.db,
            clock: _FixedClock(DateTime(2026, 12, 2, 9, 0)),
          ).getMapping(created.id);
      expect(
        beforeMapping?.deliveryMode,
        AlarmDeliveryMode.notificationFallback,
      );

      // Navigate to Settings -> see diagnostic status -> open rationale & grant.
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Allow Permissions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Allow Permissions'));
      await tester.pumpAndSettle();

      expect(find.text('Allow Reliable Habit Alarms'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Navigate back Home -> upgraded to Native alarm.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Native alarm'), findsOneWidget);

      await cleanupTestApp(tester, setup.db);
    },
  );
}

class _WidgetFakeAlarmPlatformService implements AlarmPlatformService {
  _WidgetFakeAlarmPlatformService({this.exactGranted = true});

  bool exactGranted;
  final Map<String, HabitAlarmConfig> scheduled = <String, HabitAlarmConfig>{};

  @override
  Future<AlarmPermissionState> checkAlarmPermissions() async {
    return AlarmPermissionState(
      exactAlarmGranted: exactGranted,
      notificationsGranted: true,
      canScheduleNativeAlarm: exactGranted,
      requiresUserSettings: !exactGranted,
      isSupported: true,
      platform: 'android',
      statusMessage: exactGranted
          ? 'Exact alarms enabled.'
          : 'Exact alarms disabled; fallback active.',
    );
  }

  @override
  Future<AlarmPermissionState> requestAlarmPermissions() async {
    exactGranted = true;
    return checkAlarmPermissions();
  }

  @override
  Future<bool> openAlarmPermissionSettings() async => true;

  @override
  Future<AlarmScheduleResult> scheduleAlarm(HabitAlarmConfig config) async {
    scheduled[config.habitId] = config;
    return AlarmScheduleResult(
      habitId: config.habitId,
      platformAlarmId: config.habitId,
      deliveryMode: exactGranted
          ? AlarmDeliveryMode.nativeAlarm
          : AlarmDeliveryMode.notificationFallback,
      success: true,
      nextTriggerUtcMillis: config.nextTriggerUtcMillis,
      timezoneId: config.timezoneId,
    );
  }

  @override
  Future<AlarmScheduleResult> updateAlarm(HabitAlarmConfig config) =>
      scheduleAlarm(config);

  @override
  Future<bool> cancelAlarm(String habitId) async =>
      scheduled.remove(habitId) != null;

  @override
  Future<int> cancelAllHabitAlarms() async {
    final int count = scheduled.length;
    scheduled.clear();
    return count;
  }

  @override
  Future<List<ScheduledAlarmInfo>> getScheduledAlarms() async =>
      const <ScheduledAlarmInfo>[];

  @override
  Future<AlarmReconciliationResult> reconcileScheduledAlarms(
    List<HabitAlarmConfig> desiredAlarms,
  ) async {
    final List<AlarmScheduleResult> results = <AlarmScheduleResult>[];
    for (final HabitAlarmConfig config in desiredAlarms) {
      results.add(await scheduleAlarm(config));
    }
    return AlarmReconciliationResult(
      results: results,
      cancelledHabitIds: const <String>[],
      scheduledAlarms: const <ScheduledAlarmInfo>[],
      permissionState: await checkAlarmPermissions(),
    );
  }
}
