/// The whiteboard edits a surface makes by hand (#1610): moving, resizing,
/// deleting and connecting cards, each a byte-preserving text edit built on
/// the whiteboard edits.
library;

import 'dart:math';
import 'dart:ui' show Offset;

import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:niman/src/whiteboard/whiteboard_ids.dart';

/// A new id among [doc]'s nodes and edges, of 16 random hex digits. [kind]
/// is not part of it: a card can become another kind, and keeps its id.
String freshWhiteboardId(
  WhiteboardDocument doc,
  String kind, {
  Random? random,
}) => newWhiteboardId({
  for (final node in doc.nodes) node.id,
  for (final edge in doc.edges) edge.id,
}, random: random);

/// Changes many cards of [text] in one step: [changes] is the fields to
/// change by the card's id, null taking a field out ([setNodesFields]). A
/// card that is gone or repeated is left as it is, and [text] itself comes
/// back when nothing changes or when a change cannot be made.
String changeWhiteboardNodes(
  String text,
  Map<String, Map<String, Object?>> changes,
) {
  try {
    return setNodesFields(text, changes);
  } on WhiteboardEditException {
    return text;
  }
}

/// Moves each of [positions] (id -> new top-left) in [text], in one step;
/// unchanged cards are left alone. Returns [text] itself when nothing moved.
String moveWhiteboardNodes(String text, Map<String, Offset> positions) =>
    changeWhiteboardNodes(text, {
      for (final MapEntry(key: id, value: at) in positions.entries)
        id: {'x': at.dx, 'y': at.dy},
    });

/// The corner of a card being resized.
enum WhiteboardCorner {
  /// The top left corner.
  topLeft,

  /// The top right corner.
  topRight,

  /// The bottom left corner.
  bottomLeft,

  /// The bottom right corner.
  bottomRight,
}

/// Resizes the card [id] by dragging [corner] by [delta] whiteboard units;
/// keeps at least [minimum] on each side.
String resizeWhiteboardNode(
  String text,
  String id,
  WhiteboardCorner corner,
  Offset delta, {
  double minimum = 40,
}) {
  final doc = WhiteboardDocument.parse(text);
  final node = doc.node(id);
  if (node == null) return text;
  var x = node.x;
  var y = node.y;
  var width = node.width;
  var height = node.height;
  switch (corner) {
    case WhiteboardCorner.topLeft:
      final dx = delta.dx < width - minimum ? delta.dx : width - minimum;
      final dy = delta.dy < height - minimum ? delta.dy : height - minimum;
      x += dx;
      y += dy;
      width -= dx;
      height -= dy;
    case WhiteboardCorner.topRight:
      final dy = delta.dy < height - minimum ? delta.dy : height - minimum;
      width += delta.dx.clamp(minimum - width, double.infinity);
      y += dy;
      height -= dy;
    case WhiteboardCorner.bottomLeft:
      final dx = delta.dx < width - minimum ? delta.dx : width - minimum;
      x += dx;
      width -= dx;
      height += delta.dy.clamp(minimum - height, double.infinity);
    case WhiteboardCorner.bottomRight:
      width += delta.dx.clamp(minimum - width, double.infinity);
      height += delta.dy.clamp(minimum - height, double.infinity);
  }
  try {
    return setNodeFields(text, id, {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
    });
  } on WhiteboardEditException {
    return text;
  }
}

/// Removes every card of [ids] from [text] and the arrows that touched them,
/// in one step.
String deleteWhiteboardNodes(String text, Set<String> ids) =>
    removeNodes(text, ids);

/// Adds an arrow from [from] to [to] with a fresh id; [text] unchanged when
/// either card is missing.
String connectWhiteboardCards(String text, String from, String to) {
  final doc = WhiteboardDocument.parse(text);
  if (doc.node(from) == null || doc.node(to) == null || from == to) {
    return text;
  }
  final id = freshWhiteboardId(doc, 'edge');
  try {
    return addEdge(text, WhiteboardEdge(id: id, fromNode: from, toNode: to));
  } on WhiteboardEditException {
    return text;
  }
}

/// Brings the card [id] on top of the others, or under them; [text]
/// unchanged when it is already there or gone.
String orderWhiteboardNode(String text, String id, {required bool front}) {
  try {
    return orderNode(text, id, front: front);
  } on WhiteboardEditException {
    return text;
  }
}
