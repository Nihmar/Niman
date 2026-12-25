// #1595: the dates of a story and the calendars they are read by. A day typed
// in one calendar and read in another comes back the same, and a change to the
// months of the main one says what becomes of the dates.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/projects/calendar_months.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/projects/story/story_text.dart';

StoryCalendar _read(String head, {String path = 'Main.md'}) =>
    StoryCalendar.read(
      '---\ntype: story-calendar\n$head---\n',
      path: path,
      name: '',
    );

const _tides =
    'months:\n  - Sowing 36\n  - Wind 36\n  - Rain 36\n  - Salt 36\n'
    '  - Harvest 36\n  - Net 36\n  - Oar 36\n  - Frost 36\n  - Ash 36\n'
    '  - Mist 36\nweek: [First, High, Dead]\nera: "after the Founding"\n';

const _nets =
    'day_one: 296-04-12\nmonths: [Heron 28, Eel 28, Oar 28, Net 28, Gull 28, '
    'Pearl 28, Reef 28, Ebb 28, Squall 28, Lantern 28, Kelp 28, Tern 28, '
    'Still 28]\nera: of the Nets\n';

void main() {
  group('a date', () {
    test('reads and writes back, with its time and before the first year', () {
      for (final text in [
        '312-08-17',
        '312-08-17 14:30',
        '-12-03-01',
        '2026-12-25 00:05',
      ]) {
        expect('${StoryDate.tryParse(text)}', text);
      }
      expect('${StoryDate.tryParse(' 312-8-7T4:30:00 ')}', '312-08-07 04:30');
    });

    test('is not made of anything else', () {
      for (final text in [
        null,
        '',
        'the third day',
        '312',
        '312-08',
        '312-00-01',
        '312-08-00',
        '312-08-17 24:00',
        '312-08-17 10:60',
      ]) {
        expect(StoryDate.tryParse(text), isNull, reason: '$text');
      }
    });

    test('is in order with no calendar', () {
      final dates = [
        '312-08-17 09:00',
        '312-10-01',
        '-3-01-01',
        '312-08-17',
        '98-12-30',
        '312-08-17 10:00',
      ].map(StoryDate.tryParse).nonNulls.toList()..sort();
      expect(dates.map((date) => '$date'), [
        '-3-01-01',
        '98-12-30',
        '312-08-17',
        '312-08-17 09:00',
        '312-08-17 10:00',
        '312-10-01',
      ]);
    });
  });

  group('a calendar', () {
    test('counts the days of its months', () {
      final tides = _read(_tides);
      expect(tides.counts, isTrue);
      expect(tides.yearLength, 360);
      expect(tides.daysIn(312, 8), 36);
      expect(tides.daysIn(312, 11), 0);
      expect(tides.dayOf(const StoryDate(1, 1, 1)), 0);
      expect(tides.dayOf(const StoryDate(312, 8, 37)), isNull);
      expect(tides.dayOf(const StoryDate(312, 11, 1)), isNull);
      expect(tides.dayOf(const StoryDate(0, 10, 36)), -1);
    });

    test('with a month that says no days counts none, and says which', () {
      final broken = _read('months: [Sowing 36, Wind, Mist 0]\n');
      expect(broken.broken, ['Wind', 'Mist 0']);
      expect(broken.months, [(name: 'Sowing', days: 36, leap: null)]);
      expect(broken.counts, isFalse);
      expect(broken.dayOf(const StoryDate(1, 1, 1)), isNull);
      expect(_read('months:\n').counts, isFalse);
    });

    test('has the leap days its months say (#1595)', () {
      // The real one, written as an invented one.
      final ours = _read(
        'months: [Jan 31, Feb 28 +1 every 4/100/400, Mar 31, Apr 30, May 31, '
        'Jun 30, Jul 31, Aug 31, Sep 30, Oct 31, Nov 30, Dec 31]\n',
      );
      const real = StoryCalendar.real();
      expect(ours.broken, isEmpty);
      expect((ours.yearLength, ours.leapDays), (365, 1));
      for (var day = -800000; day < 800000; day += 13) {
        final date = real.at(day);
        if (ours.at(day) != date || ours.dayOf(date) != day) {
          fail('$date is ${ours.at(day)}, the day ${ours.dayOf(date)}');
        }
      }
      expect(
        [
          for (final year in [1900, 2000, 2023, 0, -4]) ours.daysIn(year, 2),
        ],
        [28, 29, 28, 29, 29],
      );
      // A shorter February keeps nothing of the day it had more.
      final change = MonthsChange.set(ours.months, 1, (
        name: 'Feb',
        days: 28,
        leap: null,
      ));
      expect(
        change.keep(const StoryDate(2024, 2, 29)),
        const StoryDate(2024, 2, 28),
      );
      expect(
        MonthsChange.set(ours.months, 1, (
          name: 'February',
          days: 28,
          leap: ours.months[1].leap,
        )).keep(const StoryDate(2024, 2, 29)),
        const StoryDate(2024, 2, 29),
      );
      // What says no years is a line to put right.
      const wrong = [
        'Wind 36 +1 every',
        'Wind 36 +1 every 4/6',
        'Wind 36 +1',
        'Wind 36 +0 every 4',
      ];
      expect(_read('months: [${wrong.join(', ')}]\n').broken, wrong);
    });

    test('is the real one, leap years included', () {
      const real = StoryCalendar.real();
      expect(real.dayOf(const StoryDate(2024, 2, 29)), isNotNull);
      expect(real.dayOf(const StoryDate(2023, 2, 29)), isNull);
      // A Friday.
      final day = real.dayOf(const StoryDate(2026, 12, 25))!;
      expect(real.weekdayOf(day), 4);
      expect(real.at(day), const StoryDate(2026, 12, 25));
      expect(real.at(-1), const StoryDate(0, 12, 31));
    });

    test('reads the days of the plan as the plan has them', () {
      final tides = _read(_tides);
      final nets = _read(_nets, path: 'Nets.md');
      final calendars = ProjectCalendars(main: tides, others: [nets]);
      for (final (written, other) in [
        ('298-01-03', '2-09-16'),
        ('305-02-21', '9-10-14'),
        ('312-08-14', '17-03-27'),
        ('312-08-16', '17-04-01'),
        ('312-10-01 08:15', '17-06-02 08:15'),
      ]) {
        final date = StoryDate.tryParse(written)!;
        final there = calendars.inCalendar(date, nets)!;
        expect('$there', other);
        expect('${calendars.fromCalendar(there, nets)}', written);
      }
      // Any day the two share says where the first one falls.
      expect(
        calendars.dayOneOf(
          nets,
          theirs: const StoryDate(17, 4, 1),
          date: const StoryDate(312, 8, 16),
        ),
        const StoryDate(296, 4, 12),
      );
    });

    test('gives every day of a long range back the same', () {
      final tides = _read(_tides);
      final nets = _read(_nets, path: 'Nets.md');
      for (final main in [tides, const StoryCalendar.real()]) {
        final calendars = ProjectCalendars(main: main, others: [nets]);
        StoryDate? last;
        for (var day = -200000; day < 200000; day++) {
          final date = main.at(day);
          if (main.dayOf(date) != day) fail('$date is not the day $day');
          final there = calendars.inCalendar(date, nets)!;
          if (calendars.fromCalendar(there, nets) != date) {
            fail('$date comes back as another day from $there');
          }
          if (last != null && last.compareTo(there) >= 0) {
            fail('$there does not follow $last');
          }
          last = there;
        }
      }
    });

    test('that does not say where it starts is no way to read a date', () {
      final tides = _read(_tides);
      expect(ProjectCalendars(others: [tides]).others, isEmpty);
      expect(
        ProjectCalendars(
          main: tides,
          others: [
            _read('day_one: 300-02-37\nmonths: [One 10]\n', path: 'O.md'),
          ],
        ).others,
        isEmpty,
      );
    });
  });

  group('the months of a calendar', () {
    final months = _read('months: [Sowing 30, Wind 20, Rain 30]\n').months;
    const date = StoryDate(5, 2, 20, minutes: 60);

    test('change, and the dates keep their day', () {
      // Another name, or a month at the end, moves nothing.
      expect(
        MonthsChange.set(months, 1, (
          name: 'Gale',
          days: 25,
          leap: null,
        )).keep(date),
        date,
      );
      expect(
        MonthsChange.add(months, 3, (
          name: 'Mist',
          days: 9,
          leap: null,
        )).keep(date),
        date,
      );
      expect(
        MonthsChange.set(months, 1, (
          name: 'Wind',
          days: 12,
          leap: null,
        )).keep(date),
        const StoryDate(5, 2, 12, minutes: 60),
      );
      expect(
        MonthsChange.add(months, 0, (
          name: 'Mist',
          days: 9,
          leap: null,
        )).keep(date),
        const StoryDate(5, 3, 20, minutes: 60),
      );
      final later = MonthsChange.move(months, 1, 1);
      expect(later.months.map((it) => it.name), ['Sowing', 'Rain', 'Wind']);
      expect('${later.keep(date)}', '5-03-20 01:00');
      expect('${later.keep(const StoryDate(5, 3, 1))}', '5-02-01');
      // One that is gone leaves its dates on the day before it.
      final gone = MonthsChange.remove(months, 1);
      expect('${gone.keep(date)}', '5-01-30 01:00');
      expect('${gone.keep(const StoryDate(5, 3, 1))}', '5-02-01');
    });

    test('are written back in their note', () {
      final text = withMonths(
        '---\ntype: story-calendar\n$_tides---\nText.\n',
        [
          (name: 'Sowing', days: 3, leap: (days: 2, every: [4, 100])),
          (name: 'Wind, late', days: 4, leap: null),
        ],
      );
      final read = StoryCalendar.read(text, path: 'C.md', name: '').months;
      expect(read.first.leap?.days, 2);
      expect(read.first.leap?.every, [4, 100]);
      expect(read.last, (name: 'Wind, late', days: 4, leap: null));
      expect(text, contains('Sowing 3 +2 every 4/100'));
      expect(text, contains('week: [First, High, Dead]'));
      expect(text, endsWith('---\nText.\n'));
    });
  });

  test('a day reads by the names of its calendar', () {
    AppLanguages.choice = AppLanguage.english;
    addTearDown(AppLanguages.reset);
    final tides = _read(_tides);
    const date = StoryDate(312, 8, 17, minutes: 870);
    expect(
      storyDateText(tides, date),
      '17 Frost 312 after the Founding, 14:30',
    );
    expect(storyDateText(tides, date, year: false), '17 Frost, 14:30');
    expect(storyDateText(tides, const StoryDate(-3, 1, 1)), '1 Sowing −3');
    expect(
      storyDateText(const StoryCalendar.real(), const StoryDate(2026, 12, 25)),
      'December 25, 2026',
    );
    expect(
      storyDateText(
        _read('${_tides}era_before: before it\n'),
        const StoryDate(-3, 1, 1),
      ),
      '1 Sowing 3 before it',
    );
    // One the calendar has not is as it is written, and so is what is no date.
    expect(storyDateText(tides, const StoryDate(312, 8, 40)), '312-08-40');
    const field = ProjectField(
      key: 'when',
      label: 'When',
      kind: ProjectFieldKind.storyDate,
    );
    expect(storyFieldText(tides, field, 'the third day'), 'the third day');
  });
}
