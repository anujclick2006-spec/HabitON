import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/routing/app_routes.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/core/theme/app_theme_mode.dart';
import 'package:habit_on/data/repositories/alarm_mapping_repository.dart';
import 'package:habit_on/data/repositories/preferences_repository.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/presentation/alarm_permission_ui.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/features/onboarding/presentation/onboarding_state.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/widgets/habit_on_logo.dart';
import 'package:habit_on/shared/widgets/section_card.dart';

/// Settings screen backed by persisted SQLite preferences and live alarm diagnostics.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _updateTheme(
    BuildContext context,
    WidgetRef ref,
    AppThemePreference value,
  ) async {
    try {
      await ref.read(preferencesRepositoryProvider).setThemePreference(value);
    } catch (error, stackTrace) {
      AppLogger.error(
        'SettingsScreen',
        'Failed updating theme preference',
        error,
        stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save theme preference.')),
        );
      }
    }
  }

  Future<void> _updateSnooze(
    BuildContext context,
    WidgetRef ref,
    int minutes,
  ) async {
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .setDefaultSnoozeMinutes(minutes);
    } catch (error, stackTrace) {
      AppLogger.error(
        'SettingsScreen',
        'Failed updating default snooze',
        error,
        stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save default snooze duration.'),
          ),
        );
      }
    }
  }

  Future<void> _updateNotifications(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .setNotificationsEnabled(enabled);
      await ref.read(alarmSyncCoordinatorProvider).reconcileAllAlarms();
    } catch (error, stackTrace) {
      AppLogger.error(
        'SettingsScreen',
        'Failed updating notifications preference',
        error,
        stackTrace,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save notification preference.'),
          ),
        );
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Row(
            children: <Widget>[
              HabitOnLogo(size: 32, showWordmark: false, showShadow: false),
              SizedBox(width: 12),
              Text('About HabitON'),
            ],
          ),
          content: const Text(
            'HabitON is an offline-first habit tracker built for reliable local scheduling and calendar-accurate streaks.\n\n'
            '• Local SQLite storage via Drift (no cloud account required)\n'
            '• Android AlarmManager exact alarm scheduling with Stop & Snooze\n'
            '• Apple AlarmKit (iOS 26+) and UNUserNotificationCenter fallback support\n'
            '• Version ${AppConstants.appVersion}',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AppPreferencesData> prefsAsync = ref.watch(
      appPreferencesProvider,
    );
    final HabitOnThemeTokens tokens = context.habitTokens;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: prefsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace _) => Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            child: Center(
              child: SectionCard(
                borderColor: tokens.coral,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: 38,
                      color: tokens.coral,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Unable to load saved preferences from SQLite.',
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => ref.invalidate(appPreferencesProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (AppPreferencesData prefs) {
            return ListView(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              children: <Widget>[
                Text('Appearance', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                SectionCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: RadioGroup<AppThemePreference>(
                    groupValue: prefs.themePreference,
                    onChanged: (AppThemePreference? value) {
                      if (value != null) {
                        _updateTheme(context, ref, value);
                      }
                    },
                    child: Column(
                      children: AppThemePreference.values.map((
                        AppThemePreference pref,
                      ) {
                        return RadioListTile<AppThemePreference>(
                          value: pref,
                          title: Text(pref.label),
                          subtitle: Text(pref.description),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                Text('Alarm Preferences', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Global Notifications'),
                        subtitle: const Text(
                          'Allow local reminder notifications and fallbacks',
                        ),
                        value: prefs.notificationsEnabled,
                        onChanged: (bool value) =>
                            _updateNotifications(context, ref, value),
                      ),
                      Divider(color: tokens.border, height: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Default Snooze Duration',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Used as the default for new habits',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<int>(
                            segments: AppConstants.snoozeDurationsMinutes
                                .map(
                                  (int minutes) => ButtonSegment<int>(
                                    value: minutes,
                                    label: Text('$minutes min'),
                                  ),
                                )
                                .toList(),
                            selected: <int>{prefs.defaultSnoozeMinutes},
                            onSelectionChanged: (Set<int> selected) {
                              _updateSnooze(context, ref, selected.first);
                            },
                          ),
                        ],
                      ),
                      Divider(color: tokens.border, height: 28),
                      _AlarmPermissionDiagnosticsSection(
                        permissionAsync: ref.watch(alarmPermissionProvider),
                        mappings:
                            ref.watch(alarmMappingsByHabitProvider).value ??
                            const <String, HabitAlarmMapping>{},
                        tokens: tokens,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                Text('App Information', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                SectionCard(
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const HabitOnLogo(
                          size: 36,
                          showWordmark: false,
                          showShadow: false,
                        ),
                        title: const Text(AppConstants.appName),
                        subtitle: const Text(
                          'Offline-first local SQLite habit tracker • v${AppConstants.appVersion}',
                        ),
                        trailing: const Icon(Icons.info_outline_rounded),
                        onTap: () => _showAboutDialog(context),
                      ),
                      Divider(color: tokens.border, height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.slideshow_rounded),
                        title: const Text('Replay Onboarding Walkthrough'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          try {
                            await ref
                                .read(preferencesRepositoryProvider)
                                .setOnboardingCompleted(false);
                            if (context.mounted) {
                              context.go(AppRoutes.onboarding);
                            }
                          } catch (error, stackTrace) {
                            AppLogger.error(
                              'SettingsScreen',
                              'Failed resetting onboarding flag',
                              error,
                              stackTrace,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AlarmPermissionDiagnosticsSection extends ConsumerWidget {
  const _AlarmPermissionDiagnosticsSection({
    required this.permissionAsync,
    required this.mappings,
    required this.tokens,
  });

  final AsyncValue<AlarmPermissionState> permissionAsync;
  final Map<String, HabitAlarmMapping> mappings;
  final HabitOnThemeTokens tokens;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AlarmPermissionState state =
        permissionAsync.value ?? const AlarmPermissionState.unsupported();

    final int nativeCount = mappings.values
        .where(
          (HabitAlarmMapping m) =>
              m.deliveryMode == AlarmDeliveryMode.nativeAlarm,
        )
        .length;
    final int fallbackCount = mappings.values
        .where(
          (HabitAlarmMapping m) =>
              m.deliveryMode == AlarmDeliveryMode.notificationFallback,
        )
        .length;
    final int deniedCount = mappings.values
        .where(
          (HabitAlarmMapping m) =>
              m.deliveryMode == AlarmDeliveryMode.permissionDenied ||
              m.deliveryMode == AlarmDeliveryMode.schedulingError,
        )
        .length;

    final Color statusColor = !state.isSupported
        ? tokens.textSecondary
        : state.canScheduleNativeAlarm
        ? AppColors.primaryLight
        : state.canUseNotificationFallback
        ? tokens.warning
        : tokens.coral;

    final String fallbackStatusLabel;
    if (!state.isSupported) {
      fallbackStatusLabel = 'Unavailable on non-mobile host';
    } else if (state.canScheduleNativeAlarm) {
      fallbackStatusLabel = 'Standby (native alarms active)';
    } else if (state.canUseNotificationFallback) {
      fallbackStatusLabel = 'Active (inexact notification fallback)';
    } else {
      fallbackStatusLabel = 'Blocked (notifications disabled)';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.alarm_on_rounded, color: statusColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Native Alarm & Notification Status',
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AlarmPermissionUi.platformLabel(state),
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            AlarmStatusChip(
              label: state.exactAlarmGranted
                  ? 'Exact Alarms Allowed'
                  : 'Exact Alarms Off',
              icon: state.exactAlarmGranted
                  ? Icons.check_circle_outline_rounded
                  : Icons.schedule_rounded,
              color: state.exactAlarmGranted
                  ? tokens.accentLime
                  : tokens.warning,
            ),
            AlarmStatusChip(
              label: state.notificationsGranted
                  ? 'Notifications Allowed'
                  : 'Notifications Off',
              icon: state.notificationsGranted
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              color: state.notificationsGranted
                  ? AppColors.primaryLight
                  : tokens.coral,
            ),
            if (state.platform == 'ios' && state.alarmKitStatus != null)
              AlarmStatusChip(
                label: 'AlarmKit: ${state.alarmKitStatus}',
                icon: Icons.phone_iphone_rounded,
                color: state.alarmKitStatus == 'authorized'
                    ? tokens.accentLime
                    : tokens.warning,
              ),
            if (nativeCount > 0)
              AlarmStatusChip(
                label: '$nativeCount Native',
                icon: Icons.alarm_rounded,
                color: AppColors.primaryLight,
              ),
            if (fallbackCount > 0)
              AlarmStatusChip(
                label: '$fallbackCount Fallback',
                icon: Icons.notifications_paused_outlined,
                color: tokens.warning,
              ),
            if (deniedCount > 0)
              AlarmStatusChip(
                label: '$deniedCount Needs Attention',
                icon: Icons.warning_amber_rounded,
                color: tokens.coral,
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Fallback Status: $fallbackStatusLabel',
          style: textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
        ),
        if (state.statusMessage != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(state.statusMessage!, style: textTheme.bodyMedium),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.tonalIcon(
              onPressed: () => AlarmPermissionUi.showRationaleAndRequest(
                context: context,
                ref: ref,
              ),
              icon: const Icon(Icons.verified_user_outlined, size: 18),
              label: Text(
                state.canScheduleNativeAlarm
                    ? 'Verify & Sync Alarms'
                    : 'Allow Permissions',
              ),
            ),
            if (state.isSupported && state.requiresUserSettings)
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(alarmPermissionProvider.notifier).openSettings(),
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: Text(
                  state.platform == 'android'
                      ? 'Exact Alarm Settings'
                      : 'System Settings',
                ),
              ),
          ],
        ),
      ],
    );
  }
}
