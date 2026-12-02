import 'package:flutter_test/flutter_test.dart';

import 'package:habit_on/core/utils/local_date.dart';

void main() {
  group('LocalDate', () {
    test('parses, formats, and compares canonical YYYY-MM-DD dates', () {
      final LocalDate d1 = LocalDate.parse('2026-12-02');
      final LocalDate d2 = LocalDate.parse('2026-12-03');

      expect(d1.toIsoString(), '2026-12-02');
      expect(d1 < d2, isTrue);
      expect(d2 > d1, isTrue);
      expect(d1.addDays(1), d2);
    });

    test('handles month, year, and leap-year boundaries cleanly', () {
      expect(
        const LocalDate(2024, 2, 28).addDays(1),
        const LocalDate(2024, 2, 29),
      );
      expect(
        const LocalDate(2026, 12, 31).addDays(1),
        const LocalDate(2027, 1, 1),
      );
      expect(
        const LocalDate(2027, 1, 1).addDays(-1),
        const LocalDate(2026, 12, 31),
      );
    });

    test('rejects malformed or out-of-range calendar dates', () {
      expect(() => LocalDate.parse('2026-13-01'), throwsFormatException);
      expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
      expect(() => LocalDate.parse('not-a-date'), throwsFormatException);
    });
  });

  group('WeekdayMask', () {
    test('round-trips weekday sets and formats summaries accurately', () {
      final int mwf = WeekdayMask.fromWeekdays(<int>[
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      ]);

      expect(WeekdayMask.toWeekdays(mwf), <int>{
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday,
      });
      expect(WeekdayMask.containsWeekday(mwf, DateTime.monday), isTrue);
      expect(WeekdayMask.containsWeekday(mwf, DateTime.tuesday), isFalse);
      expect(WeekdayMask.formatSummary(mwf), 'Mon, Wed, Fri');
      expect(WeekdayMask.formatSummary(WeekdayMask.allDays), 'Every day');
      expect(WeekdayMask.formatSummary(WeekdayMask.weekdaysOnly), 'Weekdays');
    });
  });
}
