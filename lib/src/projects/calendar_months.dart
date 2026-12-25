/// A change to the months of a calendar (#1595), and what becomes of the dates
/// written by it.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';

/// The months a calendar is to have, and which of them each old one is.
@immutable
final class MonthsChange {
  const new _(this.months, this._now);

  /// [month] in the place of the one at [at] of [months]: another name, or
  /// another number of days, leap ones too.
  new set(List<StoryMonth> months, int at, StoryMonth month)
    : this._([...months]..[at] = month, [
        for (final (i, _) in months.indexed) i,
      ]);

  /// [month] put in [months] at [at].
  new add(List<StoryMonth> months, int at, StoryMonth month)
    : this._([...months]..insert(at, month), [
        for (final (i, _) in months.indexed)
          if (i < at) i else i + 1,
      ]);

  /// The month at [at] taken out of [months].
  new remove(List<StoryMonth> months, int at)
    : this._([...months]..removeAt(at), [
        for (final (i, _) in months.indexed)
          if (i == at) null else if (i < at) i else i - 1,
      ]);

  /// The month at [at] of [months] a place later, or earlier for a [step]
  /// of -1.
  new move(List<StoryMonth> months, int at, int step)
    : this._(
        [...months]
          ..removeAt(at)
          ..insert(at + step, months[at]),
        [
          for (final (i, _) in months.indexed)
            if (i == at) at + step else if (i == at + step) at else i,
        ],
      );

  /// The new months.
  final List<StoryMonth> months;

  /// Where each old month is now, null for the one that is gone.
  final List<int?> _now;

  /// [date] on the same day of the same month: on the last day of a month that
  /// has fewer, and on the day before one that is gone.
  StoryDate keep(StoryDate date) {
    final at = date.month - 1;
    if (at < 0 || at >= _now.length || months.isEmpty) return date;
    final to = StoryCalendar(path: '', months: months);
    if (_now[at] case final now?) {
      final days = to.daysIn(date.year, now + 1);
      final day = date.day > days ? days : date.day;
      return StoryDate(date.year, now + 1, day, minutes: date.minutes);
    }
    return at == 0
        ? StoryDate(date.year, 1, 1, minutes: date.minutes)
        : StoryDate(
            date.year,
            at,
            to.daysIn(date.year, at),
            minutes: date.minutes,
          );
  }
}

/// [text], a calendar's note, with [months].
String withMonths(String text, List<StoryMonth> months) => setFrontmatterKey(
  text,
  'months',
  months.isEmpty
      ? ''
      : frontmatterListYaml([
          for (final (:name, :days, :leap) in months)
            frontmatterFlowItem(
              leap == null
                  ? '$name $days'
                  : '$name $days +${leap.days} every ${leap.every.join('/')}',
            ),
        ]),
);
