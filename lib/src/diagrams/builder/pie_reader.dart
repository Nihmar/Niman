/// Reads the body of a `pie` fence into a [PieDraft] (#1415).
library;

import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';
import 'package:niman/src/diagrams/builder/slice_draft.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// The header: `pie`, then `showData` and a title if wanted; as the drawing
/// parser reads it.
final RegExp _header = RegExp(
  r'^pie(?:\s+(showData))?(?:\s+title\s+(.*))?$',
  caseSensitive: false,
);

/// A slice: a quoted label, a colon, a number.
final RegExp _slice = RegExp(r'^"([^"]*)"\s*:\s*(\S+)$');

/// Reads [lines], the first being the `pie` header.
///
/// Throws a [DraftUnsupported] for what a [PieDraft] does not hold: a
/// second title or `showData`, accessibility text, a slice that is not
/// above zero, a line that is not a slice.
PieDraft readPie(List<BodyLine> lines) {
  final header = _header.firstMatch(lines.first.text);
  if (header == null) {
    throw DraftUnsupported(
      lines.first.number,
      DraftIssue.unknownStatement,
      lines.first.text,
    );
  }
  var showData = header.group(1) != null;
  var title = header.group(2);
  var titled = title != null;
  final slices = <SliceDraft>[];
  for (final line in lines.skip(1)) {
    final lower = line.text.toLowerCase();
    if (lower == 'showdata') {
      if (showData) _twice(line);
      showData = true;
    } else if (lower == 'title' || lower.startsWith('title ')) {
      if (titled) _twice(line);
      titled = true;
      title = line.text.substring('title'.length);
    } else if (lower.startsWith('acctitle') || lower.startsWith('accdescr')) {
      throw DraftUnsupported(line.number, DraftIssue.metadata, line.text);
    } else {
      slices.add(_sliceOf(line));
    }
  }
  final text = title == null ? '' : decodeMermaidEntities(title.trim());
  return PieDraft(
    title: text.isEmpty ? null : text,
    showData: showData,
    slices: List.unmodifiable(slices),
  );
}

Never _twice(BodyLine line) => throw DraftUnsupported(
  line.number,
  DraftIssue.repeatedDefinition,
  line.text,
);

SliceDraft _sliceOf(BodyLine line) {
  final match = _slice.firstMatch(line.text);
  final value = match == null ? null : double.tryParse(match.group(2)!);
  if (match == null || value == null || !value.isFinite) {
    throw DraftUnsupported(line.number, DraftIssue.unknownStatement, line.text);
  }
  if (value <= 0) {
    throw DraftUnsupported(line.number, DraftIssue.value, line.text);
  }
  return SliceDraft(
    label: decodeMermaidEntities(match.group(1)!.trim()),
    value: value,
  );
}
