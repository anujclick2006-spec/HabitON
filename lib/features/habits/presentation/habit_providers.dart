import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/data/repositories/habit_repository.dart';
import 'package:habit_on/shared/models/habit.dart';

/// Reactive stream of active (non-archived) habits persisted in SQLite.
final StreamProvider<List<Habit>> activeHabitsProvider =
    StreamProvider<List<Habit>>((Ref ref) {
      return ref.watch(habitRepositoryProvider).watchActiveHabits();
    });

/// Reactive stream of archived habits persisted in SQLite.
final StreamProvider<List<Habit>> archivedHabitsProvider =
    StreamProvider<List<Habit>>((Ref ref) {
      return ref.watch(habitRepositoryProvider).watchArchivedHabits();
    });

/// Reactive stream of all habits (active and archived) for historical statistics.
final StreamProvider<List<Habit>> allHabitsProvider =
    StreamProvider<List<Habit>>((Ref ref) {
      return ref.watch(habitRepositoryProvider).watchAllHabits();
    });

/// Reactive stream of all effective-dated schedule rules across habits.
final StreamProvider<List<HabitScheduleRule>> allScheduleHistoryProvider =
    StreamProvider<List<HabitScheduleRule>>((Ref ref) {
      return ref.watch(habitRepositoryProvider).watchAllScheduleHistory();
    });

/// Loads a single persisted [Habit] by [habitId] for editing.
final habitByIdProvider = FutureProvider.autoDispose.family<Habit?, String>((
  Ref ref,
  String habitId,
) {
  return ref.watch(habitRepositoryProvider).getHabitById(habitId);
});
