/// The whiteboard edits a surface makes by hand (#1610): moving and deleting
/// cards, each a byte-preserving text edit built on the whiteboard edits.
library;

import 'dart:ui' show Offset;

import 'package:niman/src/whiteboard/whiteboard_edits.dart';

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

/// Removes every card of [ids] from [text] and the arrows that touched them,
/// in one step.
String deleteWhiteboardNodes(String text, Set<String> ids) =>
    removeNodes(text, ids);
