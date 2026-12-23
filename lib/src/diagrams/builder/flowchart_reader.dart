/// Reads the body of a `flowchart` or `graph` fence into a
/// [FlowchartDraft] (#1415, #1584).
library;

import 'package:niman/src/diagrams/builder/arrow_draft.dart';
import 'package:niman/src/diagrams/builder/draft_ids.dart';
import 'package:niman/src/diagrams/builder/draft_issue.dart';
import 'package:niman/src/diagrams/builder/draft_lines.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/diagrams/builder/flowchart_edge_reader.dart';
import 'package:niman/src/diagrams/builder/flowchart_look_reader.dart';
import 'package:niman/src/diagrams/builder/group_draft.dart';
import 'package:niman/src/diagrams/builder/step_draft.dart';
import 'package:niman/src/diagrams/flow_cursor.dart';
import 'package:niman/src/diagrams/flow_edge_scanner.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/flow_parser.dart';
import 'package:niman/src/diagrams/flow_statements.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// The header: `flowchart` or `graph`, and a direction.
final RegExp _header = RegExp(r'^(?:flowchart|graph)(?:\s+(TD|TB|LR|RL|BT))?$');

/// Reads [body], whose [lines] start, past those kept, with the `flowchart`
/// or `graph` header.
///
/// A step is defined once, or again just the same, and may be named bare
/// before or after; its group is the one the drawing parser puts it in. A
/// comment, a directive, a front matter, a `click` and a look of something
/// the chart does not have are kept as written after the statement they
/// follow.
///
/// Throws a [DraftUnsupported] for what a [FlowchartDraft] does not hold,
/// and a [MermaidParseException] for what the drawing parser refuses.
FlowchartDraft readFlowchart(String body, List<BodyLine> lines) {
  final reader = _FlowchartReader();
  for (final line in lines) {
    if (line.kept) {
      reader.keep(line.text);
    } else {
      for (final statement in flowStatements(line.text)) {
        reader.statement(line.number, statement);
      }
    }
  }
  return reader.finish(parseFlowchart(body));
}

/// A step, an arrow and a group as they are being read: the lines kept
/// after them are still coming.
final class _Step {
  new(this.id, this.number) : label = id;

  final String id;
  final int number;
  String label;
  StepShape shape = StepShape.box;
  String? className;
  bool defined = false;
  final List<String> kept = [];
}

final class _Arrow {
  new(this.draft);

  final ArrowDraft draft;
  final List<String> looks = [];
  final List<String> kept = [];
}

final class _Group {
  new(this.id, this.number, this.parent);

  final String id;
  final int number;
  final _Group? parent;
  FlowchartDirection? direction;
  late int closed;
  final List<String> kept = [];
  final List<String> keptAtEnd = [];
}

final class _FlowchartReader {
  FlowchartDirection? _direction;

  /// The steps in the order they were first named.
  final Map<String, _Step> _steps = {};
  final List<_Arrow> _arrows = [];
  final List<_Group> _groups = [];
  final List<_Group> _open = [];
  int _closed = 0;
  final FlowchartLookReader _looks = FlowchartLookReader();
  final List<String> _preamble = [];
  final List<String> _kept = [];

  /// The first `click` on each step that was not there yet, which another
  /// Mermaid does nothing with.
  final Map<String, (int, String)> _early = {};

  /// Where a line kept now goes: after the statement read last.
  late List<String> _last = _preamble;

  void keep(String line) => _last.add(line);

  void statement(int number, String text) {
    if (_direction == null) return _headerLine(number, text);
    final word = mermaidFirstWord(text).toLowerCase();
    if (word == 'subgraph') return _openGroup(number, text);
    if (text == 'end') return _closeGroup(number);
    if (word == 'direction') return _groupDirection(number, text);
    if (flowDirective(text) case final directive?) {
      return _directive(number, text, directive.keyword, directive.rest);
    }
    _chain(number, text);
  }

  void _headerLine(int number, String text) {
    final header = _header.firstMatch(text);
    if (header == null) {
      throw DraftUnsupported(number, DraftIssue.unknownStatement, text);
    }
    _direction = FlowchartDirection.of(header.group(1) ?? 'TD');
    _last = _kept;
  }

  // -- groups ------------------------------------------------------------

  void _openGroup(int number, String text) {
    final group = _Group(
      readFlowSubgraph(text, number).id,
      number,
      _open.lastOrNull,
    );
    _groups.add(group);
    _open.add(group);
    _last = group.kept;
  }

  void _closeGroup(int number) {
    if (_open.isEmpty) {
      throw MermaidParseException(number, 'unexpected "end"');
    }
    final group = _open.removeLast()..closed = _closed++;
    _last = group.keptAtEnd;
  }

  void _groupDirection(int number, String text) {
    // Outside a subgraph it says what the header already does, or not.
    if (_open.isEmpty) {
      throw DraftUnsupported(number, DraftIssue.subgraph, text);
    }
    final word = mermaidFirstWord(text.substring('direction'.length).trim());
    final direction = FlowchartDirection.of(word);
    if (direction == null) {
      throw MermaidParseException(number, 'unknown direction');
    }
    _open.last.direction = direction;
    _last = _open.last.kept;
  }

  // -- looks -------------------------------------------------------------

  void _directive(int number, String text, String keyword, String rest) {
    if (keyword == 'click') {
      for (final id in flowClickIds(text)) {
        if (_steps.containsKey(id)) continue;
        _early.putIfAbsent(id, () => (number, text));
      }
      return keep(text);
    }
    if (keyword != 'linkStyle') {
      _last = _looks.read(
        number,
        keyword,
        rest,
        leading: _steps.isEmpty && _groups.isEmpty,
        after: _last,
      );
      return;
    }
    final style = readFlowLinkStyle(text);
    if (style == null || style.edges.any((i) => i >= _arrows.length)) {
      throw DraftUnsupported(number, DraftIssue.styling, text);
    }
    // Every arrow's look names none by its place.
    if (style.edges.isEmpty) return keep(text);
    for (final index in style.edges) {
      _arrows[index].looks.add(style.look);
    }
    _last = _arrows[style.edges.last].kept;
  }

  // -- steps and arrows --------------------------------------------------

  void _chain(int number, String text) {
    final cursor = FlowCursor(text);
    var from = _several(cursor, number);
    while (true) {
      cursor.skipSpaces();
      if (cursor.atEnd) return;
      final start = cursor.position;
      final scan = scanFlowEdge(cursor.source, start, number);
      if (scan == null) {
        throw DraftUnsupported(number, DraftIssue.unknownStatement, text);
      }
      final meaning = edgeMeaning(
        scan,
        cursor.source.substring(start, scan.end),
      );
      if (meaning == null) {
        throw DraftUnsupported(number, DraftIssue.edge, text);
      }
      cursor
        ..position = scan.end
        ..skipSpaces();
      final label = cursor.readPipeLabel() ?? scan.label;
      final to = _several(cursor, number);
      for (final source in from) {
        for (final target in to) {
          final arrow = _Arrow(
            ArrowDraft(
              from: source,
              to: target,
              label: label == null
                  ? null
                  : decodeMermaidEntities(unquoteMermaid(label)),
              line: meaning.line,
              ends: meaning.ends,
            ),
          );
          _arrows.add(arrow);
          _last = arrow.kept;
        }
      }
      from = to;
    }
  }

  /// The steps at [cursor], `A & B`, by their ids.
  List<String> _several(FlowCursor cursor, int number) {
    final ids = <String>[];
    while (true) {
      ids.add(_step(cursor, number));
      cursor.skipSpaces();
      if (cursor.peek != '&') return ids;
      cursor.position++;
    }
  }

  /// Reads a step at [cursor]: an id and, if written, its shape, its label
  /// and its class.
  String _step(FlowCursor cursor, int number) {
    cursor.skipSpaces();
    final id = cursor.readId();
    if (id.isEmpty) {
      throw DraftUnsupported(number, DraftIssue.unknownStatement, cursor.rest);
    }
    if (!isFlowchartId(id)) {
      throw DraftUnsupported(number, DraftIssue.identifier, id);
    }
    final step = _steps.putIfAbsent(id, () => _Step(id, number));
    _last = step.kept;
    final open = cursor.peek;
    if (open == '[' || open == '(' || open == '{' || open == '>') {
      final shaped = cursor.readShape(number);
      final label = shaped.label.isEmpty ? id : shaped.label;
      final shape = _shapeOf(shaped.shape);
      if (step.defined && (step.label != label || step.shape != shape)) {
        throw DraftUnsupported(
          number,
          DraftIssue.repeatedDefinition,
          cursor.source,
        );
      }
      step
        ..defined = true
        ..label = label
        ..shape = shape;
    }
    if (cursor.readClass() case final name? when name.isNotEmpty) {
      // After a `class` that names it, the order of the two is the look's.
      if (step.className == null && !_looks.usesFor(id)) {
        step.className = name;
      } else if (step.className != name || _looks.usesFor(id)) {
        _looks.use(id, name);
      }
    }
    return id;
  }

  static StepShape _shapeOf(FlowNodeShape shape) => switch (shape) {
    FlowNodeShape.rect => StepShape.box,
    FlowNodeShape.round => StepShape.rounded,
    FlowNodeShape.stadium => StepShape.pill,
    FlowNodeShape.diamond => StepShape.choice,
    FlowNodeShape.circle => StepShape.circle,
    FlowNodeShape.doubleCircle => StepShape.doubleCircle,
    FlowNodeShape.subroutine => StepShape.subroutine,
    FlowNodeShape.database => StepShape.database,
    FlowNodeShape.hexagon => StepShape.hexagon,
    FlowNodeShape.asymmetric => StepShape.flag,
    FlowNodeShape.parallelogram => StepShape.parallelogram,
    FlowNodeShape.parallelogramAlt => StepShape.parallelogramAlt,
    FlowNodeShape.trapezoid => StepShape.trapezoid,
    FlowNodeShape.trapezoidAlt => StepShape.trapezoidAlt,
    _ => throw StateError('no bracket draws $shape'),
  };

  // -- the draft ---------------------------------------------------------

  /// The draft of what was read, [chart] being the same as it is drawn.
  FlowchartDraft finish(Flowchart chart) {
    for (final MapEntry(key: id, value: (number, text)) in _early.entries) {
      // Written after its step it would be a link.
      if (_steps.containsKey(id)) {
        throw DraftUnsupported(number, DraftIssue.notEquivalent, text);
      }
    }
    final ids = <String>{};
    for (final group in _groups) {
      if (group.id.isNotEmpty && !ids.add(group.id)) {
        throw DraftUnsupported(group.number, DraftIssue.subgraph, group.id);
      }
      final step = _steps[group.id];
      if (step == null) continue;
      // A name both a box and a group have, or an empty group an arrow
      // names, which is drawn as a box: neither can be told from the other.
      if (step.defined || chart.nodes.any((node) => node.id == group.id)) {
        throw DraftUnsupported(group.number, DraftIssue.subgraph, group.id);
      }
      // It was the group all along.
      _steps.remove(group.id);
      _kept.addAll(step.kept);
      if (step.className case final name?) _looks.useFirst(group.id, name);
    }

    // The first subgraph to close that has a step is the one it is in.
    final byClosing = {for (final group in _groups) group.closed: group};
    final groupOf = <String, _Group>{};
    for (final (i, subgraph) in chart.subgraphs.indexed) {
      for (final id in subgraph.nodeIds) {
        groupOf.putIfAbsent(id, () => byClosing[i]!);
      }
    }

    final renamed = _renamed();
    final kept = [
      for (final step in _steps.values) ...step.kept,
      for (final arrow in _arrows) ...arrow.kept,
      for (final group in _groups) ...[...group.kept, ...group.keptAtEnd],
      ..._kept,
    ];
    for (final group in _groups) {
      if (group.id.isNotEmpty &&
          renamed[group] != group.id &&
          kept.any((line) => _names(line, group.id))) {
        throw DraftUnsupported(group.number, DraftIssue.identifier, group.id);
      }
    }
    final looks = _looks.finish(
      ids: {..._steps.keys, ...ids},
      renamed: {
        for (final group in _groups)
          if (group.id.isNotEmpty) group.id: renamed[group]!,
      },
    );
    return const FlowchartDraft().copyWith(
      direction: _direction,
      preamble: _preamble,
      kept: _kept,
      looks: looks,
      steps: [
        for (final step in _steps.values)
          StepDraft(
            id: step.id,
            label: step.label,
            shape: step.shape,
            group: renamed[groupOf[step.id]],
            className: step.className,
            kept: List.unmodifiable(step.kept),
          ),
      ],
      groups: [
        for (final group in _groups)
          GroupDraft(
            id: renamed[group]!,
            title: chart.subgraphs[group.closed].title,
            direction: group.direction,
            parent: renamed[group.parent],
            kept: List.unmodifiable(group.kept),
            keptAtEnd: List.unmodifiable(group.keptAtEnd),
          ),
      ],
      arrows: [
        for (final _Arrow(:draft, :looks, :kept) in _arrows)
          ArrowDraft(
            from: draft.from,
            to: draft.to,
            label: draft.label,
            line: draft.line,
            ends: draft.ends,
            looks: List.unmodifiable(looks),
            kept: List.unmodifiable(kept),
          ),
      ],
    );
  }

  /// Whether [line], one kept as written, is a `click` on [id].
  static bool _names(String line, String id) =>
      line.startsWith('click') && flowClickIds(line).contains(id);

  /// The id each group is written with: its own, or a new one where no
  /// arrow could name it — none, or words, or one with a dash.
  Map<_Group?, String> _renamed() {
    final taken = {
      ..._steps.keys,
      for (final group in _groups) group.id,
      ..._looks.named,
    };
    final renamed = <_Group?, String>{};
    for (final group in _groups) {
      final id = isFlowchartId(group.id) ? group.id : nextDraftId(taken);
      taken.add(id);
      renamed[group] = id;
    }
    return renamed;
  }
}
