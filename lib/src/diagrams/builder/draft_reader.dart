/// Reads the body of a ```` ```mermaid ```` fence into a draft (#1415).
library;

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_reader.dart';
import 'package:niman/src/diagrams/builder/pie_reader.dart';
import 'package:niman/src/diagrams/builder/sequence_reader.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';

/// Reads [body], the content of a `mermaid` fence with its header line
/// first, into the draft of its kind.
///
/// The result is a [DraftOk] only when the draft says everything the body
/// says: written with `writeDraft`, it draws the same diagram. Anything the
/// builder cannot hold — a comment, a style, a subgraph, a block, a step in
/// a shape it does not offer, a line the drawing parser itself refuses —
/// is a [DraftUnsupported] naming the first such line, and nothing is
/// dropped or altered to make it fit.
///
/// It accepts what `writeDraft` writes and the hand-written equivalents:
/// blank lines, any indentation, `graph` for `flowchart`, edges with no
/// spaces, steps defined where an edge first names them, a step named
/// without a definition (its label is its id), `participant A as Alice`,
/// participants a message introduces, `pie title Pets`.
DraftRead readDraft(String body) {
  final DiagramDraft draft;
  try {
    final lines = withoutKeptLines(readBodyLines(body));
    if (lines.isEmpty) {
      return const DraftUnsupported(1, DraftIssue.wrongKind);
    }
    draft = switch (mermaidFirstWord(lines.first.text).toLowerCase()) {
      'flowchart' || 'graph' => readFlowchart(lines),
      'sequencediagram' => readSequence(lines),
      'pie' => readPie(lines),
      _ => throw DraftUnsupported(
        lines.first.number,
        DraftIssue.wrongKind,
        lines.first.text,
      ),
    };
  } on DraftUnsupported catch (e) {
    return _earlier(e, body);
  }
  return _checked(draft, body);
}

/// [reading], or the drawing parser's own error when that is on an earlier
/// line, or on the line the builder only knows it cannot read.
DraftUnsupported _earlier(DraftUnsupported reading, String body) {
  final error = _engineError(body);
  final sameLine =
      error?.line == reading.line &&
      reading.issue == DraftIssue.unknownStatement;
  if (error != null && (error.line < reading.line || sameLine)) {
    return DraftUnsupported(error.line, DraftIssue.syntaxError, error.message);
  }
  return reading;
}

MermaidParseException? _engineError(String body) {
  try {
    parseMermaid(body);
    return null;
  } on MermaidParseException catch (e) {
    return e;
  }
}

/// [draft] when the drawing parser reads it as it reads [body].
DraftRead _checked(DiagramDraft draft, String body) {
  final error = _engineError(body);
  if (error != null) {
    return DraftUnsupported(error.line, DraftIssue.syntaxError, error.message);
  }
  final written = _engineError(writeDraft(draft));
  if (written != null ||
      diagramSignature(parseMermaid(writeDraft(draft))) !=
          diagramSignature(parseMermaid(body))) {
    return const DraftUnsupported(1, DraftIssue.notEquivalent);
  }
  return DraftOk(draft);
}
