/// What a gesture on the whiteboard shows before it is let go (#1610): cards
/// away from their place, one at another size, an arrow being drawn. The file
/// is written once, at the end.
library;

import 'dart:ui' show Offset, Rect;

import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// An arrow being drawn from a card's side to a pointer, over a card or not.
typedef WhiteboardPull = ({
  String from,
  WhiteboardSide side,
  Offset to,
  String? target,
});

/// The cards as the gesture under way has them.
final class WhiteboardPreview extends ChangeNotifier {
  Set<String> _moving = const {};
  Offset _by = Offset.zero;
  String? _resizing;
  Rect _box = Rect.zero;
  WhiteboardPull? _pull;

  /// The cards being moved.
  Set<String> get moving => _moving;

  /// How far they are from their place.
  Offset get by => _by;

  /// The card being resized, or null.
  String? get resizing => _resizing;

  /// The arrow being drawn, or null.
  WhiteboardPull? get pull => _pull;

  /// Whether a gesture is changing something.
  bool get busy => _moving.isNotEmpty || _resizing != null || _pull != null;

  /// Whether [id] is not where the file has it.
  bool touches(String id) => _resizing == id || _moving.contains(id);

  /// The box of [node] as it is shown now.
  Rect rectOf(WhiteboardNode node) {
    if (_resizing == node.id) return _box;
    final box = whiteboardRectOf(node);
    return _moving.contains(node.id) ? box.shift(_by) : box;
  }

  /// Shows [ids] moved [by].
  void move(Set<String> ids, Offset by) {
    if (setEquals(ids, _moving) && by == _by) return;
    _moving = ids;
    _by = by;
    notifyListeners();
  }

  /// Shows [id] in [box].
  void resize(String id, Rect box) {
    if (_resizing == id && _box == box) return;
    _resizing = id;
    _box = box;
    notifyListeners();
  }

  /// Shows an arrow being drawn.
  void draw(WhiteboardPull pull) {
    if (_pull == pull) return;
    _pull = pull;
    notifyListeners();
  }

  /// Shows the cards where the file has them.
  void clear() {
    if (!busy) return;
    _moving = const {};
    _by = Offset.zero;
    _resizing = null;
    _pull = null;
    notifyListeners();
  }
}
