/// What is written on a whiteboard, read and changed text by text: the cards,
/// the names of the groups and the labels of the arrows, and never the JSON
/// around them.
library;

import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_rewriting.dart';

/// The texts of the whiteboard [text] in the order of the file, its groups'
/// names and arrows' labels too unless [cardsOnly]; none when it is no JSON
/// Canvas.
List<String> whiteboardWritten(String text, {bool cardsOnly = false}) {
  final document = _parsed(text);
  return document == null
      ? const []
      : [
          for (final node in document.nodes) ?_ofNode(node, cardsOnly).$2,
          if (!cardsOnly)
            for (final edge in document.edges) ?edge.label,
        ];
}

/// The whiteboard [text] with each of its texts ([whiteboardWritten]) made
/// what [change] answers, null leaving it alone; with [once], no further than
/// the first that changes. Null when none does, or it is no JSON Canvas.
String? changeWhiteboardWritten(
  String text,
  String? Function(String written) change, {
  bool cardsOnly = false,
  bool once = false,
}) {
  final document = _parsed(text);
  if (document == null) return null;
  var changed = false;
  Map<String, Object?> fields((String, String?) written) {
    final (key, now) = written;
    if (now == null || (once && changed)) return const {};
    final next = change(now);
    if (next == null || next == now) return const {};
    changed = true;
    return {key: next};
  }

  final nodes = [
    for (final (i, node) in document.nodes.indexed)
      WhiteboardItem.kept(i, fields(_ofNode(node, cardsOnly))),
  ];
  final edges = cardsOnly
      ? null
      : [
          for (final (i, edge) in document.edges.indexed)
            WhiteboardItem.kept(i, fields(('label', edge.label))),
        ];
  return changed
      ? rewriteWhiteboard(document, nodes: nodes, edges: edges).text
      : null;
}

(String, String?) _ofNode(WhiteboardNode node, bool cardsOnly) => node.isText
    ? ('text', node.text)
    : ('label', node.isGroup && !cardsOnly ? node.label : null);

WhiteboardDocument? _parsed(String text) {
  try {
    return WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return null;
  }
}
