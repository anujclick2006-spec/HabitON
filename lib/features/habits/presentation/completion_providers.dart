import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/core/services/clock.dart';
import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/data/repositories/completion_repository.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

/// Resolves and caches the device's current IANA timezone identifier.
final FutureProvider<String> localTimezoneIdProvider = FutureProvider<String>((
  Ref ref,
) {
  return ref.watch(timezoneServiceProvider).getLocalTimezoneId();
});

/// Current local calendar date resolved using [Clock] and [TimezoneService].
final Provider<LocalDate> todayLocalDateProvider = Provider<LocalDate>((
  Ref ref,
) {
  final DateTime now = ref.watch(clockProvider).now();
  final AsyncValue<String> tzAsync = ref.watch(localTimezoneIdProvider);
  final String? tzId = tzAsync.value;
  if (tzId == null || tzId.isEmpty) {
    return LocalDate.fromDateTime(now);
  }
  return ref
      .watch(timezoneServiceProvider)
      .resolveInstant(now, timezoneId: tzId)
      .localDate;
});

/// Reactive stream of all completion records persisted in SQLite.
final StreamProvider<List<HabitCompletion>> allCompletionsProvider =
    StreamProvider<List<HabitCompletion>>((Ref ref) {
      return ref.watch(completionRepositoryProvider).watchAllCompletions();
    });

/// Reactive stream of completions recorded for today's local calendar date.
final StreamProvider<List<HabitCompletion>> todayCompletionsProvider =
    StreamProvider<List<HabitCompletion>>((Ref ref) {
      final LocalDate today = ref.watch(todayLocalDateProvider);
      return ref
          .watch(completionRepositoryProvider)
          .watchCompletionsForDate(today);
    });
