/// How the interface writes a day: its parts in the order of the app's
/// language.
///
/// The formats a person writes themselves — a template's, the journal's file
/// names — are theirs and never pass through here.
library;

import 'package:niman/src/core/language.dart';
import 'package:niman/src/templates/engine.dart';

/// [day] in the app's language, by the parts asked for: `7 Sep` as it stands,
/// `Monday 7 September 2026` with all of them and [long] names.
///
/// Most languages read as English does here. The others follow CLDR, which
/// puts the month or the year first, or the weekday last.
String dateText(
  DateTime day, {
  bool weekday = false,
  bool month = true,
  bool year = false,
  bool long = false,
}) {
  final name = long ? 'dddd' : 'ddd';
  final (before, date, after) = switch (AppLanguages.resolved) {
    AppLanguage.chinese => (
      '',
      '${year ? 'YYYY年' : ''}${month ? 'M月' : ''}D日',
      name,
    ),
    AppLanguage.japanese => (
      '',
      '${year ? 'YYYY年' : ''}${month ? 'M月' : ''}D日',
      long ? name : '($name)',
    ),
    AppLanguage.hungarian => (
      '',
      '${year ? 'YYYY. ' : ''}'
          '${month ? (long ? 'MMMM ' : 'MMM. ') : ''}D.',
      ', $name',
    ),
    AppLanguage.basque => (
      '',
      switch ((month, long, year)) {
        (false, _, _) => 'D',
        (_, true, true) => "YYYY'(e)ko' MMMM'ren' D'(a)'",
        (_, true, false) => "MMMM D'(a)'",
        (_, false, true) => "YYYY MMM. D'(a)'",
        (_, false, false) => "MMM. D'(a)'",
      },
      ', $name',
    ),
    AppLanguage.lithuanian => (
      '',
      switch ((month, long)) {
        (false, _) => 'D',
        (_, true) =>
          "${year ? "YYYY 'm.' " : ''}"
              "'${_lithuanianMonthsOf[day.month - 1]}' D 'd.'",
        (_, false) => year ? 'YYYY-MM-DD' : 'MM-DD',
      },
      ', $name',
    ),
    AppLanguage.latvian => (
      '$name, ',
      "${year ? (long ? "YYYY. 'gada' " : "YYYY. 'g.' ") : ''}"
          'D.${month ? (long ? ' MMMM' : ' MMM') : ''}',
      '',
    ),
    final language => (
      language == AppLanguage.turkish ? '' : '$name ',
      'D${month ? (long ? ' MMMM' : ' MMM') : ''}${year ? ' YYYY' : ''}',
      language == AppLanguage.turkish ? ' $name' : '',
    ),
  };
  return formatDateTime(day, weekday ? '$before$date$after' : date);
}

/// The months as a Lithuanian day has them: *liepos 7 d.*, where the month by
/// itself is *liepa*.
const List<String> _lithuanianMonthsOf = [
  'sausio',
  'vasario',
  'kovo',
  'balandžio',
  'gegužės',
  'birželio',
  'liepos',
  'rugpjūčio',
  'rugsėjo',
  'spalio',
  'lapkričio',
  'gruodžio',
];
