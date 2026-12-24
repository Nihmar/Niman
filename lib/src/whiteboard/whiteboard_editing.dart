/// The whiteboard edits a surface makes by hand (#1610): moving, resizing,
/// deleting and connecting cards, each a byte-preserving text edit built on
/// the whiteboard edits.
library;

import 'dart:ui' show Offset;

import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';

/// The next free id with [prefix] among [doc]'s nodes and edges.
String freshWhiteboardId(WhiteboardDocument doc, String prefix) {
  final taken = {
    for (final node in doc.nodes) node.id,
    for (final edge in doc.edges) edge.id,
  };
  var n = 1;
  while (taken.contains('$prefix-$n')) {
    n++;
  }
  return '$prefix-$n';
}

/// Moves each of [positions] (id -> new top-left) in [text]; unchanged cards
/// are left alone. Returns [text] itself when nothing moved.
String moveWhiteboardNodes(String text, Map<String, Offset> positions) {
  var result = text;
  final doc = WhiteboardDocument.parse(text);
  for (final entry in positions.entries) {
    final node = doc.node(entry.key);
    if (node == null) continue;
    if (node.x == entry.value.dx && node.y == entry.value.dy) continue;
    try {
      result = setNodeFields(result, entry.key, {
        'x': entry.value.dx,
        'y': entry.value.dy,
      });
    } on WhiteboardEditException {
      // A repeated or vanished card is left as it is.
    }
  }
  return result;
}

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

/// Removes every card of [ids] from [text] and the arrows that touched them.
String deleteWhiteboardNodes(String text, Set<String> ids) {
  var result = text;
  final doc = WhiteboardDocument.parse(text);
  for (final id in ids) {
    if (doc.node(id) == null) continue;
    try {
      result = removeNode(result, id);
    } on WhiteboardEditException {
      // Already gone.
    }
  }
  return result;
}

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
