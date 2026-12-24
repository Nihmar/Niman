/// The text edits the surface asks of the model, in one place (#1610): each
/// takes the file's text and returns it changed, one step of undo.
library;

import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';

/// Sets the fields of each node of [fields], by its id; null removes one.
String setWhiteboardNodes(
  String text,
  Map<String, Map<String, Object?>> fields,
) => fields.entries.fold(
  text,
  (text, entry) => setNodeFields(text, entry.key, entry.value),
);

/// Puts the node [id] on top of the others, or under them.
///
/// JSON Canvas paints the last node on top. Which end of the file
/// [orderNode] calls the front is the model's to say, so the result is looked
/// at rather than trusted.
String stackWhiteboardNode(String text, String id, {required bool top}) {
  for (final front in [top, !top]) {
    final next = orderNode(text, id, front: front);
    final nodes = WhiteboardDocument.parse(next).nodes;
    if ((top ? nodes.last : nodes.first).id == id) return next;
  }
  return text;
}
