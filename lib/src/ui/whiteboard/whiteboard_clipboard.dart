/// Cards on the clipboard (#1610): JSON Canvas, as the file holds them, so
/// that they go from one whiteboard to another and to any app that reads it.
library;

import 'dart:convert';
import 'dart:ui' show Offset;

import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The cards [ids] of [scene] and the arrows between them, as JSON Canvas.
String whiteboardCardsText(WhiteboardScene scene, Set<String> ids) =>
    const JsonEncoder.withIndent('\t').convert({
      'nodes': [
        for (final node in scene.document.nodes)
          if (ids.contains(node.id)) _plain(node.toJson()),
      ],
      'edges': [
        for (final arrow in scene.arrows)
          if (ids.contains(arrow.from.id) && ids.contains(arrow.to.id))
            arrow.edge.toJson(),
      ],
    });

/// The cards [text] holds, or null when it is not JSON Canvas with some.
WhiteboardDocument? whiteboardCardsIn(String text) {
  final trimmed = text.trimLeft();
  if (!trimmed.startsWith('{') || !trimmed.contains('"nodes"')) return null;
  try {
    final cards = WhiteboardDocument.parse(text);
    return cards.nodes.isEmpty || cards.hasRepeatedIds ? null : cards;
  } on WhiteboardParseException {
    return null;
  }
}

/// [node] under another [id], moved [by].
WhiteboardNode whiteboardNodeAs(
  WhiteboardNode node, {
  required String id,
  Offset by = Offset.zero,
}) => WhiteboardNode(
  id: id,
  type: node.type,
  x: node.x + by.dx,
  y: node.y + by.dy,
  width: node.width,
  height: node.height,
  color: node.color,
  text: node.text,
  file: node.file,
  subpath: node.subpath,
  url: node.url,
  label: node.label,
  background: node.background,
  backgroundStyle: node.backgroundStyle,
  extra: node.extra,
);

/// [edge] under another [id], between other cards.
WhiteboardEdge whiteboardEdgeAs(
  WhiteboardEdge edge, {
  required String id,
  required String from,
  required String to,
}) => WhiteboardEdge(
  id: id,
  fromNode: from,
  toNode: to,
  fromSide: edge.fromSide,
  fromEnd: edge.fromEnd,
  toSide: edge.toSide,
  toEnd: edge.toEnd,
  color: edge.color,
  label: edge.label,
  extra: edge.extra,
);

/// [fields] with whole numbers written without a point, as Obsidian does.
Map<String, Object?> _plain(Map<String, Object?> fields) => {
  for (final MapEntry(:key, :value) in fields.entries)
    key: value is double && value == value.truncateToDouble()
        ? value.toInt()
        : value,
};
