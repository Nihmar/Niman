/// The edits a whiteboard makes to a `.canvas` file (#1608): each a text in
/// and a text out, changing only the spans it touches.
///
/// Every other byte of the file stays — order, spacing, line endings, the
/// byte order mark and unknown fields and node types included. An edit that
/// changes nothing returns the same [String]. A node or edge that is not
/// there, or that is repeated, throws [WhiteboardEditException]; the edits of
/// many cards at once leave it out instead.
///
/// Each edit is one change of the file, applied whole or not at all: several
/// fields, or several cards, need one call and not one each.
library;

import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_rewriting.dart';

export 'package:niman/src/whiteboard/whiteboard_rewriting.dart'
    show WhiteboardEditException;

/// Adds [node] to the whiteboard [text], on top of the others, keeping every
/// other byte.
String addNode(String text, WhiteboardNode node) =>
    addItems(text, nodes: [node]);

/// Adds [edge] to the whiteboard [text], keeping every other byte.
String addEdge(String text, WhiteboardEdge edge) =>
    addItems(text, edges: [edge]);

/// Adds [nodes], in their order on top of the others, and [edges] to the
/// whiteboard [text] in one step, keeping every other byte.
String addItems(
  String text, {
  List<WhiteboardNode> nodes = const [],
  List<WhiteboardEdge> edges = const [],
}) {
  if (nodes.isEmpty && edges.isEmpty) return text;
  final document = _read(text);
  for (final node in nodes) {
    _requireFree(document, node.id);
  }
  for (final edge in edges) {
    _requireFree(document, edge.id);
  }
  return rewriteWhiteboard(
    document,
    nodes: [
      ..._kept(document.nodes.length),
      for (final node in nodes) WhiteboardItem.added(node.toJson()),
    ],
    edges: [
      ..._kept(document.edges.length),
      for (final edge in edges) WhiteboardItem.added(edge.toJson()),
    ],
  ).text;
}

/// Changes the fields of the node with [id] in [text], all in one step.
///
/// A value that is null takes an optional field out; the fields a card must
/// have (`id`, `type`, `x`, `y`, `width`, `height`, and the one its type asks
/// for) cannot be missing from what comes out. A field the node did not have
/// is added at the end of its object; a field it had has only its value
/// replaced. Unknown fields can be changed too.
String setNodeFields(String text, String id, Map<String, Object?> fields) {
  final document = _read(text);
  final at = _nodeAt(document, id);
  return rewriteWhiteboard(
    document,
    nodes: _changed(document.nodes.length, {at: fields}),
  ).text;
}

/// Changes the fields of many nodes of [text] in one step: [changes] is the
/// fields to change ([setNodeFields]) by the node's id. A node that is not
/// there, or whose id is repeated, is left as it is.
String setNodesFields(String text, Map<String, Map<String, Object?>> changes) {
  final document = _read(text);
  final byPlace = <int, Map<String, Object?>>{
    for (final MapEntry(key: id, value: fields) in changes.entries)
      if (_single(document, id)) document.nodeIndex(id)!: fields,
  };
  if (byPlace.isEmpty) return text;
  return rewriteWhiteboard(
    document,
    nodes: _changed(document.nodes.length, byPlace),
  ).text;
}

/// Changes the fields of the edge with [id] in [text], as [setNodeFields]
/// changes a node's.
String setEdgeFields(String text, String id, Map<String, Object?> fields) {
  final document = _read(text);
  final at = _edgeAt(document, id);
  return rewriteWhiteboard(
    document,
    edges: _changed(document.edges.length, {at: fields}),
  ).text;
}

/// Moves the node [id] to [x], [y], in whole numbers.
String moveNode(
  String text,
  String id, {
  required double x,
  required double y,
}) => setNodeFields(text, id, {'x': x, 'y': y});

/// Resizes the node [id] to [width] by [height], in whole numbers.
String resizeNode(
  String text,
  String id, {
  required double width,
  required double height,
}) => setNodeFields(text, id, {'width': width, 'height': height});

/// Takes the node [id] out of [text], and every arrow that touched it.
String removeNode(String text, String id) {
  final document = _read(text);
  _nodeAt(document, id);
  return _without(document, {id});
}

/// Takes the nodes [ids] out of [text] in one step, and every arrow that
/// touched them. A node that is not there, or whose id is repeated, is left
/// as it is.
String removeNodes(String text, Iterable<String> ids) {
  final document = _read(text);
  final gone = {
    for (final id in ids)
      if (_single(document, id)) id,
  };
  return gone.isEmpty ? text : _without(document, gone);
}

String _without(WhiteboardDocument document, Set<String> gone) =>
    rewriteWhiteboard(
      document,
      nodes: [
        for (final (at, node) in document.nodes.indexed)
          if (!gone.contains(node.id)) WhiteboardItem.kept(at),
      ],
      // The arrows to a node that is gone would point at nothing.
      edges: [
        for (final (at, edge) in document.edges.indexed)
          if (!gone.contains(edge.fromNode) && !gone.contains(edge.toNode))
            WhiteboardItem.kept(at),
      ],
    ).text;

/// Takes the arrow [id] out of [text].
String removeEdge(String text, String id) {
  final document = _read(text);
  final gone = _edgeAt(document, id);
  return rewriteWhiteboard(
    document,
    edges: [
      for (var at = 0; at < document.edges.length; at++)
        if (at != gone) WhiteboardItem.kept(at),
    ],
  ).text;
}

/// Brings the node [id] to the front (on top) of [text], or sends it to the
/// back when [front] is false. The nodes of a file go from the one at the
/// back to the one on top (JSON Canvas 1.0), so the front is the last place.
String orderNode(String text, String id, {bool front = true}) {
  final document = _read(text);
  final at = _nodeAt(document, id);
  return rewriteWhiteboard(
    document,
    nodes: _ordered(document.nodes.length, {at}, front: front),
  ).text;
}

/// Brings the nodes [ids] of [text] to the front, or sends them to the back
/// when [front] is false, in one step and in the order they had among
/// themselves ([orderNode]). A node that is not there, or whose id is
/// repeated, is left where it is.
String orderNodes(String text, Iterable<String> ids, {bool front = true}) {
  final document = _read(text);
  final moved = {
    for (final id in ids)
      if (_single(document, id)) document.nodeIndex(id)!,
  };
  if (moved.isEmpty) return text;
  return rewriteWhiteboard(
    document,
    nodes: _ordered(document.nodes.length, moved, front: front),
  ).text;
}

/// Brings the arrow [id] to the front of [text], or sends it to the back
/// when [front] is false, as [orderNode] does a node.
String orderEdge(String text, String id, {bool front = true}) {
  final document = _read(text);
  final at = _edgeAt(document, id);
  return rewriteWhiteboard(
    document,
    edges: _ordered(document.edges.length, {at}, front: front),
  ).text;
}

/// The node in [text] with [id], or null; throws when the id is repeated.
WhiteboardNode? nodeOf(String text, String id) {
  final document = WhiteboardDocument.parse(text);
  _requireUnique(document, id);
  return document.node(id);
}

/// The edge in [text] with [id], or null; throws when the id is repeated.
WhiteboardEdge? edgeOf(String text, String id) {
  final document = WhiteboardDocument.parse(text);
  _requireUnique(document, id);
  return document.edge(id);
}

List<WhiteboardItem> _kept(int count) => [
  for (var at = 0; at < count; at++) WhiteboardItem.kept(at),
];

List<WhiteboardItem> _changed(
  int count,
  Map<int, Map<String, Object?>> changes,
) => [
  for (var at = 0; at < count; at++)
    WhiteboardItem.kept(at, changes[at] ?? const {}),
];

List<WhiteboardItem> _ordered(
  int count,
  Set<int> moved, {
  required bool front,
}) {
  final chosen = [
    for (var at = 0; at < count; at++)
      if (moved.contains(at)) WhiteboardItem.kept(at),
  ];
  return [
    if (!front) ...chosen,
    for (var at = 0; at < count; at++)
      if (!moved.contains(at)) WhiteboardItem.kept(at),
    if (front) ...chosen,
  ];
}

WhiteboardDocument _read(String text) {
  try {
    return WhiteboardDocument.parse(text);
  } on WhiteboardParseException catch (error) {
    throw WhiteboardEditException('the file is not a whiteboard: $error');
  }
}

int _nodeAt(WhiteboardDocument document, String id) {
  _requireUnique(document, id);
  return document.nodeIndex(id) ??
      (throw WhiteboardEditException('there is no node "$id"'));
}

int _edgeAt(WhiteboardDocument document, String id) {
  _requireUnique(document, id);
  return document.edgeIndex(id) ??
      (throw WhiteboardEditException('there is no edge "$id"'));
}

bool _single(WhiteboardDocument document, String id) =>
    document.nodeIndex(id) != null && !document.duplicateIds.contains(id);

void _requireFree(WhiteboardDocument document, String id) {
  if (document.nodeIndex(id) != null || document.edgeIndex(id) != null) {
    throw WhiteboardEditException('the id "$id" is already taken');
  }
}

void _requireUnique(WhiteboardDocument document, String id) {
  if (document.duplicateIds.contains(id)) {
    throw WhiteboardEditException('the id "$id" is repeated');
  }
}
