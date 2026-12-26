import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/holidays/holiday_choices.dart';
import 'package:niman/src/holidays/holiday_dates.dart';
import 'package:niman/src/holidays/holiday_drawing.dart';
import 'package:niman/src/ui/holidays/holiday_art.dart';
import 'package:niman/src/ui/holidays/holiday_colors.dart';
import 'package:path/path.dart' as p;

void main() {
  Holiday? on(int year, int month, int day, AppLanguage language) => holidayOf(
    DateTime(year, month, day, 15, 30),
    language,
    isOn: (holiday) => holiday.startsOn(language),
  )?.holiday;

  test('Easter, by the Western and by the Orthodox calendar', () {
    expect(
      [
        for (final year in [2024, 2025, 2026, 2027, 2038]) westernEaster(year),
      ],
      [
        DateTime(2024, 3, 31),
        DateTime(2025, 4, 20),
        DateTime(2026, 4, 5),
        DateTime(2027, 3, 28),
        DateTime(2038, 4, 25),
      ],
    );
    expect(
      [
        for (final year in [2024, 2025, 2026, 2027]) orthodoxEaster(year),
      ],
      [
        DateTime(2024, 5, 5),
        DateTime(2025, 4, 20),
        DateTime(2026, 4, 12),
        DateTime(2027, 5, 2),
      ],
    );
  });

  test('Christmas lasts nine days, by the calendar of the language', () {
    const italian = AppLanguage.italian;
    expect(on(2026, 12, 17, italian), isNull);
    expect(on(2026, 12, 18, italian), Holiday.christmas);
    expect(on(2026, 12, 26, italian), Holiday.christmas);
    expect(on(2026, 12, 27, italian), isNull);

    const serbian = AppLanguage.serbian;
    expect(on(2026, 12, 25, serbian), isNull);
    expect(on(2027, 1, 2, serbian), Holiday.christmas);
    expect(on(2027, 1, 8, serbian), Holiday.christmas);
    expect(on(2027, 1, 9, serbian), isNull);

    const belarusian = AppLanguage.belarusian;
    expect(on(2026, 12, 25, belarusian), Holiday.christmas);
    expect(on(2027, 1, 7, belarusian), Holiday.christmas);

    expect(on(2026, 12, 25, AppLanguage.chinese), isNull);
  });

  test('New Year is on both sides of the year, over a Christmas near it', () {
    for (final language in [AppLanguage.english, AppLanguage.serbian]) {
      expect(on(2026, 12, 31, language), Holiday.newYear);
      expect(on(2027, 1, 1, language), Holiday.newYear);
    }
  });

  test('a day of its own only in the languages it belongs to', () {
    expect(on(2027, 1, 6, AppLanguage.italian), Holiday.epiphany);
    expect(on(2027, 1, 6, AppLanguage.english), isNull);
    expect(on(2027, 2, 9, AppLanguage.italian), Holiday.carnival);
    expect(on(2027, 2, 10, AppLanguage.italian), isNull);
    expect(on(2027, 2, 6, AppLanguage.chinese), Holiday.lunarNewYear);
    expect(on(2026, 11, 8, AppLanguage.hindi), Holiday.diwali);
    expect(on(2027, 3, 1, AppLanguage.romanian), Holiday.firstMarch);
    expect(on(2026, 12, 5, AppLanguage.dutch), Holiday.saintNicholas);
    expect(on(2026, 12, 6, AppLanguage.german), Holiday.saintNicholas);
    // The Friday from 19 to 25 June.
    expect(on(2026, 6, 19, AppLanguage.swedish), Holiday.midsummer);
    expect(on(2027, 6, 25, AppLanguage.finnish), Holiday.midsummer);
    expect(on(2027, 6, 18, AppLanguage.finnish), isNull);
    expect(on(2027, 6, 24, AppLanguage.danish), Holiday.midsummer);
  });

  test('of two at once, the one that falls today', () {
    // Saint Valentine's in the days of Carnival, whose Tuesday is the 17th.
    expect(on(2026, 2, 13, AppLanguage.italian), Holiday.carnival);
    expect(on(2026, 2, 14, AppLanguage.italian), Holiday.valentine);
    // World Book Day on the Saturday before Easter.
    expect(on(2011, 4, 23, AppLanguage.english), Holiday.bookDay);
  });

  test('past the end of a table there is nothing, and no error', () {
    expect(
      nextHolidaySpan(Holiday.diwali, AppLanguage.hindi, DateTime(2036)),
      isNull,
    );
    expect(
      nextHolidaySpan(
        Holiday.lunarNewYear,
        AppLanguage.chinese,
        DateTime(2041),
      ),
      isNull,
    );
  });

  test('the next Christmas is this one until it is over', () {
    DateTime? next(DateTime today) =>
        nextHolidaySpan(Holiday.christmas, AppLanguage.english, today)?.day;
    expect(next(DateTime(2026, 12, 26)), DateTime(2026, 12, 25));
    expect(next(DateTime(2026, 12, 27)), DateTime(2027, 12, 25));
  });

  test('the choices survive a restart, and nonsense is as shipped', () {
    final choices = const HolidayChoices(
      motion: false,
      played: '2026-12-25',
    ).withDay(Holiday.christmas, on: true).withDay(Holiday.easter, on: false);
    expect(HolidayChoices.fromJson(choices.toJson()), choices);
    expect(choices.isOn(Holiday.christmas, AppLanguage.turkish), isTrue);
    expect(choices.isOn(Holiday.easter, AppLanguage.italian), isFalse);
    for (final json in [null, '', '[1]', '{"days":{"easter":3,"x":true}}']) {
      expect(HolidayChoices.fromJson(json), const HolidayChoices());
    }
  });

  test('every drawing is there, in colors the theme gives', () {
    final colors = {
      for (final name in holidayColors(const ColorScheme.light()).keys)
        name: '#102030',
    };
    final names = {
      for (final holiday in Holiday.values) ...[
        for (final language in [AppLanguage.english, AppLanguage.greek])
          holidayFriezeFile(holiday, language),
        if (holiday.big) '${holiday.id}_scene',
      ],
    };
    for (final name in names) {
      final svg = File(p.join('assets', 'holidays', '$name.svg'))
          .readAsStringSync();
      final parts = readHolidayDrawing(svg, colors);
      expect(parts, isNotEmpty, reason: name);
      for (final part in parts) {
        final motion = part.motion;
        if (motion == null) continue;
        final seconds = HolidayMotion.values.byName(motion).seconds;
        expect(part.delay + seconds, lessThanOrEqualTo(3), reason: name);
      }
    }
    // And no file that nothing draws.
    expect(
      Directory(p.join('assets', 'holidays'))
          .listSync()
          .map((file) => p.basenameWithoutExtension(file.path)),
      unorderedEquals(names),
    );
  });
}
