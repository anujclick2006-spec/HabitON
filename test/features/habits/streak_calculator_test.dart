import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/services/timezone_service.dart';
import 'package:habit_on/core/utils/local_date.dart';
import 'package:habit_on/features/habits/domain/streak_calculator.dart';
import 'package:habit_on/shared/models/habit.dart';
import 'package:habit_on/shared/models/habit_completion.dart';

Habit _buildHabit({
  String id = 'habit-1',
  int weekdaysMask = WeekdayMask.allDays,
  LocalDate createdLocalDate = const LocalDate(2026, 11, 23),
  String timezoneId = 'Asia/Kolkata',
  bool isArchived = false,
}) {
  return Habit(
    id: id,
    name: 'Reading',
    iconKey: 'book',
    colorValue: 0xFF7C3AED,
    scheduledHour: 7,
    scheduledMinute: 30,
    repeatType: weekdaysMask == WeekdayMask.allDays
        ? HabitRepeatType.daily
        : HabitRepeatType.customWeekdays,
    weekdaysMask: weekdaysMask,
    alarmEnabled: true,
    notificationEnabled: true,
    snoozeMinutes: 5,
    isArchived: isArchived,
    createdAtUtc: DateTime.utc(
      createdLocalDate.year,
      createdLocalDate.month,
      createdLocalDate.day,
      2,
    ),
    updatedAtUtc: DateTime.utc(
      createdLocalDate.year,
      createdLocalDate.month,
      createdLocalDate.day,
      2,
    ),
    createdLocalDate: createdLocalDate,
    timezoneId: timezoneId,
  );
}

HabitScheduleRule _rule({
  required String habitId,
  required LocalDate effectiveFrom,
  required int weekdaysMask,
  String timezoneId = 'Asia/Kolkata',
}) {
  return HabitScheduleRule(
    id: 'rule-$habitId-${effectiveFrom.toIsoString()}',
    habitId: habitId,
    effectiveFromDate: effectiveFrom,
    weekdaysMask: weekdaysMask,
    scheduledHour: 7,
    scheduledMinute: 30,
    timezoneId: timezoneId,
    createdAtUtc: DateTime.utc(
      effectiveFrom.year,
      effectiveFrom.month,
      effectiveFrom.day,
    ),
  );
}

HabitCompletion _completion({
  String idPrefix = 'c',
  String habitId = 'habit-1',
  required LocalDate date,
  String timezoneId = 'Asia/Kolkata',
  int offsetMinutes = 330,
}) {
  return HabitCompletion(
    id: '$idPrefix-${date.toIsoString()}',
    habitId: habitId,
    localDate: date,
    timezoneId: timezoneId,
    completedAtUtc: DateTime.utc(date.year, date.month, date.day, 3, 0),
    timezoneOffsetMinutes: offsetMinutes,
  );
}

void main() {
  const StreakCalculator calculator = StreakCalculator();

  group('StreakCalculator core rules and examples', () {
    test('new habit with zero completions avoids division by zero', () {
      const LocalDate mon = LocalDate(2026, 11, 23);
      final Habit habit = _buildHabit(createdLocalDate: mon);

      final HabitStreakResult result = calculator.calculate(
        habit: habit,
        scheduleHistory: <HabitScheduleRule>[
          _rule(
            habitId: habit.id,
            effectiveFrom: mon,
            weekdaysMask: WeekdayMask.allDays,
          ),
        ],
        completions: const <HabitCompletion>[],
        today: mon,
      );

      expect(result.currentStreak, 0);
      expect(result.longestStreak, 0);
      expect(result.totalCompletedDays, 0);
      expect(result.totalEligibleScheduledDays, 0);
      expect(result.completionPercentage, 0.0);
      expect(result.todayStatus, TodayHabitStatus.pending);
    });

    test(
      'Example 1: daily habit completions, pending day, midnight reset, and restart',
      () {
        const LocalDate mon = LocalDate(2026, 11, 23);
        const LocalDate tue = LocalDate(2026, 11, 24);
        const LocalDate wed = LocalDate(2026, 11, 25);
        const LocalDate thu = LocalDate(2026, 11, 26);
        const LocalDate fri = LocalDate(2026, 11, 27);

        final Habit habit = _buildHabit(createdLocalDate: mon);
        final List<HabitScheduleRule> rules = <HabitScheduleRule>[
          _rule(
            habitId: habit.id,
            effectiveFrom: mon,
            weekdaysMask: WeekdayMask.allDays,
          ),
        ];

        // First completion on Monday.
        HabitStreakResult r = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: <HabitCompletion>[_completion(date: mon)],
          today: mon,
        );
        expect(r.currentStreak, 1);
        expect(r.longestStreak, 1);
        expect(r.completionPercentage, 100.0);
        expect(r.todayStatus, TodayHabitStatus.completed);

        // Consecutive Mon, Tue, Wed completions -> streak 3.
        final List<HabitCompletion> monWed = <HabitCompletion>[
          _completion(date: mon),
          _completion(date: tue),
          _completion(date: wed),
        ];
        r = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: monWed,
          today: wed,
        );
        expect(r.currentStreak, 3);
        expect(r.longestStreak, 3);
        expect(r.completionPercentage, 100.0);

        // Pending on Thursday BEFORE Thursday ends: streak remains 3 and today not penalized.
        r = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: monWed,
          today: thu,
        );
        expect(r.currentStreak, 3);
        expect(r.todayStatus, TodayHabitStatus.pending);
        expect(r.completionPercentage, 100.0);

        // After midnight into Friday (Thursday missed): current streak resets to 0.
        r = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: monWed,
          today: fri,
        );
        expect(r.currentStreak, 0);
        expect(r.longestStreak, 3);
        expect(r.totalCompletedDays, 3);
        expect(r.totalEligibleScheduledDays, 4);
        expect(r.completionPercentage, 75.0);

        // Completing Friday starts a new streak at 1.
        r = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: <HabitCompletion>[
            ...monWed,
            _completion(date: fri),
          ],
          today: fri,
        );
        expect(r.currentStreak, 1);
        expect(r.longestStreak, 3);
        expect(r.totalCompletedDays, 4);
        expect(r.totalEligibleScheduledDays, 5);
        expect(r.completionPercentage, 80.0);
      },
    );

    test(
      'Example 2: custom weekdays (Mon/Wed/Fri) preserve streak across unscheduled days',
      () {
        const LocalDate mon = LocalDate(2026, 11, 23);
        const LocalDate tue = LocalDate(2026, 11, 24);
        const LocalDate wed = LocalDate(2026, 11, 25);
        const LocalDate thu = LocalDate(2026, 11, 26);
        const LocalDate fri = LocalDate(2026, 11, 27);

        final int mwf = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);
        final Habit habit = _buildHabit(
          createdLocalDate: mon,
          weekdaysMask: mwf,
        );
        final List<HabitScheduleRule> rules = <HabitScheduleRule>[
          _rule(habitId: habit.id, effectiveFrom: mon, weekdaysMask: mwf),
        ];

        // Monday completed -> 1.
        expect(
          calculator
              .calculate(
                habit: habit,
                scheduleHistory: rules,
                completions: <HabitCompletion>[_completion(date: mon)],
                today: mon,
              )
              .currentStreak,
          1,
        );

        // Tuesday unscheduled -> remains 1, todayStatus == unscheduled.
        final HabitStreakResult tueResult = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: <HabitCompletion>[_completion(date: mon)],
          today: tue,
        );
        expect(tueResult.currentStreak, 1);
        expect(tueResult.todayStatus, TodayHabitStatus.unscheduled);

        // Wednesday completed -> 2.
        final List<HabitCompletion> monWed = <HabitCompletion>[
          _completion(date: mon),
          _completion(date: wed),
        ];
        expect(
          calculator
              .calculate(
                habit: habit,
                scheduleHistory: rules,
                completions: monWed,
                today: wed,
              )
              .currentStreak,
          2,
        );

        // Thursday unscheduled -> 2.
        expect(
          calculator
              .calculate(
                habit: habit,
                scheduleHistory: rules,
                completions: monWed,
                today: thu,
              )
              .currentStreak,
          2,
        );

        // Friday pending -> 2.
        final HabitStreakResult friPending = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: monWed,
          today: fri,
        );
        expect(friPending.currentStreak, 2);
        expect(friPending.todayStatus, TodayHabitStatus.pending);

        // Friday completed -> 3.
        final HabitStreakResult friCompleted = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: <HabitCompletion>[
            ...monWed,
            _completion(date: fri),
          ],
          today: fri,
        );
        expect(friCompleted.currentStreak, 3);
        expect(friCompleted.longestStreak, 3);
        expect(friCompleted.completionPercentage, 100.0);
      },
    );

    test(
      'Example 3: missed custom weekday resets streak across subsequent rest day',
      () {
        const LocalDate mon = LocalDate(2026, 11, 23);
        const LocalDate thu = LocalDate(2026, 11, 26);
        const LocalDate fri = LocalDate(2026, 11, 27);

        final int mwf = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);
        final Habit habit = _buildHabit(
          createdLocalDate: mon,
          weekdaysMask: mwf,
        );
        final List<HabitScheduleRule> rules = <HabitScheduleRule>[
          _rule(habitId: habit.id, effectiveFrom: mon, weekdaysMask: mwf),
        ];

        // Monday completed, Wednesday missed -> on Thursday (unscheduled), streak is 0.
        final HabitStreakResult thuResult = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: <HabitCompletion>[_completion(date: mon)],
          today: thu,
        );
        expect(thuResult.currentStreak, 0);
        expect(thuResult.longestStreak, 1);

        // Friday completed -> starts new streak at 1.
        final HabitStreakResult friResult = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: <HabitCompletion>[
            _completion(date: mon),
            _completion(date: fri),
          ],
          today: fri,
        );
        expect(friResult.currentStreak, 1);
        expect(friResult.longestStreak, 1);
      },
    );

    test('longest streak tracks maximum across multiple broken streaks', () {
      const LocalDate d1 = LocalDate(2026, 11, 1);
      final Habit habit = _buildHabit(createdLocalDate: d1);
      final List<HabitScheduleRule> rules = <HabitScheduleRule>[
        _rule(
          habitId: habit.id,
          effectiveFrom: d1,
          weekdaysMask: WeekdayMask.allDays,
        ),
      ];

      // Run 1: 4 days (Nov 1..4), miss Nov 5, Run 2: 2 days (Nov 6..7),
      // miss Nov 8, Run 3: 3 days (Nov 9..11).
      final List<HabitCompletion> completions = <HabitCompletion>[
        _completion(date: const LocalDate(2026, 11, 1)),
        _completion(date: const LocalDate(2026, 11, 2)),
        _completion(date: const LocalDate(2026, 11, 3)),
        _completion(date: const LocalDate(2026, 11, 4)),
        _completion(date: const LocalDate(2026, 11, 6)),
        _completion(date: const LocalDate(2026, 11, 7)),
        _completion(date: const LocalDate(2026, 11, 9)),
        _completion(date: const LocalDate(2026, 11, 10)),
        _completion(date: const LocalDate(2026, 11, 11)),
      ];

      final HabitStreakResult res = calculator.calculate(
        habit: habit,
        scheduleHistory: rules,
        completions: completions,
        today: const LocalDate(2026, 11, 11),
      );

      expect(res.currentStreak, 3);
      expect(res.longestStreak, 4);
      expect(res.totalCompletedDays, 9);
      expect(res.totalEligibleScheduledDays, 11);
    });

    test(
      'duplicate, unscheduled, and future completion records never inflate streak',
      () {
        const LocalDate mon = LocalDate(2026, 11, 23);
        const LocalDate tue = LocalDate(2026, 11, 24);
        const LocalDate wed = LocalDate(2026, 11, 25);
        const LocalDate fri = LocalDate(2026, 11, 27);

        final int mwf = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);
        final Habit habit = _buildHabit(
          createdLocalDate: mon,
          weekdaysMask: mwf,
        );
        final List<HabitScheduleRule> rules = <HabitScheduleRule>[
          _rule(habitId: habit.id, effectiveFrom: mon, weekdaysMask: mwf),
        ];

        final HabitStreakResult res = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: <HabitCompletion>[
            _completion(idPrefix: 'a', date: mon),
            _completion(idPrefix: 'b', date: mon), // duplicate same day
            _completion(idPrefix: 'c', date: tue), // unscheduled Tuesday
            _completion(idPrefix: 'd', date: wed),
            _completion(idPrefix: 'e', date: fri), // future Friday
          ],
          today: wed,
        );

        expect(res.currentStreak, 2);
        expect(res.longestStreak, 2);
        expect(res.totalCompletedDays, 2);
        expect(res.totalEligibleScheduledDays, 2);
        expect(res.completionPercentage, 100.0);
      },
    );
  });

  group('Historical schedules, calendar boundaries, and DST timezones', () {
    test(
      'evaluates past dates using historical rules after schedule changes',
      () {
        const LocalDate mon = LocalDate(2026, 11, 23);
        const LocalDate tue = LocalDate(2026, 11, 24);
        const LocalDate wed = LocalDate(2026, 11, 25);
        const LocalDate thu = LocalDate(2026, 11, 26);
        const LocalDate fri = LocalDate(2026, 11, 27);
        const LocalDate sat = LocalDate(2026, 11, 28);
        const LocalDate sun = LocalDate(2026, 11, 29);

        final int mwf = WeekdayMask.fromWeekdays(<int>[
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        ]);

        // Created MWF, then switched to Daily starting Saturday Nov 28.
        final Habit habit = _buildHabit(
          createdLocalDate: mon,
          weekdaysMask: WeekdayMask.allDays,
        );
        final List<HabitScheduleRule> rules = <HabitScheduleRule>[
          _rule(habitId: habit.id, effectiveFrom: mon, weekdaysMask: mwf),
          _rule(
            habitId: habit.id,
            effectiveFrom: sat,
            weekdaysMask: WeekdayMask.allDays,
          ),
        ];

        final List<HabitCompletion> completions = <HabitCompletion>[
          _completion(date: mon),
          _completion(date: wed),
          _completion(date: fri),
          _completion(date: sat),
          _completion(date: sun),
        ];

        final HabitStreakResult res = calculator.calculate(
          habit: habit,
          scheduleHistory: rules,
          completions: completions,
          today: sun,
        );

        // Tue & Thu were NOT scheduled under the earlier MWF rule, so streak is 5!
        expect(res.currentStreak, 5);
        expect(res.longestStreak, 5);
        expect(res.totalCompletedDays, 5);
        expect(res.totalEligibleScheduledDays, 5);
        expect(res.completionPercentage, 100.0);

        expect(
          calculator.statusForDate(
            habit: habit,
            scheduleHistory: rules,
            completedDates: completions.map((c) => c.localDate).toSet(),
            date: tue,
            today: sun,
          ),
          DayHabitStatus.unscheduled,
        );
        expect(
          calculator.statusForDate(
            habit: habit,
            scheduleHistory: rules,
            completedDates: completions.map((c) => c.localDate).toSet(),
            date: thu,
            today: sun,
          ),
          DayHabitStatus.unscheduled,
        );
      },
    );

    test('handles leap-year Feb 29 and year transition Dec 31 -> Jan 1', () {
      const LocalDate feb28 = LocalDate(2024, 2, 28);
      const LocalDate feb29 = LocalDate(2024, 2, 29);
      const LocalDate mar01 = LocalDate(2024, 3, 1);

      final Habit leapHabit = _buildHabit(createdLocalDate: feb28);
      final HabitStreakResult leapRes = calculator.calculate(
        habit: leapHabit,
        scheduleHistory: const <HabitScheduleRule>[],
        completions: <HabitCompletion>[
          _completion(date: feb28),
          _completion(date: feb29),
          _completion(date: mar01),
        ],
        today: mar01,
      );
      expect(leapRes.currentStreak, 3);
      expect(leapRes.longestStreak, 3);

      const LocalDate dec30 = LocalDate(2026, 12, 30);
      const LocalDate dec31 = LocalDate(2026, 12, 31);
      const LocalDate jan01 = LocalDate(2027, 1, 1);
      final Habit yearHabit = _buildHabit(createdLocalDate: dec30);
      final HabitStreakResult yearRes = calculator.calculate(
        habit: yearHabit,
        scheduleHistory: const <HabitScheduleRule>[],
        completions: <HabitCompletion>[
          _completion(date: dec30),
          _completion(date: dec31),
          _completion(date: jan01),
        ],
        today: jan01,
      );
      expect(yearRes.currentStreak, 3);
      expect(yearRes.completionPercentage, 100.0);
    });

    test(
      'resolves America/New_York spring-forward & fall-back DST and midnight boundaries accurately',
      () {
        // Spring-forward in America/New_York: 2026-03-08 (23-hour local day, EST -05:00 -> EDT -04:00).
        // 2026-03-08 04:59 UTC is still 2026-03-07 23:59 EST in New York.
        final ZonedDateTimeResolution beforeMidnightEst =
            TimezoneHelper.resolveInstant(
              DateTime.utc(2026, 3, 8, 4, 59),
              timezoneId: 'America/New_York',
            );
        expect(beforeMidnightEst.localDate, const LocalDate(2026, 3, 7));
        expect(beforeMidnightEst.offsetMinutes, -300);

        // 2026-03-08 08:30 UTC is 2026-03-08 04:30 EDT (after 2:00 AM spring-forward).
        final ZonedDateTimeResolution afterSpringForward =
            TimezoneHelper.resolveInstant(
              DateTime.utc(2026, 3, 8, 8, 30),
              timezoneId: 'America/New_York',
            );
        expect(afterSpringForward.localDate, const LocalDate(2026, 3, 8));
        expect(afterSpringForward.offsetMinutes, -240);

        // Fall-back in America/New_York: 2026-11-01 (25-hour local day, EDT -04:00 -> EST -05:00).
        final ZonedDateTimeResolution fallBackMorningEst =
            TimezoneHelper.resolveInstant(
              DateTime.utc(2026, 11, 1, 12, 0),
              timezoneId: 'America/New_York',
            );
        expect(fallBackMorningEst.localDate, const LocalDate(2026, 11, 1));
        expect(fallBackMorningEst.offsetMinutes, -300);

        // Verify streak across 2026-03-07, 2026-03-08 (23h day), 2026-03-09
        // is strictly 3 even though UTC difference between Mar 7 23:59 EST and Mar 9 00:05 EDT is < 48h!
        const LocalDate mar07 = LocalDate(2026, 3, 7);
        const LocalDate mar09 = LocalDate(2026, 3, 9);

        final Habit nyHabit = _buildHabit(
          createdLocalDate: mar07,
          timezoneId: 'America/New_York',
        );
        final HabitStreakResult nyRes = calculator.calculate(
          habit: nyHabit,
          scheduleHistory: const <HabitScheduleRule>[],
          completions: <HabitCompletion>[
            _completion(
              date: beforeMidnightEst.localDate,
              timezoneId: 'America/New_York',
              offsetMinutes: beforeMidnightEst.offsetMinutes,
            ),
            _completion(
              date: afterSpringForward.localDate,
              timezoneId: 'America/New_York',
              offsetMinutes: afterSpringForward.offsetMinutes,
            ),
            _completion(
              date: mar09,
              timezoneId: 'America/New_York',
              offsetMinutes: -240,
            ),
          ],
          today: mar09,
        );
        expect(nyRes.currentStreak, 3);
        expect(nyRes.longestStreak, 3);
      },
    );
  });
}
