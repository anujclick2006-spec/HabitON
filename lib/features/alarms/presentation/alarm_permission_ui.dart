import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/constants/app_colors.dart';
import 'package:habit_on/core/constants/app_constants.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/features/alarms/domain/alarm_models.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';

/// Shared visual metadata for displaying alarm delivery modes honestly across screens.
class AlarmDeliveryBadgeInfo {
  const AlarmDeliveryBadgeInfo({
    required this.label,
    required this.icon,
    required this.color,
    required this.isFallbackOrError,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool isFallbackOrError;
}

/// Shared UI helpers and rationale dialogs for native alarm permissions.
abstract final class AlarmPermissionUi {
  static AlarmDeliveryBadgeInfo describeDeliveryMode({
    required HabitOnThemeTokens tokens,
    required bool alarmEnabled,
    AlarmDeliveryMode? mode,
  }) {
    if (!alarmEnabled || mode == AlarmDeliveryMode.disabled) {
      return AlarmDeliveryBadgeInfo(
        label: 'Alarm off',
        icon: Icons.alarm_off_rounded,
        color: tokens.textSecondary,
        isFallbackOrError: false,
      );
    }
    switch (mode) {
      case AlarmDeliveryMode.nativeAlarm:
        return const AlarmDeliveryBadgeInfo(
          label: 'Native alarm active',
          icon: Icons.alarm_on_rounded,
          color: AppColors.primaryLight,
          isFallbackOrError: false,
        );
      case AlarmDeliveryMode.notificationFallback:
        return AlarmDeliveryBadgeInfo(
          label: 'Notification fallback (inexact)',
          icon: Icons.notifications_active_outlined,
          color: tokens.warning,
          isFallbackOrError: true,
        );
      case AlarmDeliveryMode.permissionDenied:
        return AlarmDeliveryBadgeInfo(
          label: 'Permission denied',
          icon: Icons.warning_amber_rounded,
          color: tokens.coral,
          isFallbackOrError: true,
        );
      case AlarmDeliveryMode.schedulingError:
        return AlarmDeliveryBadgeInfo(
          label: 'Schedule retry needed',
          icon: Icons.error_outline_rounded,
          color: tokens.coral,
          isFallbackOrError: true,
        );
      case AlarmDeliveryMode.disabled:
      case null:
        return AlarmDeliveryBadgeInfo(
          label: 'Syncing alarm…',
          icon: Icons.alarm_rounded,
          color: tokens.textSecondary,
          isFallbackOrError: false,
        );
    }
  }

  /// Presents a clear rationale dialog before invoking OS permission prompts or
  /// opening system settings when required by Android/iOS.
  static Future<AlarmPermissionState?> showRationaleAndRequest({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    final bool? proceed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Allow Reliable Habit Alarms'),
          content: const Text(
            'HabitON uses exact OS alarms (Android AlarmManager and Apple AlarmKit on iOS 26+) plus notifications so your scheduled habit alerts fire reliably with Stop and Snooze actions.\n\n'
            'HabitON never modifies your device volume or marks habits complete automatically. If exact alarm access is unavailable or denied, HabitON uses a clearly labeled notification fallback when permitted.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Not Now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    if (proceed != true || !context.mounted) return null;

    final AlarmPermissionState state = await ref
        .read(alarmPermissionProvider.notifier)
        .requestAndSync();

    if (!context.mounted) return state;

    if (!state.canScheduleNativeAlarm && state.requiresUserSettings) {
      final bool? openSettings = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('Enable Exact Alarms in Settings'),
            content: Text(
              state.statusMessage ??
                  'Your device requires opening System Settings to enable exact alarms ("Alarms & reminders") or notifications for HabitON.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Use Fallback'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Open Settings'),
              ),
            ],
          );
        },
      );
      if (openSettings == true && context.mounted) {
        await ref.read(alarmPermissionProvider.notifier).openSettings();
      }
    }

    return state;
  }

  static String platformLabel(AlarmPermissionState state) {
    switch (state.platform) {
      case 'android':
        return 'Android AlarmManager';
      case 'ios':
        return state.alarmKitStatus == 'unavailable'
            ? 'iOS Notification Fallback (iOS < 26)'
            : 'Apple AlarmKit (iOS 26+)';
      default:
        return 'Local Scheduling (${state.platform})';
    }
  }
}

/// Reusable status pill chip for alarm permission/delivery telemetry.
class AlarmStatusChip extends StatelessWidget {
  const AlarmStatusChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
