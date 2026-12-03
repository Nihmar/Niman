/// Writes a [PieDraft] as the body of a ```` ```mermaid ```` fence (#1415).
library;

import 'package:niman/src/diagrams/builder/draft_text.dart';
import 'package:niman/src/diagrams/builder/pie_draft.dart';

/// The body of a pie fence for [draft], header first, one statement a line,
/// indented two spaces, with no line ending after the last.
///
/// A slice is `"label" : value`; a label with no text is written empty.
/// Values are written as the shortest number that reads back as the same
/// double. A title that is empty is not written.
String writePie(PieDraft draft) {
  final lines = [if (draft.showData) 'pie showData' else 'pie'];
  final title = draft.effectiveTitle;
  if (title != null) {
    lines.add('  title ${encodeDraftText(title, singleLine: true)}');
  }
  for (final slice in draft.slices) {
    final label = encodeDraftText(slice.label, singleLine: true);
    lines.add('  "$label" : ${_number(slice.value)}');
  }
  return lines.join('\n');
}

String _number(double value) =>
    value == value.truncateToDouble() && value.abs() < 1e15
    ? value.toInt().toString()
    : value.toString();
