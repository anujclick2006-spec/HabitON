import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/database/app_database.dart';
import 'package:habit_on/data/repositories/alarm_mapping_repository.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/alarms/application/alarm_sync_coordinator.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/alarm_platform_service.dart';
import 'package:habit_on/features/alarms/domain/next_alarm_calculator.dart';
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

class _FakeAlarmPlatformService implements AlarmPlatformService {
  bool exactGranted = true;
  bool notificationsGranted = true;
  int scheduleCalls = 0;
  int updateCalls = 0;
  final Map<String, HabitAlarmConfig> active = <String, HabitAlarmConfig>{};

  @override
  Future<AlarmPermissionState> checkAlarmPermissions() async {
    return AlarmPermissionState(
      exactAlarmGranted: exactGranted,
      notificationsGranted: notificationsGranted,
      canScheduleNativeAlarm: exactGranted && notificationsGranted,
      requiresUserSettings: !exactGranted,
      isSupported: true,
      platform: 'android',
    );
  }

  @override
  Future<AlarmPermissionState> requestAlarmPermissions() {
    exactGranted = true;
    notificationsGranted = true;
    return checkAlarmPermissions();
  }

  @override
  Future<bool> openAlarmPermissionSettings() async => true;

  @override
  Future<AlarmScheduleResult> scheduleAlarm(HabitAlarmConfig config) async {
    scheduleCalls++;
    return _scheduleInternal(config);
  }

  @override
  Future<AlarmScheduleResult> updateAlarm(HabitAlarmConfig config) async {
    updateCalls++;
    return _scheduleInternal(config);
  }

  AlarmScheduleResult _scheduleInternal(HabitAlarmConfig config) {
    if (exactGranted && notificationsGranted) {
      active[config.habitId] = config;
      return AlarmScheduleResult(
        habitId: config.habitId,
        platformAlarmId: 'native-${config.habitId}',
        deliveryMode: AlarmDeliveryMode.nativeAlarm,
        success: true,
        nextTriggerUtcMillis: config.nextTriggerUtcMillis,
        timezoneId: config.timezoneId,
      );
    }
    if (config.notificationEnabled && notificationsGranted) {
      active[config.habitId] = config;
      return AlarmScheduleResult(
        habitId: config.habitId,
        platformAlarmId: 'fallback-${config.habitId}',
        deliveryMode: AlarmDeliveryMode.notificationFallback,
        success: true,
        nextTriggerUtcMillis: config.nextTriggerUtcMillis,
        timezoneId: config.timezoneId,
      );
    }
    active.remove(config.habitId);
    return AlarmScheduleResult(
      habitId: config.habitId,
      platformAlarmId: config.habitId,
      deliveryMode: AlarmDeliveryMode.permissionDenied,
      success: false,
      timezoneId: config.timezoneId,
      errorCode: 'permission_denied',
    );
  }

  @override
  Future<bool> cancelAlarm(String habitId) async {
    return active.remove(habitId) != null;
  }

  @override
  Future<int> cancelAllHabitAlarms() async {
    final int count = active.length;
    active.clear();
    return count;
  }

  @override
  Future<List<ScheduledAlarmInfo>> getScheduledAlarms() async {
    return active.values
        .map(
          (HabitAlarmConfig c) => ScheduledAlarmInfo(
            habitId: c.habitId,
            platformAlarmId: exactGranted
                ? 'native-${c.habitId}'
                : 'fallback-${c.habitId}',
            deliveryMode: exactGranted
                ? AlarmDeliveryMode.nativeAlarm
                : AlarmDeliveryMode.notificationFallback,
            isPending: true,
            nextTriggerUtcMillis: c.nextTriggerUtcMillis,
            hour: c.hour,
            minute: c.minute,
            weekdays: c.weekdays,
            timezoneId: c.timezoneId,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<AlarmReconciliationResult> reconcileScheduledAlarms(
    List<HabitAlarmConfig> desiredAlarms,
  ) async {
    final Set<String> desiredIds = desiredAlarms
        .map((HabitAlarmConfig c) => c.habitId)
        .toSet();
    final List<String> cancelled = active.keys
        .where((String id) => !desiredIds.contains(id))
        .toList(growable: false);
    for (final String id in cancelled) {
      active.remove(id);
    }
    final List<AlarmScheduleResult> results = <AlarmScheduleResult>[];
    for (final HabitAlarmConfig config in desiredAlarms) {
      results.add(_scheduleInternal(config));
    }
    return AlarmReconciliationResult(
      results: results,
      cancelledHabitIds: cancelled,
      scheduledAlarms: await getScheduledAlarms(),
      permissionState: await checkAlarmPermissions(),
    );
  }
}

void main() {
  group('NextAlarmCalculator', () {
    test('picks same day when scheduled time is strictly in the future', () {
      // 2026-12-01 06:00 IST (UTC+05:30) == 2026-12-01 00:30 UTC
      final DateTime nowUtc = DateTime.utc(2026, 12, 1, 0, 30);
      final DateTime? next = NextAlarmCalculator.computeNextTriggerUtc(
        now: nowUtc,
        timezoneId: 'Asia/Kolkata',
        hour: 7,
        minute: 30,
        weekdaysMask: WeekdayMask.allDays,
      );
      // 2026-12-01 07:30 IST == 02:00 UTC
      expect(next, DateTime.utc(2026, 12, 1, 2, 0));
    });

    test(
      'rolls over to next matching custom weekday when time already passed',
      () {
        // 2026-12-01 is Tuesday; 10:00 IST == 04:30 UTC. Schedule Mon/Wed/Fri 07:30 IST.
        final DateTime nowUtc = DateTime.utc(2026, 12, 1, 4, 30);
        final int mwfMask = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);
        final DateTime? next = NextAlarmCalculator.computeNextTriggerUtc(
          now: nowUtc,
          timezoneId: 'Asia/Kolkata',
          hour: 7,
          minute: 30,
          weekdaysMask: mwfMask,
        );
        // Next is Wednesday 2026-12-02 07:30 IST == 02:00 UTC
        expect(next, DateTime.utc(2026, 12, 2, 2, 0));
      },
    );

    test('falls back safely to UTC for unknown timezone identifiers', () {
      final DateTime nowUtc = DateTime.utc(2026, 12, 1, 6, 0);
      final DateTime? next = NextAlarmCalculator.computeNextTriggerUtc(
        now: nowUtc,
        timezoneId: 'Mars/Olympus',
        hour: 7,
        minute: 0,
        weekdaysMask: WeekdayMask.allDays,
      );
      expect(next, DateTime.utc(2026, 12, 1, 7, 0));
    });
  });

  group('AlarmSyncCoordinator & DriftAlarmMappingRepository', () {
    late AppDatabase db;
    late _MutableClock clock;
    late _MutableTimezoneService tz;
    late DriftHabitRepository habitRepo;
    late DriftPreferencesRepository prefsRepo;
    late DriftAlarmMappingRepository mappingRepo;
    late _FakeAlarmPlatformService platform;
    late AlarmSyncCoordinator coordinator;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      clock = _MutableClock(DateTime.utc(2026, 12, 1, 0, 30));
      tz = _MutableTimezoneService('Asia/Kolkata');
      habitRepo = DriftHabitRepository(
        database: db,
        clock: clock,
        timezoneService: tz,
      );
      prefsRepo = DriftPreferencesRepository(database: db, clock: clock);
      mappingRepo = DriftAlarmMappingRepository(database: db, clock: clock);
      platform = _FakeAlarmPlatformService();
      coordinator = AlarmSyncCoordinator(
        habitRepository: habitRepo,
        preferencesRepository: prefsRepo,
        alarmMappingRepository: mappingRepo,
        platformService: platform,
        timezoneService: tz,
        clock: clock,
      );
    });

    tearDown(() async {
      await db.close();
    });

    HabitInput input({
      String name = 'Hydrate',
      int hour = 7,
      int minute = 30,
      bool alarmEnabled = true,
      bool notificationEnabled = true,
    }) {
      return HabitInput(
        name: name,
        iconKey: 'water',
        colorValue: 0xFF0EA5E9,
        scheduledHour: hour,
        scheduledMinute: minute,
        repeatType: HabitRepeatType.daily,
        weekdaysMask: WeekdayMask.allDays,
        alarmEnabled: alarmEnabled,
        notificationEnabled: notificationEnabled,
        snoozeMinutes: 5,
      );
    }

    test('persists nativeAlarm vs notificationFallback honestly', () async {
      final Habit habit = await habitRepo.createHabit(input());

      final AlarmScheduleResult nativeRes = await coordinator.onHabitCreated(
        habit,
      );
      expect(nativeRes.deliveryMode, AlarmDeliveryMode.nativeAlarm);
      final HabitAlarmMapping? savedNative = await mappingRepo.getMapping(
        habit.id,
      );
      expect(savedNative?.deliveryMode, AlarmDeliveryMode.nativeAlarm);
      expect(platform.scheduleCalls, 1);

      // Revoke exact alarm permission & reconcile -> falls back honestly.
      platform.exactGranted = false;
      final AlarmReconciliationResult fallbackRecon = await coordinator
          .reconcileAllAlarms();
      expect(
        fallbackRecon.results.single.deliveryMode,
        AlarmDeliveryMode.notificationFallback,
      );
      final HabitAlarmMapping? savedFallback = await mappingRepo.getMapping(
        habit.id,
      );
      expect(
        savedFallback?.deliveryMode,
        AlarmDeliveryMode.notificationFallback,
      );

      // Grant permission -> requestPermissions upgrades back to nativeAlarm.
      final AlarmPermissionState grantedState = await coordinator
          .requestPermissions();
      expect(grantedState.canScheduleNativeAlarm, isTrue);
      final HabitAlarmMapping? upgraded = await mappingRepo.getMapping(
        habit.id,
      );
      expect(upgraded?.deliveryMode, AlarmDeliveryMode.nativeAlarm);
    });

    test(
      'handles update, disable, archive, restore, and delete lifecycle',
      () async {
        final Habit created = await habitRepo.createHabit(input());
        await coordinator.onHabitCreated(created);
        expect(platform.active.containsKey(created.id), isTrue);

        // Update alarm time.
        final Habit updated = await habitRepo.updateHabit(
          created.id,
          input(hour: 9, minute: 0),
        );
        await coordinator.onHabitUpdated(updated);
        expect(platform.updateCalls, 1);
        expect(platform.active[created.id]?.hour, 9);

        // Archive habit -> cancels OS alarm and marks mapping disabled.
        await habitRepo.archiveHabit(created.id);
        await coordinator.onHabitArchived(updated);
        expect(platform.active.containsKey(created.id), isFalse);
        expect(
          (await mappingRepo.getMapping(created.id))?.deliveryMode,
          AlarmDeliveryMode.disabled,
        );

        // Restore habit -> re-schedules OS alarm.
        await habitRepo.restoreHabit(created.id);
        final Habit restored = (await habitRepo.getHabitById(created.id))!;
        await coordinator.onHabitRestored(restored);
        expect(platform.active.containsKey(created.id), isTrue);
        expect(
          (await mappingRepo.getMapping(created.id))?.deliveryMode,
          AlarmDeliveryMode.nativeAlarm,
        );

        // Disable alarm explicitly.
        final Habit disabled = await habitRepo.updateHabit(
          created.id,
          input(alarmEnabled: false),
        );
        await coordinator.onHabitUpdated(disabled);
        expect(platform.active.containsKey(created.id), isFalse);

        // Delete habit -> cancels alarm and deletes mapping.
        await habitRepo.deleteHabit(created.id);
        await coordinator.onHabitDeleted(created.id);
        expect(await mappingRepo.getMapping(created.id), isNull);
      },
    );

    test(
      'reconcileAllAlarms updates timezone triggers and drops orphans',
      () async {
        final Habit habit = await habitRepo.createHabit(
          input(hour: 8, minute: 0),
        );
        await coordinator.onHabitCreated(habit);

        // Inject an orphaned alarm directly into platform state.
        platform.active['deleted-orphan'] = const HabitAlarmConfig(
          habitId: 'deleted-orphan',
          habitName: 'Ghost',
          hour: 6,
          minute: 0,
          repeatType: HabitRepeatType.daily,
          weekdays: <int>[1, 2, 3, 4, 5, 6, 7],
          snoozeDurationMinutes: 5,
          timezoneId: 'Asia/Kolkata',
          notificationEnabled: true,
        );

        tz.setTimezone('Europe/London');
        final AlarmReconciliationResult result = await coordinator
            .handleAppResumed();

        expect(result.cancelledHabitIds, contains('deleted-orphan'));
        expect(platform.active.containsKey('deleted-orphan'), isFalse);
        expect(platform.active[habit.id]?.timezoneId, 'Europe/London');
        expect(
          (await mappingRepo.getMapping(habit.id))?.timezoneId,
          'Europe/London',
        );
      },
    );

    test(
      'does not fall back to notification when notificationEnabled is false',
      () async {
        platform.exactGranted = false;
        final Habit habit = await habitRepo.createHabit(
          input(notificationEnabled: false),
        );
        final AlarmScheduleResult res = await coordinator.onHabitCreated(habit);
        expect(res.success, isFalse);
        expect(res.deliveryMode, AlarmDeliveryMode.permissionDenied);
        expect(platform.active, isEmpty);
      },
    );
  });
}
