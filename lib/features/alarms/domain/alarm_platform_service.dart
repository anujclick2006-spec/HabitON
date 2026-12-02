import 'package:habit_on/features/alarms/domain/alarm_models.dart';

/// Platform abstraction for native OS alarm scheduling and permission checks.
abstract interface class AlarmPlatformService {
  /// Prompts the user for required native alarm/notification permissions.
  Future<AlarmPermissionState> requestAlarmPermissions();

  /// Reads the current native alarm and notification permission status.
  Future<AlarmPermissionState> checkAlarmPermissions();

  /// Opens the relevant OS settings screen for exact alarm or notification rights.
  Future<bool> openAlarmPermissionSettings();

  /// Schedules a genuine native alarm (or honest fallback when configured).
  Future<AlarmScheduleResult> scheduleAlarm(HabitAlarmConfig config);

  /// Replaces an existing alarm configuration with updated schedule settings.
  Future<AlarmScheduleResult> updateAlarm(HabitAlarmConfig config);

  /// Cancels any pending or active native alarm and snooze for [habitId].
  Future<bool> cancelAlarm(String habitId);

  /// Cancels all HabitON alarms currently registered with the OS.
  Future<int> cancelAllHabitAlarms();

  /// Lists all HabitON alarms currently registered with the OS.
  Future<List<ScheduledAlarmInfo>> getScheduledAlarms();

  /// Reconciles native OS registrations to match [desiredAlarms] exactly.
  Future<AlarmReconciliationResult> reconcileScheduledAlarms(
    List<HabitAlarmConfig> desiredAlarms,
  );
}
