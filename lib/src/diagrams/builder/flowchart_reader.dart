/// Reads the body of a `flowchart` or `graph` fence into a
/// [FlowchartDraft] (#1415).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_edge_reader.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/flow_cursor.dart';
import 'package:niman/src/diagrams/flow_edge_scanner.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// The header: `flowchart` or `graph`, and a direction.
final RegExp _header = RegExp(r'^(?:flowchart|graph)(?:\s+(TD|TB|LR|RL|BT))?$');

/// The keywords the drawing parser takes for a directive when an argument
/// follows.
const Map<String, DraftIssue> _directives = {
  'classDef': DraftIssue.styling,
  'class': DraftIssue.styling,
  'style': DraftIssue.styling,
  'linkStyle': DraftIssue.styling,
  'click': DraftIssue.interaction,
};

/// Reads [lines], the first being the `flowchart` or `graph` header.
///
/// A line is a step (`A`, `A[Text]`), or steps joined by edges
/// (`A[Text] --> B{Ok?}`, `A --> B --> C`); a step is defined once and
/// may be named bare before or after. Throws a [DraftUnsupported] for what
/// a [FlowchartDraft] does not hold: subgraphs, styles, `&`, shapes and
/// edges it does not offer, a step defined twice, several statements on a
/// line (a `;` at the very end is only a terminator).
FlowchartDraft readFlowchart(List<BodyLine> lines) {
  final header = _header.firstMatch(_unterminated(lines.first.text));
  if (header == null) {
    throw DraftUnsupported(
      lines.first.number,
      DraftIssue.unknownStatement,
      lines.first.text,
    );
  }
  final reader = _FlowchartReader();
  for (final line in lines.skip(1)) {
    reader.line(line.number, _unterminated(line.text));
  }
  return FlowchartDraft(
    direction: switch (header.group(1)) {
      'LR' => FlowchartDirection.right,
      'RL' => FlowchartDirection.left,
      'BT' => FlowchartDirection.up,
      _ => FlowchartDirection.down,
    },
    steps: reader.steps,
    arrows: List.unmodifiable(reader.arrows),
  );
}

/// [text] without a `;` that ends it.
String _unterminated(String text) =>
    text.endsWith(';') ? text.substring(0, text.length - 1).trimRight() : text;

final class _FlowchartReader {
  /// The steps in the order they were first named.
  final Map<String, StepDraft> _steps = {};

  /// The ids defined with a shape.
  final Set<String> _defined = {};
  final List<ArrowDraft> arrows = [];

  List<StepDraft> get steps => List.unmodifiable(_steps.values);

  void line(int number, String text) {
    _refuseKeywords(number, text);
    final cursor = FlowCursor(text);
    try {
      var from = _step(cursor, number);
      while (true) {
        cursor.skipSpaces();
        if (cursor.atEnd) return;
        if (cursor.peek == '&') {
          throw DraftUnsupported(number, DraftIssue.multiTarget, text);
        }
        from = _edge(cursor, number, text, from);
      }
    } on MermaidParseException catch (e) {
      throw DraftUnsupported(e.line, DraftIssue.syntaxError, e.message);
    }
  }

  /// Reads an edge and the step after it, and returns that step's id.
  String _edge(FlowCursor cursor, int number, String text, String from) {
    final start = cursor.position;
    final scan = scanFlowEdge(cursor.source, start, number);
    if (scan == null) {
      throw DraftUnsupported(
        number,
        cursor.peek == ';'
            ? DraftIssue.statements
            : DraftIssue.unknownStatement,
        text,
      );
    }
    final meaning = edgeMeaning(scan, cursor.source.substring(start, scan.end));
    if (meaning == null) {
      throw DraftUnsupported(number, DraftIssue.edge, text);
    }
    cursor
      ..position = scan.end
      ..skipSpaces();
    final label = cursor.readPipeLabel() ?? scan.label;
    final to = _step(cursor, number);
    arrows.add(
      ArrowDraft(
        from: from,
        to: to,
        label: label == null ? null : _text(label),
        line: meaning.line,
        ends: meaning.ends,
      ),
    );
    return to;
  }

  /// Reads a step at [cursor]: an id and, if written, its shape and label.
  String _step(FlowCursor cursor, int number) {
    cursor.skipSpaces();
    final id = cursor.readId();
    if (id.isEmpty) {
      throw DraftUnsupported(
        number,
        cursor.peek == ';'
            ? DraftIssue.statements
            : DraftIssue.unknownStatement,
        cursor.rest,
      );
    }
    if (!isFlowchartId(id)) {
      throw DraftUnsupported(number, DraftIssue.identifier, id);
    }
    final open = cursor.peek;
    final defined = open == '[' || open == '(' || open == '{' || open == '>';
    final shaped = defined ? cursor.readShape(number) : null;
    if (cursor.readClass() != null) {
      throw DraftUnsupported(number, DraftIssue.styling, cursor.source);
    }
    if (shaped == null) {
      _steps.putIfAbsent(id, () => StepDraft(id: id, label: id));
      return id;
    }
    final shape = switch (shaped.shape) {
      FlowNodeShape.rect => StepShape.box,
      FlowNodeShape.round => StepShape.rounded,
      FlowNodeShape.stadium => StepShape.pill,
      FlowNodeShape.diamond => StepShape.choice,
      FlowNodeShape.circle => StepShape.circle,
      _ => throw DraftUnsupported(number, DraftIssue.shape, cursor.source),
    };
    if (!_defined.add(id)) {
      throw DraftUnsupported(
        number,
        DraftIssue.repeatedDefinition,
        cursor.source,
      );
    }
    _steps[id] = StepDraft(
      id: id,
      label: shaped.label.isEmpty ? id : shaped.label,
      shape: shape,
    );
    return id;
  }

  /// The words that open a statement that is not a step or an edge.
  void _refuseKeywords(int number, String text) {
    final word = mermaidFirstWord(text);
    if (word.toLowerCase() == 'subgraph' || text == 'end') {
      throw DraftUnsupported(number, DraftIssue.subgraph, text);
    }
    if (word.toLowerCase() == 'direction') {
      throw DraftUnsupported(number, DraftIssue.subgraph, text);
    }
    final issue = _directives[word];
    if (issue == null) return;
    final rest = text.substring(word.length);
    final argument = rest.trimLeft();
    final directive =
        rest.isNotEmpty &&
        (rest[0] == ' ' || rest[0] == '\t') &&
        argument.isNotEmpty &&
        !'-=.&[({>:'.contains(argument[0]);
    if (directive) throw DraftUnsupported(number, issue, text);
  }

  static String _text(String label) =>
      decodeMermaidEntities(unquoteMermaid(label));
}
