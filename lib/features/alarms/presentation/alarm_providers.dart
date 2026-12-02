import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/data/repositories/alarm_mapping_repository.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/alarms/application/alarm_sync_coordinator.dart';
import 'package:habit_on/features/alarms/data/method_channel_alarm_platform_service.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/domain/alarm_platform_service.dart';

/// Platform bridge provider for `MethodChannel('com.habiton/alarms')`.
final Provider<AlarmPlatformService> alarmPlatformServiceProvider =
    Provider<AlarmPlatformService>((Ref ref) {
      return MethodChannelAlarmPlatformService();
    });

/// Coordinator synchronizing SQLite habit schedules with native OS alarms.
final Provider<AlarmSyncCoordinator> alarmSyncCoordinatorProvider =
    Provider<AlarmSyncCoordinator>((Ref ref) {
      return AlarmSyncCoordinator(
        habitRepository: ref.watch(habitRepositoryProvider),
        preferencesRepository: ref.watch(preferencesRepositoryProvider),
        alarmMappingRepository: ref.watch(alarmMappingRepositoryProvider),
        platformService: ref.watch(alarmPlatformServiceProvider),
        timezoneService: ref.watch(timezoneServiceProvider),
        clock: ref.watch(clockProvider),
      );
    });

/// Live stream of all persisted alarm delivery mappings keyed by habit ID.
final StreamProvider<Map<String, HabitAlarmMapping>>
alarmMappingsByHabitProvider = StreamProvider<Map<String, HabitAlarmMapping>>((
  Ref ref,
) {
  return ref.watch(alarmMappingRepositoryProvider).watchAllMappings().map((
    List<HabitAlarmMapping> mappings,
  ) {
    return <String, HabitAlarmMapping>{
      for (final HabitAlarmMapping mapping in mappings)
        mapping.habitId: mapping,
    };
  });
});

/// Async controller managing current native alarm & notification permissions.
class AlarmPermissionController extends AsyncNotifier<AlarmPermissionState> {
  @override
  Future<AlarmPermissionState> build() {
    return ref.watch(alarmSyncCoordinatorProvider).checkPermissions();
  }

  /// Refreshes current permission state from native platform APIs.
  Future<AlarmPermissionState> refresh() async {
    final AlarmPermissionState next = await ref
        .read(alarmSyncCoordinatorProvider)
        .checkPermissions();
    state = AsyncData<AlarmPermissionState>(next);
    return next;
  }

  /// Requests OS alarm/notification permissions and reconciles all alarms.
  Future<AlarmPermissionState> requestAndSync() async {
    final AlarmPermissionState next = await ref
        .read(alarmSyncCoordinatorProvider)
        .requestPermissions(reconcileAfterRequest: true);
    state = AsyncData<AlarmPermissionState>(next);
    return next;
  }

  /// Opens native permission settings and returns whether the screen opened.
  Future<bool> openSettings() {
    return ref.read(alarmSyncCoordinatorProvider).openPermissionSettings();
  }
}

/// Exposes current native alarm & notification permissions for UI banners/cards.
final AsyncNotifierProvider<AlarmPermissionController, AlarmPermissionState>
alarmPermissionProvider =
    AsyncNotifierProvider<AlarmPermissionController, AlarmPermissionState>(
      AlarmPermissionController.new,
    );
