/// Writes a [TimelineDraft] as the body of a ```` ```mermaid ```` fence
/// (#1585).
library;

import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/gantt_writer.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';

/// The body of a timeline's fence for [draft]: the header, the title, then
/// the rows, a period with the first of its events on its line and the
/// others under it, with no line ending after the last.
String writeTimeline(TimelineDraft draft) {
  final lines = [
    ...draft.preamble,
    'timeline',
    if (draft.title case final title?) '  title ${writeRowText(title)}',
  ];
  SectionedRow? before;
  for (final row in draft.rows) {
    switch (row) {
      case SectionRowDraft(:final name):
        lines.add('  section ${writeRowText(name)}');
      case KeptRowDraft(:final line):
        lines.add('  $line');
      case PeriodDraft(:final label):
        lines.add('  ${guardRowStart(writeRowText(label), _keyword)}');
      case EventDraft(:final label) when before is PeriodDraft:
        lines.last += ' : ${_event(label)}';
      case EventDraft(:final label):
        lines.add('    : ${_event(label)}');
    }
    before = row;
  }
  return lines.join('\n');
}

/// What a period may not start with: a statement's word.
final RegExp _keyword = RegExp(
  r'(?:timeline|title|section)\b|accTitle|accDescr',
  caseSensitive: false,
);

/// An event's text: a colon in it is one of a time (`10:30`) where no space
/// follows, and is left as it is.
String _event(String text) => text.isEmpty
    ? '#32;'
    : encodeDraftText(
        text,
        singleLine: true,
        sequence: true,
      ).replaceAll(RegExp(r':(?=\s|$)|^:'), '#58;');
