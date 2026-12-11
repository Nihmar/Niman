// The journal's streak, its entries of the same date in earlier years and the
// days of a week (#1486).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/journal/journal_insights.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

void main() {
  group('the streak', () {
    test('counts the days in a row ending today', () {
      final days = [
        d(2026, 5, 1),
        d(2026, 5, 8),
        d(2026, 5, 9),
        d(2026, 5, 10),
      ];
      expect(journalStreak(days, d(2026, 5, 10)), 3);
    });

    test('holds while today is not written yet', () {
      final days = [d(2026, 5, 8), d(2026, 5, 9)];
      expect(journalStreak(days, d(2026, 5, 10)), 2);
    });

    test('is broken by a missing day, and is zero without entries', () {
      expect(journalStreak([d(2026, 5, 7), d(2026, 5, 8)], d(2026, 5, 10)), 0);
      expect(journalStreak(const [], d(2026, 5, 10)), 0);
    });

    test('runs across months and years', () {
      final days = [d(2025, 12, 31), d(2026, 1, 1), d(2026, 1, 2)];
      expect(journalStreak(days, d(2026, 1, 2)), 3);
    });
  });

  group('on this day', () {
    test('lists the same date of earlier years, newest first', () {
      final days = [
        d(2023, 5, 10),
        d(2025, 5, 10),
        d(2025, 5, 11),
        d(2026, 5, 10),
        d(2024, 6, 10),
      ];
      expect(journalOnThisDay(days, d(2026, 5, 10)), [
        d(2025, 5, 10),
        d(2023, 5, 10),
      ]);
    });

    test('stops at the limit', () {
      final days = [for (var y = 2015; y < 2026; y++) d(y, 3, 3)];
      final found = journalOnThisDay(days, d(2026, 3, 3), limit: 3);
      expect(found.map((day) => day.year), [2025, 2024, 2023]);
    });

    test('a 29th of February matches only a leap year', () {
      final days = [d(2024, 2, 29), d(2025, 2, 28)];
      expect(journalOnThisDay(days, d(2028, 2, 29)), [d(2024, 2, 29)]);
      expect(journalOnThisDay(days, d(2026, 2, 28)), [d(2025, 2, 28)]);
    });
  });

  group('the week', () {
    test('starts on the first day of the week', () {
      // 2026-05-13 is a Wednesday.
      expect(journalWeekStart(d(2026, 5, 13), 1), d(2026, 5, 11));
      expect(journalWeekStart(d(2026, 5, 13), 0), d(2026, 5, 10));
      expect(journalWeekStart(d(2026, 5, 13), 6), d(2026, 5, 9));
      expect(journalWeekStart(d(2026, 5, 11), 1), d(2026, 5, 11));
    });

    test('has seven days, across a month end', () {
      final days = journalWeekDays(d(2026, 5, 27));
      expect(days.length, 7);
      expect(days.last, d(2026, 6, 2));
    });
  });
}
