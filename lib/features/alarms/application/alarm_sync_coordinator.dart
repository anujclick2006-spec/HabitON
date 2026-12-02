import 'dart:async';

import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/repositories/alarm_mapping_repository.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/alarm_platform_service.dart';
import 'package:habit_on/features/alarms/domain/next_alarm_calculator.dart';
import 'package:habit_on/shared/models/habit.dart';

/// Coordinates alarm scheduling across SQLite ([HabitRepository],
/// [AlarmMappingRepository], [PreferencesRepository]) and native platform APIs.
class AlarmSyncCoordinator {
  AlarmSyncCoordinator({
    required HabitRepository habitRepository,
    required PreferencesRepository preferencesRepository,
    required AlarmMappingRepository alarmMappingRepository,
    required AlarmPlatformService platformService,
    required TimezoneService timezoneService,
    required Clock clock,
  }) : _habitRepository = habitRepository,
       _preferencesRepository = preferencesRepository,
       _mappingRepository = alarmMappingRepository,
       _platformService = platformService,
       _timezoneService = timezoneService,
       _clock = clock;

  final HabitRepository _habitRepository;
  final PreferencesRepository _preferencesRepository;
  final AlarmMappingRepository _mappingRepository;
  final AlarmPlatformService _platformService;
  final TimezoneService _timezoneService;
  final Clock _clock;

  Future<void> _queue = Future<void>.value();
  String? _lastSyncedTimezoneId;

  /// Last device timezone identifier seen during reconciliation.
  String? get lastSyncedTimezoneId => _lastSyncedTimezoneId;

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final Completer<T> completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        final T result = await action();
        completer.complete(result);
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  /// Queries current native alarm and notification permission status.
  Future<AlarmPermissionState> checkPermissions() {
    return _platformService.checkAlarmPermissions();
  }

  /// Requests required native alarm/notification permissions and reconciles
  /// alarms afterward if [reconcileAfterRequest] is true.
  Future<AlarmPermissionState> requestPermissions({
    bool reconcileAfterRequest = true,
  }) async {
    final AlarmPermissionState state = await _platformService
        .requestAlarmPermissions();
    if (reconcileAfterRequest) {
      await reconcileAllAlarms();
    }
    return state;
  }

  /// Opens the platform-appropriate settings screen to grant exact alarms or
  /// notifications when OS policy requires user confirmation.
  Future<bool> openPermissionSettings() {
    return _platformService.openAlarmPermissionSettings();
  }

  /// Schedules a newly created habit's alarm if enabled.
  Future<AlarmScheduleResult> onHabitCreated(Habit habit) {
    return syncHabitAlarm(habit, isUpdate: false);
  }

  /// Updates an existing habit's alarm schedule or cancels it if disabled.
  Future<AlarmScheduleResult> onHabitUpdated(Habit habit) {
    return syncHabitAlarm(habit, isUpdate: true);
  }

  /// Cancels any native alarm for a newly archived habit.
  Future<void> onHabitArchived(Habit habit) async {
    await syncHabitAlarm(habit, isUpdate: true, forceDisable: true);
  }

  /// Re-schedules a restored habit's alarm if `alarmEnabled` is true.
  Future<AlarmScheduleResult> onHabitRestored(Habit habit) {
    return syncHabitAlarm(habit, isUpdate: false, overrideArchived: false);
  }

  /// Cancels the native alarm and deletes any leftover mapping for [habitId].
  Future<void> onHabitDeleted(String habitId) {
    return _enqueue<void>(() async {
      await _platformService.cancelAlarm(habitId);
      await _mappingRepository.deleteMapping(habitId);
    });
  }

  /// Synchronizes a single habit's native alarm and SQLite mapping row.
  Future<AlarmScheduleResult> syncHabitAlarm(
    Habit habit, {
    bool isUpdate = false,
    bool forceDisable = false,
    bool? overrideArchived,
  }) {
    return _enqueue<AlarmScheduleResult>(() async {
      final AppPreferencesData prefs = await _preferencesRepository
          .getPreferences();
      final String timezoneId = await _timezoneService.getLocalTimezoneId();
      final bool effectivelyArchived = overrideArchived ?? habit.isArchived;

      if (forceDisable || effectivelyArchived || !habit.alarmEnabled) {
        await _platformService.cancelAlarm(habit.id);
        await _mappingRepository.markDisabled(
          habit.id,
          platformAlarmId: habit.id,
          timezoneId: timezoneId,
        );
        return AlarmScheduleResult(
          habitId: habit.id,
          platformAlarmId: habit.id,
          deliveryMode: AlarmDeliveryMode.disabled,
          success: true,
          timezoneId: timezoneId,
        );
      }

      final HabitAlarmConfig config = _buildConfig(
        habit: habit,
        prefs: prefs,
        timezoneId: timezoneId,
        now: _clock.now(),
      );

      final AlarmScheduleResult result = isUpdate
          ? await _platformService.updateAlarm(config)
          : await _platformService.scheduleAlarm(config);

      await _mappingRepository.upsertFromResult(result);
      AppLogger.info(
        'AlarmSyncCoordinator',
        'Synced habit="${habit.id}" mode=${result.deliveryMode.wireName} tz=$timezoneId',
      );
      return result;
    });
  }

  /// Reconciles all desired habit alarms against native OS registrations.
  ///
  /// Invoked on startup, app resume, permission updates, preference updates,
  /// and device timezone changes.
  Future<AlarmReconciliationResult> reconcileAllAlarms() {
    return _enqueue<AlarmReconciliationResult>(() async {
      final List<Habit> allHabits = await _habitRepository.getAllHabits();
      final AppPreferencesData prefs = await _preferencesRepository
          .getPreferences();
      final String timezoneId = await _timezoneService.getLocalTimezoneId();
      final DateTime now = _clock.now();
      _lastSyncedTimezoneId = timezoneId;

      final List<HabitAlarmConfig> desiredConfigs = <HabitAlarmConfig>[];
      final Set<String> disabledHabitIds = <String>{};
      final Set<String> validHabitIds = <String>{};

      for (final Habit habit in allHabits) {
        validHabitIds.add(habit.id);
        if (!habit.isArchived && habit.alarmEnabled) {
          desiredConfigs.add(
            _buildConfig(
              habit: habit,
              prefs: prefs,
              timezoneId: timezoneId,
              now: now,
            ),
          );
        } else {
          disabledHabitIds.add(habit.id);
        }
      }

      final AlarmReconciliationResult reconciled = await _platformService
          .reconcileScheduledAlarms(desiredConfigs);

      await _mappingRepository.syncMappingsBatch(
        scheduledResults: reconciled.results,
        disabledHabitIds: disabledHabitIds,
        validHabitIds: validHabitIds,
        timezoneId: timezoneId,
      );

      AppLogger.info(
        'AlarmSyncCoordinator',
        'Reconciled ${desiredConfigs.length} enabled alarms, cancelled ${reconciled.cancelledHabitIds.length} stale alarms (tz=$timezoneId).',
      );
      return reconciled;
    });
  }

  /// Checks timezone/permission drift on resume and heals scheduled alarms.
  Future<AlarmReconciliationResult> handleAppResumed() {
    return reconcileAllAlarms();
  }

  /// Lists alarms currently registered natively on the device.
  Future<List<ScheduledAlarmInfo>> getScheduledAlarms() {
    return _platformService.getScheduledAlarms();
  }

  /// Cancels all HabitON OS alarms and marks database mappings as disabled.
  Future<int> cancelAllHabitAlarms() {
    return _enqueue<int>(() async {
      final int cancelled = await _platformService.cancelAllHabitAlarms();
      final List<Habit> allHabits = await _habitRepository.getAllHabits();
      final String timezoneId = await _timezoneService.getLocalTimezoneId();
      await _mappingRepository.syncMappingsBatch(
        scheduledResults: const <AlarmScheduleResult>[],
        disabledHabitIds: allHabits.map((Habit h) => h.id).toSet(),
        validHabitIds: allHabits.map((Habit h) => h.id).toSet(),
        timezoneId: timezoneId,
      );
      return cancelled;
    });
  }

  HabitAlarmConfig _buildConfig({
    required Habit habit,
    required AppPreferencesData prefs,
    required String timezoneId,
    required DateTime now,
  }) {
    final List<int> weekdays = WeekdayMask.toWeekdays(
      habit.weekdaysMask,
    ).toList()..sort();
    final DateTime? nextTriggerUtc = NextAlarmCalculator.computeNextTriggerUtc(
      now: now,
      timezoneId: timezoneId,
      hour: habit.scheduledHour,
      minute: habit.scheduledMinute,
      weekdaysMask: habit.weekdaysMask,
    );

    return HabitAlarmConfig(
      habitId: habit.id,
      habitName: habit.name,
      description: habit.description,
      hour: habit.scheduledHour,
      minute: habit.scheduledMinute,
      repeatType: habit.repeatType,
      weekdays: weekdays,
      snoozeDurationMinutes: habit.snoozeMinutes,
      timezoneId: timezoneId,
      notificationEnabled:
          habit.notificationEnabled && prefs.notificationsEnabled,
      nextTriggerUtcMillis: nextTriggerUtc?.millisecondsSinceEpoch,
    );
  }
}
