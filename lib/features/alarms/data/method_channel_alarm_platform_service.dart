import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/alarm_platform_service.dart';

/// [AlarmPlatformService] implementation backed by `MethodChannel('com.habiton/alarms')`.
class MethodChannelAlarmPlatformService implements AlarmPlatformService {
  MethodChannelAlarmPlatformService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(AppConstants.alarmChannelName);

  final MethodChannel _channel;

  @override
  Future<AlarmPermissionState> requestAlarmPermissions() async {
    try {
      final result = await _channel.invokeMapMethod<Object?, Object?>(
        'requestAlarmPermissions',
      );
      if (result == null) {
        return const AlarmPermissionState.unsupported();
      }
      return AlarmPermissionState.fromMap(result);
    } on MissingPluginException {
      return AlarmPermissionState.unsupported(
        platform: defaultTargetPlatform.name,
      );
    } on PlatformException catch (error) {
      return AlarmPermissionState(
        exactAlarmGranted: false,
        notificationsGranted: false,
        canScheduleNativeAlarm: false,
        requiresUserSettings: error.code == 'permission_denied',
        isSupported: true,
        platform: defaultTargetPlatform.name,
        statusMessage: error.message ?? error.code,
      );
    }
  }

  @override
  Future<AlarmPermissionState> checkAlarmPermissions() async {
    try {
      final result = await _channel.invokeMapMethod<Object?, Object?>(
        'checkAlarmPermissions',
      );
      if (result == null) {
        return const AlarmPermissionState.unsupported();
      }
      return AlarmPermissionState.fromMap(result);
    } on MissingPluginException {
      return AlarmPermissionState.unsupported(
        platform: defaultTargetPlatform.name,
      );
    } on PlatformException catch (error) {
      return AlarmPermissionState(
        exactAlarmGranted: false,
        notificationsGranted: false,
        canScheduleNativeAlarm: false,
        requiresUserSettings: error.code == 'permission_denied',
        isSupported: true,
        platform: defaultTargetPlatform.name,
        statusMessage: error.message ?? error.code,
      );
    }
  }

  @override
  Future<bool> openAlarmPermissionSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'openAlarmPermissionSettings',
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<AlarmScheduleResult> scheduleAlarm(HabitAlarmConfig config) {
    return _invokeScheduleMethod('scheduleAlarm', config);
  }

  @override
  Future<AlarmScheduleResult> updateAlarm(HabitAlarmConfig config) {
    return _invokeScheduleMethod('updateAlarm', config);
  }

  Future<AlarmScheduleResult> _invokeScheduleMethod(
    String methodName,
    HabitAlarmConfig config,
  ) async {
    try {
      final result = await _channel.invokeMapMethod<Object?, Object?>(
        methodName,
        config.toMap(),
      );
      if (result == null) {
        return AlarmScheduleResult(
          habitId: config.habitId,
          platformAlarmId: config.habitId,
          deliveryMode: AlarmDeliveryMode.schedulingError,
          success: false,
          timezoneId: config.timezoneId,
          errorCode: 'null_response',
          errorMessage: 'Native platform returned an empty response.',
        );
      }
      return AlarmScheduleResult.fromMap(result);
    } on MissingPluginException catch (error) {
      return AlarmScheduleResult(
        habitId: config.habitId,
        platformAlarmId: config.habitId,
        deliveryMode: AlarmDeliveryMode.schedulingError,
        success: false,
        timezoneId: config.timezoneId,
        errorCode: 'missing_plugin',
        errorMessage:
            error.message ?? 'Alarm plugin unavailable on this platform.',
      );
    } on PlatformException catch (error) {
      final isPermissionError =
          error.code == 'permission_denied' ||
          error.code == 'exact_alarm_denied';
      return AlarmScheduleResult(
        habitId: config.habitId,
        platformAlarmId: config.habitId,
        deliveryMode: isPermissionError
            ? AlarmDeliveryMode.permissionDenied
            : AlarmDeliveryMode.schedulingError,
        success: false,
        timezoneId: config.timezoneId,
        errorCode: error.code,
        errorMessage: error.message,
      );
    }
  }

  @override
  Future<bool> cancelAlarm(String habitId) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'cancelAlarm',
        <String, Object?>{'habitId': habitId},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<int> cancelAllHabitAlarms() async {
    try {
      final result = await _channel.invokeMethod<int>('cancelAllHabitAlarms');
      return result ?? 0;
    } on MissingPluginException {
      return 0;
    } on PlatformException {
      return 0;
    }
  }

  @override
  Future<List<ScheduledAlarmInfo>> getScheduledAlarms() async {
    try {
      final rawList = await _channel.invokeListMethod<Object?>(
        'getScheduledAlarms',
      );
      if (rawList == null) {
        return const <ScheduledAlarmInfo>[];
      }
      return rawList
          .whereType<Map<Object?, Object?>>()
          .map(ScheduledAlarmInfo.fromMap)
          .toList(growable: false);
    } on MissingPluginException {
      return const <ScheduledAlarmInfo>[];
    } on PlatformException {
      return const <ScheduledAlarmInfo>[];
    }
  }

  @override
  Future<AlarmReconciliationResult> reconcileScheduledAlarms(
    List<HabitAlarmConfig> desiredAlarms,
  ) async {
    try {
      final result = await _channel.invokeMapMethod<Object?, Object?>(
        'reconcileScheduledAlarms',
        <String, Object?>{
          'alarms': desiredAlarms
              .map((alarm) => alarm.toMap())
              .toList(growable: false),
        },
      );
      if (result == null) {
        return const AlarmReconciliationResult(
          results: <AlarmScheduleResult>[],
          cancelledHabitIds: <String>[],
          scheduledAlarms: <ScheduledAlarmInfo>[],
        );
      }
      return AlarmReconciliationResult.fromMap(result);
    } on MissingPluginException catch (error) {
      return AlarmReconciliationResult(
        results: desiredAlarms
            .map(
              (alarm) => AlarmScheduleResult(
                habitId: alarm.habitId,
                platformAlarmId: alarm.habitId,
                deliveryMode: AlarmDeliveryMode.schedulingError,
                success: false,
                timezoneId: alarm.timezoneId,
                errorCode: 'missing_plugin',
                errorMessage: error.message,
              ),
            )
            .toList(growable: false),
        cancelledHabitIds: const <String>[],
        scheduledAlarms: const <ScheduledAlarmInfo>[],
        permissionState: AlarmPermissionState.unsupported(
          platform: defaultTargetPlatform.name,
        ),
      );
    } on PlatformException catch (error) {
      return AlarmReconciliationResult(
        results: desiredAlarms
            .map(
              (alarm) => AlarmScheduleResult(
                habitId: alarm.habitId,
                platformAlarmId: alarm.habitId,
                deliveryMode: AlarmDeliveryMode.schedulingError,
                success: false,
                timezoneId: alarm.timezoneId,
                errorCode: error.code,
                errorMessage: error.message,
              ),
            )
            .toList(growable: false),
        cancelledHabitIds: const <String>[],
        scheduledAlarms: const <ScheduledAlarmInfo>[],
      );
    }
  }
}
