/// How a day of a story reads (#1595): the names of its calendar in place of
/// the numbers of its note.
library;

import 'package:intl/intl.dart' as intl;
import 'package:niman/src/core/language.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/strings.dart';

/// The app's language, as far as its dates are loaded.
String get _locale {
  final code = AppLanguages.resolved.id;
  try {
    if (intl.DateFormat.localeExists(code)) return code;
  } on Exception {
    // None is loaded before the app's first frame.
  }
  return 'en_US';
}

/// What [calendar] is called.
String storyCalendarName(StoryCalendar calendar) =>
    calendar.isReal ? AppStrings.storyRealCalendar : calendar.name;

/// The name of the month [month] of [calendar], from 1.
String storyMonthName(StoryCalendar calendar, int month) => calendar.isReal
    ? AppStrings.monthNames[month - 1]
    : calendar.months[month - 1].name;

/// The name of the day at [day] of the week of [calendar].
String storyWeekdayName(StoryCalendar calendar, int day) =>
    calendar.isReal ? AppStrings.weekdayNames[day] : calendar.week[day];

/// [date] of [calendar] as one reads it; as it is written when the calendar has
/// no such day. Without its [year] where the year is said already.
String storyDateText(
  StoryCalendar calendar,
  StoryDate date, {
  bool year = true,
}) {
  if (calendar.dayOf(date) == null) return '$date';
  final String day;
  if (calendar.isReal && (date.year > 0 || !year)) {
    final format = year
        ? intl.DateFormat.yMMMMd(_locale)
        : intl.DateFormat.MMMMd(_locale);
    day = format.format(DateTime(date.year, date.month, date.day));
  } else {
    day = [
      '${date.day}',
      storyMonthName(calendar, date.month),
      if (year)
        if (date.year < 0 && calendar.eraBefore.isNotEmpty)
          '${-date.year} ${calendar.eraBefore}'
        else ...[
          '${date.year}'.replaceFirst('-', '−'),
          if (date.year > 0 && calendar.era.isNotEmpty) calendar.era,
        ],
    ].join(' ');
  }
  return date.minutes == null ? day : '$day, ${date.time}';
}

/// [written], what a note has in [field], as one reads it: a day of the story
/// by the project's main [calendar], and anything else as it is.
String storyFieldText(
  StoryCalendar calendar,
  ProjectField field,
  String written,
) => switch (field.kind) {
  ProjectFieldKind.storyDate => switch (StoryDate.tryParse(written)) {
    final date? => storyDateText(calendar, date),
    null => written,
  },
  _ => written,
};
