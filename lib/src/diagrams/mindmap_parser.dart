/// The parser behind a `mindmap` Mermaid fence (#530).
///
/// A mind map is a tree, and the tree is expressed by indentation: the first
/// line is the root, a deeper line is a child of the nearest shallower one.
/// It is turned into the flowchart model — the same nodes, the one drawing —
/// with branches left to right and no arrowheads, so a mind map and a
/// flowchart share their layout and their painter.
library;

import 'package:niman/src/diagrams/flow_model.dart';
import 'package:niman/src/diagrams/mermaid_error.dart';
import 'package:niman/src/diagrams/mermaid_lines.dart';

/// The columns a tab counts as when indentation is measured.
const int _tabColumns = 4;

/// Parses a mind map body (the fence's content, `mindmap` line included).
Flowchart parseMindmap(String source) => _MindmapParser(source).parse();

/// What one mind-map line says: what is before the brackets, which is not
/// drawn, the bracket that opens them, empty for a line with none, and the
/// text, its entities still written.
typedef MindmapNode = ({String name, String open, String label});

/// The outlines a node may be written with, by the brackets they are.
const List<(String, String, FlowNodeShape)> _outlines = [
  ('((', '))', FlowNodeShape.circle),
  ('))', '((', FlowNodeShape.circle),
  ('{{', '}}', FlowNodeShape.hexagon),
  ('[', ']', FlowNodeShape.rect),
  ('(', ')', FlowNodeShape.round),
  (')', '(', FlowNodeShape.round),
];

/// Reads a mind map's line [text], trimmed.
///
/// A line with no delimiters is its own label, in the rounded box Niman
/// draws a bare mind-map node in. The name before a delimiter is ignored in
/// the drawing: a mind map names its nodes by their text.
MindmapNode readMindmapNode(String text) {
  final at = text.indexOf(RegExp(r'[()\[{]'));
  if (at >= 0) {
    final body = text.substring(at);
    for (final (open, close, _) in _outlines) {
      if (body.length < open.length + close.length ||
          !body.startsWith(open) ||
          !body.endsWith(close)) {
        continue;
      }
      // Quotes keep brackets and `%%` in a label as text.
      final label = unquoteMermaid(
        body.substring(open.length, body.length - close.length).trim(),
      );
      return (name: text.substring(0, at), open: open, label: label);
    }
  }
  return (name: '', open: '', label: text);
}

/// Parses one mind map.
final class _MindmapParser {
  new(this.source);

  final String source;
  final List<FlowNode> _nodes = [];
  final List<FlowEdge> _edges = [];
  final List<String> _skipped = [];
  final List<({int indent, String id})> _open = [];
  var _declared = 0;

  /// Runs the parse and returns the tree as a left-to-right chart.
  Flowchart parse() {
    final lines = source.split('\n');
    var sawHeader = false;
    for (var index = mermaidBodyStart(lines); index < lines.length; index++) {
      final raw = stripMermaidComment(lines[index]);
      if (raw.trim().isEmpty) continue;
      if (!sawHeader) {
        if (_firstWord(raw) != 'mindmap') {
          throw MermaidParseException(index + 1, 'expected "mindmap"');
        }
        sawHeader = true;
        continue;
      }
      if (raw.trimLeft().startsWith('::')) {
        _skipped.add('mindmap n${_declared - 1} ${raw.trim()}');
        continue;
      }
      _line(raw, index + 1);
    }
    if (!sawHeader) {
      throw const MermaidParseException(1, 'expected "mindmap"');
    }
    if (_nodes.isEmpty) {
      throw const MermaidParseException(1, 'a mind map needs a root');
    }
    return Flowchart(
      direction: FlowDirection.leftRight,
      nodes: List.unmodifiable(_nodes),
      edges: List.unmodifiable(_edges),
      subgraphs: const [],
      skipped: List.unmodifiable(_skipped),
    );
  }

  void _line(String raw, int number) {
    final indent = _indentOf(raw);
    final text = raw.trim();
    final node = readMindmapNode(text);
    var shape = FlowNodeShape.round;
    for (final (open, _, outline) in _outlines) {
      if (open == node.open) shape = outline;
    }
    final id = 'n${_declared++}';
    _nodes.add(
      FlowNode(
        id: id,
        label: decodeMermaidEntities(node.label.isEmpty ? text : node.label),
        shape: shape,
      ),
    );
    // The root's own indentation is whatever the first line carries; every
    // later line no deeper than it is a second root, which a mind map has
    // not.
    final rootIndent = _open.isEmpty ? indent : _open.first.indent;
    while (_open.isNotEmpty && _open.last.indent >= indent) {
      _open.removeLast();
    }
    if (_open.isEmpty) {
      if (_nodes.length > 1 || indent > rootIndent) {
        throw MermaidParseException(number, 'only one root is allowed');
      }
    } else {
      _edges.add(FlowEdge(from: _open.last.id, to: id, end: FlowEdgeEnd.none));
    }
    _open.add((indent: indent, id: id));
  }

  static int _indentOf(String line) {
    var columns = 0;
    for (final rune in line.runes) {
      if (rune == 0x20) {
        columns++;
      } else if (rune == 0x09) {
        columns = (columns ~/ _tabColumns + 1) * _tabColumns;
      } else {
        break;
      }
    }
    return columns;
  }

  static String _firstWord(String line) {
    final match = RegExp('^[A-Za-z_][A-Za-z0-9_-]*')
        .firstMatch(line.trimLeft());
    return match?.group(0) ?? '';
  }
}
