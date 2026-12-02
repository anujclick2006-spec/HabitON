import 'package:habit_on/shared/models/habit.dart';

/// How a habit alarm is currently delivered by the underlying operating system.
///
/// Genuine native OS alarms ([nativeAlarm]) are always kept distinct from
/// inexact fallback notifications ([notificationFallback]) and failure states.
enum AlarmDeliveryMode {
  nativeAlarm('nativeAlarm'),
  notificationFallback('notificationFallback'),
  permissionDenied('permissionDenied'),
  disabled('disabled'),
  schedulingError('schedulingError');

  const AlarmDeliveryMode(this.wireName);

  final String wireName;

  /// Whether an OS trigger is actually scheduled for this habit.
  bool get isScheduled =>
      this == AlarmDeliveryMode.nativeAlarm ||
      this == AlarmDeliveryMode.notificationFallback;

  static AlarmDeliveryMode fromWireName(String? value) {
    for (final mode in AlarmDeliveryMode.values) {
      if (mode.wireName == value) {
        return mode;
      }
    }
    return AlarmDeliveryMode.schedulingError;
  }

  static AlarmDeliveryMode? tryFromWireName(String? value) {
    if (value == null) return null;
    for (final mode in AlarmDeliveryMode.values) {
      if (mode.wireName == value) {
        return mode;
      }
    }
    return null;
  }
}

/// Snapshot of native OS alarm and notification permissions.
class AlarmPermissionState {
  const AlarmPermissionState({
    required this.exactAlarmGranted,
    required this.notificationsGranted,
    required this.canScheduleNativeAlarm,
    required this.requiresUserSettings,
    required this.isSupported,
    required this.platform,
    this.alarmKitStatus,
    this.statusMessage,
  });

  const AlarmPermissionState.unsupported({this.platform = 'unsupported'})
    : exactAlarmGranted = false,
      notificationsGranted = false,
      canScheduleNativeAlarm = false,
      requiresUserSettings = false,
      isSupported = false,
      alarmKitStatus = 'unavailable',
      statusMessage = 'Native alarms are only available on Android and iOS.';

  final bool exactAlarmGranted;
  final bool notificationsGranted;
  final bool canScheduleNativeAlarm;
  final bool requiresUserSettings;
  final bool isSupported;
  final String platform;
  final String? alarmKitStatus;
  final String? statusMessage;

  bool get canUseNotificationFallback => notificationsGranted;

  Map<String, Object?> toMap() => <String, Object?>{
    'exactAlarmGranted': exactAlarmGranted,
    'notificationsGranted': notificationsGranted,
    'canScheduleNativeAlarm': canScheduleNativeAlarm,
    'requiresUserSettings': requiresUserSettings,
    'isSupported': isSupported,
    'platform': platform,
    'alarmKitStatus': alarmKitStatus,
    'statusMessage': statusMessage,
  };

  factory AlarmPermissionState.fromMap(Map<Object?, Object?> map) {
    return AlarmPermissionState(
      exactAlarmGranted: map['exactAlarmGranted'] as bool? ?? false,
      notificationsGranted: map['notificationsGranted'] as bool? ?? false,
      canScheduleNativeAlarm: map['canScheduleNativeAlarm'] as bool? ?? false,
      requiresUserSettings: map['requiresUserSettings'] as bool? ?? false,
      isSupported: map['isSupported'] as bool? ?? true,
      platform: map['platform'] as String? ?? 'unknown',
      alarmKitStatus: map['alarmKitStatus'] as String?,
      statusMessage: map['statusMessage'] as String?,
    );
  }
}

/// Platform-neutral schedule payload sent to Android and iOS alarm schedulers.
class HabitAlarmConfig {
  const HabitAlarmConfig({
    required this.habitId,
    required this.habitName,
    this.description,
    required this.hour,
    required this.minute,
    required this.repeatType,
    required this.weekdays,
    required this.snoozeDurationMinutes,
    required this.timezoneId,
    required this.notificationEnabled,
    this.nextTriggerUtcMillis,
  });

  final String habitId;
  final String habitName;
  final String? description;
  final int hour;
  final int minute;
  final HabitRepeatType repeatType;

  /// ISO-8601 weekdays: 1 = Monday .. 7 = Sunday.
  final List<int> weekdays;
  final int snoozeDurationMinutes;
  final String timezoneId;
  final bool notificationEnabled;
  final int? nextTriggerUtcMillis;

  Map<String, Object?> toMap() => <String, Object?>{
    'habitId': habitId,
    'habitName': habitName,
    'description': description,
    'hour': hour,
    'minute': minute,
    'repeatType': repeatType.storageValue,
    'weekdays': weekdays,
    'snoozeDurationMinutes': snoozeDurationMinutes,
    'timezoneId': timezoneId,
    'notificationEnabled': notificationEnabled,
    'nextTriggerUtcMillis': nextTriggerUtcMillis,
  };

  factory HabitAlarmConfig.fromMap(Map<Object?, Object?> map) {
    final rawWeekdays = map['weekdays'] as List<Object?>? ?? const <Object?>[];
    final String? rawRepeatType = map['repeatType'] as String?;
    final HabitRepeatType repeatType = switch (rawRepeatType) {
      'daily' => HabitRepeatType.daily,
      'custom_weekdays' ||
      'customWeekdays' ||
      'weekly' => HabitRepeatType.customWeekdays,
      _ => HabitRepeatType.daily,
    };
    return HabitAlarmConfig(
      habitId: map['habitId'] as String? ?? '',
      habitName: map['habitName'] as String? ?? 'HabitON Alarm',
      description: map['description'] as String?,
      hour: (map['hour'] as num?)?.toInt() ?? 0,
      minute: (map['minute'] as num?)?.toInt() ?? 0,
      repeatType: repeatType,
      weekdays: rawWeekdays
          .whereType<num>()
          .map((value) => value.toInt())
          .toList(growable: false),
      snoozeDurationMinutes:
          (map['snoozeDurationMinutes'] as num?)?.toInt() ?? 5,
      timezoneId: map['timezoneId'] as String? ?? 'UTC',
      notificationEnabled: map['notificationEnabled'] as bool? ?? true,
      nextTriggerUtcMillis: (map['nextTriggerUtcMillis'] as num?)?.toInt(),
    );
  }
}

/// Structured outcome of scheduling or updating a single habit alarm.
class AlarmScheduleResult {
  const AlarmScheduleResult({
    required this.habitId,
    required this.platformAlarmId,
    required this.deliveryMode,
    required this.success,
    this.nextTriggerUtcMillis,
    this.timezoneId,
    this.errorCode,
    this.errorMessage,
  });

  final String habitId;
  final String platformAlarmId;
  final AlarmDeliveryMode deliveryMode;
  final bool success;
  final int? nextTriggerUtcMillis;
  final String? timezoneId;
  final String? errorCode;
  final String? errorMessage;

  Map<String, Object?> toMap() => <String, Object?>{
    'habitId': habitId,
    'platformAlarmId': platformAlarmId,
    'deliveryMode': deliveryMode.wireName,
    'success': success,
    'nextTriggerUtcMillis': nextTriggerUtcMillis,
    'timezoneId': timezoneId,
    'errorCode': errorCode,
    'errorMessage': errorMessage,
  };

  factory AlarmScheduleResult.fromMap(Map<Object?, Object?> map) {
    final mode = AlarmDeliveryMode.fromWireName(map['deliveryMode'] as String?);
    return AlarmScheduleResult(
      habitId: map['habitId'] as String? ?? '',
      platformAlarmId: map['platformAlarmId'] as String? ?? '',
      deliveryMode: mode,
      success:
          map['success'] as bool? ??
          (mode.isScheduled || mode == AlarmDeliveryMode.disabled),
      nextTriggerUtcMillis: (map['nextTriggerUtcMillis'] as num?)?.toInt(),
      timezoneId: map['timezoneId'] as String?,
      errorCode: map['errorCode'] as String?,
      errorMessage: map['errorMessage'] as String?,
    );
  }
}

/// Inspectable representation of a currently registered platform alarm.
class ScheduledAlarmInfo {
  const ScheduledAlarmInfo({
    required this.habitId,
    required this.platformAlarmId,
    required this.deliveryMode,
    required this.isPending,
    this.nextTriggerUtcMillis,
    this.hour,
    this.minute,
    this.weekdays = const <int>[],
    this.timezoneId,
  });

  final String habitId;
  final String platformAlarmId;
  final AlarmDeliveryMode deliveryMode;
  final bool isPending;
  final int? nextTriggerUtcMillis;
  final int? hour;
  final int? minute;
  final List<int> weekdays;
  final String? timezoneId;

  Map<String, Object?> toMap() => <String, Object?>{
    'habitId': habitId,
    'platformAlarmId': platformAlarmId,
    'deliveryMode': deliveryMode.wireName,
    'isPending': isPending,
    'nextTriggerUtcMillis': nextTriggerUtcMillis,
    'hour': hour,
    'minute': minute,
    'weekdays': weekdays,
    'timezoneId': timezoneId,
  };

  factory ScheduledAlarmInfo.fromMap(Map<Object?, Object?> map) {
    final rawWeekdays = map['weekdays'] as List<Object?>? ?? const <Object?>[];
    return ScheduledAlarmInfo(
      habitId: map['habitId'] as String? ?? '',
      platformAlarmId: map['platformAlarmId'] as String? ?? '',
      deliveryMode: AlarmDeliveryMode.fromWireName(
        map['deliveryMode'] as String?,
      ),
      isPending: map['isPending'] as bool? ?? true,
      nextTriggerUtcMillis: (map['nextTriggerUtcMillis'] as num?)?.toInt(),
      hour: (map['hour'] as num?)?.toInt(),
      minute: (map['minute'] as num?)?.toInt(),
      weekdays: rawWeekdays
          .whereType<num>()
          .map((value) => value.toInt())
          .toList(growable: false),
      timezoneId: map['timezoneId'] as String?,
    );
  }
}

/// Summary returned by reconciling desired habit alarms against native OS state.
class AlarmReconciliationResult {
  const AlarmReconciliationResult({
    required this.results,
    required this.cancelledHabitIds,
    required this.scheduledAlarms,
    this.permissionState,
  });

  final List<AlarmScheduleResult> results;
  final List<String> cancelledHabitIds;
  final List<ScheduledAlarmInfo> scheduledAlarms;
  final AlarmPermissionState? permissionState;

  factory AlarmReconciliationResult.fromMap(Map<Object?, Object?> map) {
    final rawResults = map['results'] as List<Object?>? ?? const <Object?>[];
    final rawCancelled =
        map['cancelledHabitIds'] as List<Object?>? ?? const <Object?>[];
    final rawScheduled =
        map['scheduledAlarms'] as List<Object?>? ?? const <Object?>[];
    final rawPermission = map['permissionState'] as Map<Object?, Object?>?;

    return AlarmReconciliationResult(
      results: rawResults
          .whereType<Map<Object?, Object?>>()
          .map(AlarmScheduleResult.fromMap)
          .toList(growable: false),
      cancelledHabitIds: rawCancelled.whereType<String>().toList(
        growable: false,
      ),
      scheduledAlarms: rawScheduled
          .whereType<Map<Object?, Object?>>()
          .map(ScheduledAlarmInfo.fromMap)
          .toList(growable: false),
      permissionState: rawPermission == null
          ? null
          : AlarmPermissionState.fromMap(rawPermission),
    );
  }
}
