import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/features/alarms/data/method_channel_alarm_platform_service.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/shared/models/habit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('com.habiton/alarms');
  late MethodChannelAlarmPlatformService service;
  late List<MethodCall> recordedCalls;

  HabitAlarmConfig sampleConfig({
    String habitId = 'habit-1',
    int hour = 7,
    int minute = 30,
  }) {
    return HabitAlarmConfig(
      habitId: habitId,
      habitName: 'Morning Stretch',
      description: '10 minutes mobility',
      hour: hour,
      minute: minute,
      repeatType: HabitRepeatType.daily,
      weekdays: const <int>[1, 2, 3, 4, 5, 6, 7],
      snoozeDurationMinutes: 5,
      timezoneId: 'Asia/Kolkata',
      notificationEnabled: true,
      nextTriggerUtcMillis: 1767231000000,
    );
  }

  setUp(() {
    recordedCalls = <MethodCall>[];
    service = MethodChannelAlarmPlatformService();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'invokes all 9 MethodChannel operations and parses responses honestly',
    () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            recordedCalls.add(call);
            switch (call.method) {
              case 'requestAlarmPermissions':
              case 'checkAlarmPermissions':
                return <String, Object?>{
                  'exactAlarmGranted': false,
                  'notificationsGranted': true,
                  'canScheduleNativeAlarm': false,
                  'requiresUserSettings': true,
                  'isSupported': true,
                  'platform': 'android',
                  'statusMessage': 'Exact alarms disabled; fallback available.',
                };
              case 'openAlarmPermissionSettings':
                return true;
              case 'scheduleAlarm':
                return <String, Object?>{
                  'habitId': 'habit-1',
                  'platformAlarmId': '1042',
                  'deliveryMode': 'notificationFallback',
                  'success': true,
                  'nextTriggerUtcMillis': 1767231000000,
                  'timezoneId': 'Asia/Kolkata',
                };
              case 'updateAlarm':
                return <String, Object?>{
                  'habitId': 'habit-1',
                  'platformAlarmId': '1042',
                  'deliveryMode': 'nativeAlarm',
                  'success': true,
                  'nextTriggerUtcMillis': 1767234600000,
                  'timezoneId': 'Asia/Kolkata',
                };
              case 'cancelAlarm':
                return true;
              case 'cancelAllHabitAlarms':
                return 2;
              case 'getScheduledAlarms':
                return <Map<String, Object?>>[
                  <String, Object?>{
                    'habitId': 'habit-1',
                    'platformAlarmId': '1042',
                    'deliveryMode': 'nativeAlarm',
                    'isPending': true,
                    'hour': 7,
                    'minute': 30,
                    'weekdays': <int>[1, 2, 3, 4, 5, 6, 7],
                    'timezoneId': 'Asia/Kolkata',
                  },
                ];
              case 'reconcileScheduledAlarms':
                return <String, Object?>{
                  'results': <Map<String, Object?>>[
                    <String, Object?>{
                      'habitId': 'habit-1',
                      'platformAlarmId': '1042',
                      'deliveryMode': 'nativeAlarm',
                      'success': true,
                      'nextTriggerUtcMillis': 1767231000000,
                      'timezoneId': 'Asia/Kolkata',
                    },
                  ],
                  'cancelledHabitIds': <String>['habit-old'],
                  'scheduledAlarms': <Map<String, Object?>>[],
                };
              default:
                return null;
            }
          });

      final AlarmPermissionState req = await service.requestAlarmPermissions();
      expect(req.exactAlarmGranted, isFalse);
      expect(req.notificationsGranted, isTrue);
      expect(req.canScheduleNativeAlarm, isFalse);
      expect(req.requiresUserSettings, isTrue);

      final AlarmPermissionState chk = await service.checkAlarmPermissions();
      expect(chk.platform, 'android');

      expect(await service.openAlarmPermissionSettings(), isTrue);

      final AlarmScheduleResult fallbackResult = await service.scheduleAlarm(
        sampleConfig(),
      );
      expect(
        fallbackResult.deliveryMode,
        AlarmDeliveryMode.notificationFallback,
      );
      expect(fallbackResult.deliveryMode, isNot(AlarmDeliveryMode.nativeAlarm));

      final AlarmScheduleResult updated = await service.updateAlarm(
        sampleConfig(hour: 8, minute: 30),
      );
      expect(updated.deliveryMode, AlarmDeliveryMode.nativeAlarm);

      expect(await service.cancelAlarm('habit-1'), isTrue);
      expect(await service.cancelAllHabitAlarms(), 2);

      final List<ScheduledAlarmInfo> scheduled = await service
          .getScheduledAlarms();
      expect(scheduled, hasLength(1));
      expect(scheduled.first.habitId, 'habit-1');
      expect(scheduled.first.deliveryMode, AlarmDeliveryMode.nativeAlarm);

      final AlarmReconciliationResult reconciled = await service
          .reconcileScheduledAlarms(<HabitAlarmConfig>[sampleConfig()]);
      expect(reconciled.results, hasLength(1));
      expect(reconciled.cancelledHabitIds, <String>['habit-old']);

      expect(recordedCalls.map((MethodCall c) => c.method).toList(), <String>[
        'requestAlarmPermissions',
        'checkAlarmPermissions',
        'openAlarmPermissionSettings',
        'scheduleAlarm',
        'updateAlarm',
        'cancelAlarm',
        'cancelAllHabitAlarms',
        'getScheduledAlarms',
        'reconcileScheduledAlarms',
      ]);
    },
  );

  test(
    'maps PlatformException permission_denied to permissionDenied deliveryMode',
    () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            throw PlatformException(
              code: 'permission_denied',
              message: 'Exact alarm and notification rights denied',
            );
          });

      final AlarmScheduleResult result = await service.scheduleAlarm(
        sampleConfig(),
      );
      expect(result.success, isFalse);
      expect(result.deliveryMode, AlarmDeliveryMode.permissionDenied);
      expect(result.errorCode, 'permission_denied');
    },
  );

  test(
    'returns structured unsupported/error states on MissingPluginException',
    () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);

      final AlarmPermissionState perm = await service.checkAlarmPermissions();
      expect(perm.isSupported, isFalse);

      final AlarmScheduleResult result = await service.scheduleAlarm(
        sampleConfig(),
      );
      expect(result.success, isFalse);
      expect(result.deliveryMode, AlarmDeliveryMode.schedulingError);
      expect(result.errorCode, 'missing_plugin');
    },
  );
}
