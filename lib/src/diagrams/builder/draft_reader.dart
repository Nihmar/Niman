/// Reads the body of a ```` ```mermaid ```` fence into a draft (#1415).
library;

import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_signature.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_reader.dart';
import 'package:niman/src/diagrams/builder/gantt_reader.dart';
import 'package:niman/src/diagrams/builder/mindmap_reader.dart';
import 'package:niman/src/diagrams/builder/pie_reader.dart';
import 'package:niman/src/diagrams/builder/sequence_reader.dart';
import 'package:niman/src/diagrams/builder/state_reader.dart';
import 'package:niman/src/diagrams/builder/timeline_reader.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';
import 'package:niman/src/diagrams/mermaid_parser.dart';

/// A line break written as an entity: a character of the text it is in, and
/// a break of the line as soon as the text is typed over.
final RegExp _breakEntity = RegExp(
  '[&#](?:#?0*1[03]|#x0*[ad]);',
  caseSensitive: false,
);

/// Reads [body], the content of a `mermaid` fence with its header line
/// first, into the draft of its kind.
///
/// The result is a [DraftOk] only when the draft says everything the body
/// says: written with `writeDraft`, it draws the same diagram, and the
/// comments and links in it are still there. Anything the builder cannot
/// hold — a longer link, a participant created on the way, a line the
/// drawing parser itself refuses — is a [DraftUnsupported] naming the first
/// such line, and nothing is dropped or altered to make it fit.
///
/// It accepts what `writeDraft` writes and the hand-written equivalents:
/// blank lines, any indentation, `graph` for `flowchart`, edges with no
/// spaces, steps defined where an edge first names them, a step named
/// without a definition (its label is its id), `participant A as Alice`,
/// participants a message introduces, `pie title Pets`.
DraftRead readDraft(String body) {
  final DiagramDraft draft;
  try {
    final lines = readBodyLines(body);
    for (final line in lines) {
      if (!line.kept && _breakEntity.hasMatch(line.text)) {
        throw DraftUnsupported(
          line.number,
          DraftIssue.notEquivalent,
          line.text,
        );
      }
    }
    final header = lines.where((line) => !line.kept).firstOrNull;
    if (header == null) {
      return const DraftUnsupported(1, DraftIssue.wrongKind);
    }
    draft = switch (mermaidFirstWord(header.text).toLowerCase()) {
      'flowchart' || 'graph' => readFlowchart(body, lines),
      'sequencediagram' => readSequence(lines),
      'pie' => readPie(withoutKeptLines(lines)),
      'mindmap' => readMindMap(body, lines),
      'gantt' => readGantt(lines),
      'statediagram' || 'statediagram-v2' => readStateDiagram(body, lines),
      'timeline' => readTimeline(lines),
      _ => throw DraftUnsupported(
        header.number,
        DraftIssue.wrongKind,
        header.text,
      ),
    };
  } on DraftUnsupported catch (e) {
    return _earlier(e, body);
  } on MermaidParseException catch (e) {
    return _earlier(
      DraftUnsupported(e.line, DraftIssue.syntaxError, e.message),
      body,
    );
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
  final text = writeDraft(draft);
  if (_engineError(text) != null ||
      bodySignature(text) != bodySignature(body)) {
    return const DraftUnsupported(1, DraftIssue.notEquivalent);
  }
  return DraftOk(draft);
}
