/// The parser behind a `flowchart` (or `graph`) Mermaid fence (#530).
///
/// It is hand-written, so a syntax error is not a null: every failure is a
/// [MermaidParseException] naming the line and what was expected, which the
/// read view underlines and the live view can move the caret to.
///
/// The supported grammar is Mermaid's own where it matters for a note:
/// directions, the node shapes, subgraphs, the edge spellings and their
/// labels, and the look `style`, `classDef`, `class` and `:::` give a
/// node or a subgraph. Any other directive is skipped; an unsupported
/// shape or edge is reported, never silently mis-drawn.
library;

import 'package:niman/src/diagrams/flow_cursor.dart';
import 'package:niman/src/diagrams/flow_edge_scanner.dart';
import 'package:niman/src/diagrams/flow_looks.dart';
import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/flow_statements.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// Parses a flowchart body (the fence's content, header included).
Flowchart parseFlowchart(String source) => _FlowParser(source).parse();

/// Parses one flowchart source.
final class _FlowParser {
  new(this.source);

  /// The diagram body being parsed.
  final String source;
  final List<FlowNode> _nodes = [];
  final Map<String, FlowNode> _byId = {};
  final Map<String, int> _indexOf = {};
  final List<FlowEdge> _edges = [];
  final List<FlowSubgraph> _subgraphs = [];
  final List<_SubgraphBuild> _stack = [];

  /// The ids given to subgraphs so far, and the name each is written with.
  final Set<String> _subgraphIds = {};

  /// How many subgraphs have a name that more than one has.
  final Map<String, int> _sameName = {};
  final Map<String, String> _nameOf = {};
  int? _subgraphStartLine;

  /// The subgraph each node belongs to: the first to close that mentions
  /// it, as in Mermaid, where a subgraph drops the members an earlier one
  /// already holds.
  final Map<String, String> _owner = {};

  /// The subgraph each closed subgraph is written inside, or null.
  final Map<String, String?> _parentOf = {};

  /// The ids written with a shape (`A[Text]`), not only mentioned bare.
  final Set<String> _shaped = {};

  /// The looks `style`, `classDef`, `class` and `:::` give.
  final FlowLooks _looks = FlowLooks();

  /// The statements that draw nothing.
  final List<String> _skipped = [];
  final List<String> _unmet = [];

  /// Runs the parse and returns the chart.
  Flowchart parse() {
    final lines = source.split('\n');
    var index = mermaidBodyStart(lines);

    FlowDirection? direction;
    var sawHeader = false;
    for (; index < lines.length; index++) {
      for (final line in flowStatements(stripMermaidComment(lines[index]))) {
        if (!sawHeader) {
          final word = mermaidFirstWord(line);
          if (word == 'flowchart' || word == 'graph') {
            final rest = line.substring(word.length).trim();
            // No direction is top-down, as Mermaid draws it.
            final parsed = rest.isEmpty
                ? FlowDirection.topDown
                : FlowDirection.parse(mermaidFirstWord(rest));
            if (parsed == null) {
              throw MermaidParseException(
                index + 1,
                'unknown direction "$rest" (TD, TB, BT, LR or RL)',
              );
            }
            direction = parsed;
            sawHeader = true;
            continue;
          }
          throw MermaidParseException(
            index + 1,
            'expected "flowchart" or "graph"',
          );
        }
        _statement(line, index + 1);
      }
    }
    if (!sawHeader) {
      throw const MermaidParseException(1, 'expected "flowchart" or "graph"');
    }
    if (_stack.isNotEmpty) {
      throw MermaidParseException(_subgraphStartLine ?? 1, 'missing "end"');
    }
    // An id only ever mentioned bare that names a subgraph with nodes is
    // that subgraph, as in Mermaid (`A --> S`, `S1 --> S2`): its edges join
    // the box, and no node of that name is drawn. Mentioned before the
    // subgraph was written, it was taken for a node — one the layout then
    // pushed out of every box, which spread the chart thousands of pixels
    // wide.
    final boxes = {
      for (final subgraph in _subgraphs)
        if (subgraph.nodeIds.isNotEmpty) subgraph.id,
    };
    bool isBox(String id) => boxes.contains(id) && !_shaped.contains(id);
    return Flowchart(
      direction: direction ?? FlowDirection.topDown,
      nodes: List.unmodifiable([
        for (final node in _nodes)
          if (!isBox(node.id))
            if (_looks.node(node.id) case final style?)
              FlowNode(
                id: node.id,
                label: node.label,
                shape: node.shape,
                sections: node.sections,
                style: style,
              )
            else
              node,
      ]),
      edges: List.unmodifiable(_edges),
      subgraphs: List.unmodifiable([
        for (final subgraph in _subgraphs)
          FlowSubgraph(
            id: subgraph.id,
            title: subgraph.title,
            nodeIds: List.unmodifiable(
              subgraph.nodeIds.where((id) => !isBox(id)),
            ),
            direction: subgraph.direction,
            parent: subgraph.parent,
            style: _looks.subgraph(_nameOf[subgraph.id]!),
          ),
      ]),
      looks: _looks,
      skipped: List.unmodifiable(_skipped),
      unmet: List.unmodifiable(_unmet),
    );
  }

  // -- statements --------------------------------------------------------

  void _statement(String line, int number) {
    final word = mermaidFirstWord(line).toLowerCase();
    if (word == 'subgraph') {
      _openSubgraph(line, number);
      return;
    }
    if (line == 'end') {
      _closeSubgraph(number);
      return;
    }
    if (word == 'direction') {
      final dir = FlowDirection.parse(
        mermaidFirstWord(line.substring('direction'.length).trim()),
      );
      if (dir == null) {
        throw MermaidParseException(number, 'unknown direction');
      }
      if (_stack.isEmpty) {
        _skipped.add(line);
      } else {
        _stack.last.direction = dir;
      }
      return;
    }
    if (flowDirective(line) case final directive?) {
      switch (directive.keyword) {
        case 'style':
          _looks.style(directive.rest, number);
        case 'classDef':
          _looks.classDef(directive.rest, number);
        case 'class':
          _looks.assign(directive.rest, number);
        case _:
          _skipped.add(line);
          if (directive.keyword == 'click' &&
              !flowClickIds(line).every(_byId.containsKey)) {
            _unmet.add(line);
          }
      }
      return;
    }
    _chain(line, number);
  }

  void _openSubgraph(String line, int number) {
    final header = readFlowSubgraph(line, number);
    final name = header.id.isEmpty
        ? 'subgraph-${_subgraphs.length + 1}'
        : header.id;
    // A second subgraph of one name is another one: as the same, it could
    // be inside itself, and following parents would never end. No edge can
    // name what is added, so the name stays the first one's.
    var id = name;
    while (!_subgraphIds.add(id)) {
      final n = _sameName[name] = (_sameName[name] ?? 1) + 1;
      id = '$name#$n';
    }
    _subgraphStartLine ??= number;
    _stack.add(
      _SubgraphBuild(
        id: id,
        name: name,
        title: header.title.isEmpty ? name : header.title,
        parent: _stack.isEmpty ? null : _stack.last.id,
      ),
    );
  }

  void _closeSubgraph(int number) {
    if (_stack.isEmpty) {
      throw MermaidParseException(number, 'unexpected "end"');
    }
    final build = _stack.removeLast();
    _subgraphStartLine = _stack.isEmpty ? null : _subgraphStartLine;
    // A node an earlier subgraph holds stays there, unless that subgraph is
    // written inside this one: two boxes both drawn round it lay one over
    // the other.
    bool within(String subgraph) {
      for (String? s = subgraph; s != null; s = _parentOf[s]) {
        if (s == build.id) return true;
      }
      return false;
    }

    final nodeIds = [
      for (final id in build.nodeIds)
        if (_owner[id] == null || within(_owner[id]!)) id,
    ];
    for (final id in nodeIds) {
      _owner.putIfAbsent(id, () => build.id);
    }
    _parentOf[build.id] = build.parent;
    _nameOf[build.id] = build.name;
    _subgraphs.add(
      FlowSubgraph(
        id: build.id,
        title: build.title,
        nodeIds: List.unmodifiable(nodeIds),
        direction: build.direction,
        parent: build.parent,
      ),
    );
  }

  // -- nodes and edges ---------------------------------------------------

  void _chain(String s, int number) {
    final cursor = FlowCursor(s);
    var sources = _nodeList(cursor, number);
    while (true) {
      cursor.skipSpaces();
      if (cursor.atEnd) return;
      final scan = scanFlowEdge(cursor.source, cursor.position, number);
      if (scan == null) {
        throw MermaidParseException(
          number,
          'expected an edge or the end of the statement, found '
          '"${cursor.rest}"',
        );
      }
      cursor
        ..position = scan.end
        ..skipSpaces();
      var label = _unquoteOrNull(cursor.readPipeLabel() ?? scan.label);
      if (label != null && label.isEmpty) label = null;
      final targets = _nodeList(cursor, number);
      for (final from in sources) {
        for (final to in targets) {
          _edges.add(
            FlowEdge(
              from: from,
              to: to,
              label: label,
              style: scan.style,
              start: scan.start,
              end: scan.endCap,
            ),
          );
        }
      }
      sources = targets;
    }
  }

  List<String> _nodeList(FlowCursor cursor, int number) {
    final ids = <String>[];
    while (true) {
      ids.add(_nodeRef(cursor, number));
      cursor.skipSpaces();
      if (cursor.peek != '&') return ids;
      cursor.position++;
    }
  }

  String _nodeRef(FlowCursor cursor, int number) {
    cursor.skipSpaces();
    final id = cursor.readId();
    if (id.isEmpty) {
      throw MermaidParseException(
        number,
        'expected a node id, found "${cursor.rest}"',
      );
    }
    final open = cursor.peek;
    if (open == '[' || open == '(' || open == '{' || open == '>') {
      final shaped = cursor.readShape(number);
      _readClass(cursor, id);
      _shaped.add(id);
      return _declare(id, shaped.shape, shaped.label);
    }
    _readClass(cursor, id);
    // A bare mention names a node; it does not redraw one already given a
    // shape and a label (`B{Decide}` then `B --> C`).
    if (_byId.containsKey(id)) return _mention(id);
    return _declare(id, FlowNodeShape.rect, null);
  }

  /// Gives [id] the class of a `:::class` at [cursor], if one is there.
  void _readClass(FlowCursor cursor, String id) {
    final name = cursor.readClass();
    if (name != null) _looks.add(id, name);
  }

  /// Puts [id] in every subgraph open around the statement naming it: a
  /// node belongs to the subgraph it is mentioned in, as in Mermaid, not
  /// only to the one around its first mention.
  String _mention(String id) {
    for (final build in _stack) {
      if (build.members.add(id)) build.nodeIds.add(id);
    }
    return id;
  }

  /// Declares node [id], or redraws it with the [shape] and [label] a later
  /// statement wrote for it.
  String _declare(String id, FlowNodeShape shape, String? label) {
    final at = _indexOf[id];
    final text = (label == null || label.isEmpty) ? id : label;
    final node = FlowNode(id: id, label: text, shape: shape);
    _byId[id] = node;
    if (at == null) {
      _indexOf[id] = _nodes.length;
      _nodes.add(node);
    } else {
      _nodes[at] = node;
    }
    return _mention(id);
  }

  // -- small helpers -----------------------------------------------------

  static String? _unquoteOrNull(String? text) =>
      text == null ? null : decodeMermaidEntities(unquoteMermaid(text));
}

/// The mutable state of one open `subgraph`.
final class _SubgraphBuild {
  new({required this.id, required this.name, required this.title, this.parent});

  /// What tells it from every other, and [name] as it is written.
  final String id;
  final String name;
  final String title;
  final String? parent;
  final List<String> nodeIds = [];
  final Set<String> members = {};
  FlowDirection? direction;
}
