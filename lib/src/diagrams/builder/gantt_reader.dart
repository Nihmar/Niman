/// Reads the body of a `gantt` fence into a [GanttDraft] (#1585).
library;

import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/gantt_dates.dart';
import 'package:niman/src/diagrams/gantt_parser.dart';
import 'package:niman/src/diagrams/gantt_tasks.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// Reads [lines], which start, past those kept, with the `gantt` header.
///
/// A task's line is read by the drawing parser's own `readGanttTask`; the
/// dates are then left as they are written. A comment and a statement that
/// is not drawn — `todayMarker`, `click` — are rows of their own.
///
/// Throws a [DraftUnsupported] for what a [GanttDraft] does not hold.
GanttDraft readGantt(List<BodyLine> lines) {
  final preamble = <String>[];
  final rows = <SectionedRow>[];
  final settings = <String, String>{};
  final ids = <String>{};
  var sawHeader = false;
  for (final line in lines) {
    final key = 'r${rows.length}';
    if (line.kept) {
      if (sawHeader) {
        rows.add(KeptRowDraft(key: key, line: line.text));
      } else {
        preamble.add(line.text);
      }
      continue;
    }
    if (!sawHeader) {
      if (line.text.toLowerCase() != 'gantt') {
        throw DraftUnsupported(
          line.number,
          DraftIssue.unknownStatement,
          line.text,
        );
      }
      sawHeader = true;
      continue;
    }
    final space = line.text.indexOf(RegExp(r'[\s:]'));
    final word = (space < 0 ? line.text : line.text.substring(0, space))
        .toLowerCase();
    final rest = space < 0 ? '' : line.text.substring(space).trim();
    if (word == 'section') {
      rows.add(SectionRowDraft(key: key, name: draftRowText(rest)));
    } else if (const {
      'title',
      'dateformat',
      'axisformat',
      'excludes',
    }.contains(word)) {
      if (settings.containsKey(word)) {
        throw DraftUnsupported(
          line.number,
          DraftIssue.repeatedDefinition,
          line.text,
        );
      }
      settings[word] = rest;
    } else if (word == 'accdescr' && rest.contains('{')) {
      throw DraftUnsupported(line.number, DraftIssue.metadata, line.text);
    } else if (ganttIgnored.contains(word)) {
      rows.add(KeptRowDraft(key: key, line: line.text));
    } else {
      final task = _task(line, key);
      if (task.id != null && !ids.add(task.id!)) {
        throw DraftUnsupported(
          line.number,
          DraftIssue.repeatedDefinition,
          line.text,
        );
      }
      rows.add(task);
    }
  }
  final dateFormat = settings['dateformat'];
  final title = decodeMermaidEntities(settings['title'] ?? '');
  return GanttDraft(
    rows: rows,
    title: title.isEmpty ? null : title,
    preamble: preamble,
    dateFormat: dateFormat,
    axisFormat: settings['axisformat'] ?? '',
    daysOff: _daysOff(settings['excludes'] ?? '', dateFormat),
  );
}

/// [written], a row's text, as it is typed: a blank one is how a row with no
/// text yet is written.
String draftRowText(String written) {
  final text = decodeMermaidEntities(written);
  return text == ' ' ? '' : text;
}

GanttTaskDraft _task(BodyLine line, String key) {
  final colon = line.text.indexOf(':');
  if (colon <= 0) {
    throw DraftUnsupported(line.number, DraftIssue.unknownStatement, line.text);
  }
  final spec = readGanttTask(
    draftRowText(line.text.substring(0, colon).trim()),
    line.text.substring(colon + 1),
    0,
    line.number,
  );
  return GanttTaskDraft(
    key: key,
    label: spec.label,
    id: spec.id,
    start: spec.start == null ? null : ganttReference(spec.start!),
    end: ganttReference(spec.end),
    done: spec.tags.contains('done'),
    active: spec.tags.contains('active'),
    critical: spec.tags.contains('crit'),
    milestone: spec.tags.contains('milestone'),
  );
}

GanttDaysOff _daysOff(String written, String? dateFormat) {
  final read = readGanttExcludes(
    written,
    GanttDateFormat.of(dateFormat ?? ganttDefaultFormat),
    1,
  );
  return (
    weekends: read.weekends,
    weekdays: read.weekdays,
    dates: [
      for (final item in written.split(RegExp(r'[\s,]+')))
        if (item.isNotEmpty &&
            item.toLowerCase() != 'weekends' &&
            !ganttWeekdays.contains(item.toLowerCase()))
          item,
    ],
  );
}
