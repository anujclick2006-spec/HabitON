import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/errors/app_exception.dart';
import 'package:habit_on/core/errors/app_logger.dart';
import 'package:habit_on/core/theme/app_theme.dart';
import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/features/alarms/presentation/alarm_providers.dart';
import 'package:habit_on/shared/models/habit.dart';

/// Shared UI helpers for archiving, restoring, and deleting habits with confirmation.
abstract final class HabitUiActions {
  static Future<bool> confirmAndDeleteHabit({
    required BuildContext context,
    required WidgetRef ref,
    required Habit habit,
  }) async {
    final HabitOnThemeTokens tokens = context.habitTokens;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Habit Permanently?'),
          content: Text(
            'Are you sure you want to permanently delete "${habit.name}"? All associated schedule history and local records for this habit will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: tokens.coral),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return false;

    try {
      await ref.read(habitRepositoryProvider).deleteHabit(habit.id);
      await ref.read(alarmSyncCoordinatorProvider).onHabitDeleted(habit.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Deleted "${habit.name}".')));
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitUiActions',
        'Failed deleting habit "${habit.id}"',
        error,
        stackTrace,
      );
      if (context.mounted) {
        final String message = error is AppException
            ? error.message
            : 'Unable to delete habit.';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
      return false;
    }
  }

  static Future<bool> toggleArchiveHabit({
    required BuildContext context,
    required WidgetRef ref,
    required Habit habit,
  }) async {
    final HabitRepository repository = ref.read(habitRepositoryProvider);
    final alarmCoordinator = ref.read(alarmSyncCoordinatorProvider);
    try {
      if (habit.isArchived) {
        await repository.restoreHabit(habit.id);
        final Habit? restored = await repository.getHabitById(habit.id);
        if (restored != null) {
          await alarmCoordinator.onHabitRestored(restored);
        }
      } else {
        await repository.archiveHabit(habit.id);
        await alarmCoordinator.onHabitArchived(habit);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              habit.isArchived
                  ? 'Restored "${habit.name}".'
                  : 'Archived "${habit.name}".',
            ),
          ),
        );
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(
        'HabitUiActions',
        'Failed archiving/restoring habit "${habit.id}"',
        error,
        stackTrace,
      );
      if (context.mounted) {
        final String message = error is AppException
            ? error.message
            : 'Unable to update habit archive status.';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
      return false;
    }
  }
}
