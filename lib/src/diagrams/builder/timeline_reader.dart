/// Reads the body of a `timeline` fence into a [TimelineDraft] (#1585).
library;

import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/gantt_reader.dart';
import 'package:niman/src/diagrams/builder/sectioned_draft.dart';
import 'package:niman/src/diagrams/builder/timeline_draft.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/timeline_parser.dart';

/// Reads [lines], which start, past those kept, with the `timeline` header.
///
/// Throws a [DraftUnsupported] for what a [TimelineDraft] does not hold.
TimelineDraft readTimeline(List<BodyLine> lines) {
  final preamble = <String>[];
  final rows = <SectionedRow>[];
  String? title;
  var sawHeader = false;
  void events(Iterable<String> written) {
    for (final event in written) {
      if (event.trim().isEmpty) continue;
      rows.add(
        EventDraft(key: 'r${rows.length}', label: draftRowText(event.trim())),
      );
    }
  }

  for (final line in lines) {
    final key = 'r${rows.length}';
    final lower = line.text.toLowerCase();
    if (line.kept) {
      if (sawHeader) {
        rows.add(KeptRowDraft(key: key, line: line.text));
      } else {
        preamble.add(line.text);
      }
    } else if (!sawHeader) {
      if (lower != 'timeline') {
        throw DraftUnsupported(
          line.number,
          DraftIssue.unknownStatement,
          line.text,
        );
      }
      sawHeader = true;
    } else if (lower.startsWith('title ')) {
      if (title != null) {
        throw DraftUnsupported(
          line.number,
          DraftIssue.repeatedDefinition,
          line.text,
        );
      }
      title = decodeMermaidEntities(line.text.substring(6).trim());
    } else if (lower.startsWith('section ')) {
      rows.add(
        SectionRowDraft(
          key: key,
          name: draftRowText(line.text.substring(8).trim()),
        ),
      );
    } else if (lower.startsWith('acctitle') || lower.startsWith('accdescr')) {
      if (line.text.contains('{')) {
        throw DraftUnsupported(line.number, DraftIssue.metadata, line.text);
      }
      rows.add(KeptRowDraft(key: key, line: line.text));
    } else if (line.text.startsWith(':')) {
      events(line.text.substring(1).split(timelineSeparator));
    } else {
      final parts = line.text.split(timelineSeparator);
      rows.add(PeriodDraft(key: key, label: draftRowText(parts.first.trim())));
      events(parts.skip(1));
    }
  }
  return TimelineDraft(rows: rows, title: title, preamble: preamble);
}
