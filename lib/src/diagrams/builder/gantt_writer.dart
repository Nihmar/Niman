/// Writes a [GanttDraft] as the body of a ```` ```mermaid ```` fence
/// (#1585).
library;

import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/gantt_parser.dart';

/// The body of a Gantt chart's fence for [draft]: the header, its settings,
/// then a row a line, with no line ending after the last.
String writeGantt(GanttDraft draft) => [
  ...draft.preamble,
  'gantt',
  if (draft.title case final title?) '  title ${writeRowText(title)}',
  if (draft.dateFormat case final format?) '  dateFormat $format',
  if (draft.axisFormat.trim().isNotEmpty)
    '  axisFormat ${draft.axisFormat.trim()}',
  if (_daysOff(draft.daysOff) case final days when days.isNotEmpty)
    '  excludes $days',
  for (final row in draft.rows)
    switch (row) {
      SectionRowDraft(:final name) => '  section ${writeRowText(name)}',
      KeptRowDraft(:final line) => '  $line',
      final GanttTaskDraft task => '  ${_task(task)}',
      _ => throw ArgumentError.value(row, 'row', 'not of a Gantt chart'),
    },
].join('\n');

String _daysOff(GanttDaysOff off) => [
  if (off.weekends) 'weekends',
  for (final day in [...off.weekdays]..sort()) ganttWeekdays[day - 1],
  ...off.dates,
].join(', ');

/// [text] for a row that has it unquoted, to its line's end: with no colon,
/// which would part it, and a blank for none.
String writeRowText(String text) => text.isEmpty
    ? '#32;'
    : encodeDraftText(
        text,
        singleLine: true,
        sequence: true,
      ).replaceAll(':', '#58;');

/// [written], a row's text at the start of its line, with its first letter
/// an entity where [keyword] would read a statement there.
String guardRowStart(String written, RegExp keyword) =>
    keyword.matchAsPrefix(written) == null
    ? written
    : '#${written.codeUnitAt(0)};${written.substring(1)}';

/// What a task may not start with: a statement's word, and a date, which
/// Mermaid's own reader takes apart.
final RegExp _keyword = RegExp(
  '(?:gantt|title|dateformat|axisformat|excludes|section|'
  '${ganttIgnored.join('|')})\\b|'
  r'\d{4}-\d\d-\d\d',
  caseSensitive: false,
);

String _task(GanttTaskDraft task) {
  final data = [
    if (task.done) 'done',
    if (task.active) 'active',
    if (task.critical) 'crit',
    if (task.milestone) 'milestone',
    ?task.id,
    ?task.start,
    task.end,
  ].join(', ');
  return '${guardRowStart(writeRowText(task.label), _keyword)} : $data';
}
