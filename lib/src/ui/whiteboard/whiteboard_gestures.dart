/// The pointers on a whiteboard, as one machine (#1610, #1611): at any moment
/// they are doing one thing — nothing, pressing, panning, dragging, resizing,
/// connecting or pinching — and each state says what the next event makes of
/// it.
///
/// A finger moves the surface unless it began on a selected card, and two
/// fingers always zoom: the second one takes back whatever the first was
/// changing. Nothing is written before the pointer is let go.
library;

import 'dart:ui' show Rect;

import 'package:flutter/gestures.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_arrow_shape.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_grid.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_editing.dart'
    show WhiteboardCorner;

/// What a pointer came down on.
sealed class WhiteboardPress {
  const new();
}

/// The bare surface, or an arrow.
final class PressSurface extends WhiteboardPress {
  /// The surface.
  const new();
}

/// A card or a group.
final class PressNode extends WhiteboardPress {
  /// The card [id].
  const new(this.id);

  /// The card's id.
  final String id;
}

/// A corner of the selected card.
final class PressCorner extends WhiteboardPress {
  /// The [corner] of the card [id], whose box is [box].
  const new(this.id, this.corner, this.box);

  /// The card's id.
  final String id;

  /// The corner.
  final WhiteboardCorner corner;

  /// The card's box, in whiteboard units.
  final Rect box;
}

/// The point an arrow is drawn from, on an edge of the selected card.
final class PressSide extends WhiteboardPress {
  /// The point on [side] of the card [id].
  const new(this.id, this.side);

  /// The card's id.
  final String id;

  /// The side.
  final WhiteboardSide side;
}

/// The text being written: its pointers are the editor's.
final class PressEditor extends WhiteboardPress {
  /// The editor.
  const new();
}

/// What the pointers are doing.
enum WhiteboardPhase {
  /// No pointer is down.
  idle,

  /// One is down and has not moved.
  pressed,

  /// Moving the surface.
  panning,

  /// Moving cards.
  dragging,

  /// Changing a card's size.
  resizing,

  /// Drawing an arrow.
  connecting,

  /// Two fingers zooming.
  pinching,
}

/// What the machine asks and tells of the whiteboard around it.
abstract interface class WhiteboardGestureHost {
  /// What is under the pixel [at].
  WhiteboardPress pressAt(Offset at, PointerDeviceKind kind);

  /// Whether the card [id] is selected.
  bool isSelected(String id);

  /// A mouse began to drag the card [id], which was not selected: it is now.
  void grab(String id);

  /// A finger was held on the card [id]: it is chosen with the others.
  void held(String id);

  /// The cards that move when [id] is dragged, itself included, and where its
  /// corner is.
  ({Set<String> ids, Offset origin}) grabbed(String id);

  /// The card an arrow from [from] would reach at [world], or null.
  ({String id, Rect box})? targetAt(Offset world, {required String from});

  /// Whether the key that frees the cards from the grid is held.
  bool get free;

  /// The cards [ids] were let go [by] away from their place.
  void moved(Set<String> ids, Offset by);

  /// The card [id] was let go with the size of [box].
  void resized(String id, Rect box);

  /// An arrow was let go on a card.
  void connected(
    String from,
    WhiteboardSide fromSide,
    String to,
    WhiteboardSide toSide,
  );
}

/// The state of the pointers of one surface.
final class WhiteboardGestures {
  /// The machine that moves [viewport], shows what it changes in [preview] and
  /// writes through [host].
  new({required this.viewport, required this.preview, required this.host});

  /// Where the surface is looked at.
  final WhiteboardViewport viewport;

  /// What is shown while a gesture runs.
  final WhiteboardPreview preview;

  /// The whiteboard.
  final WhiteboardGestureHost host;

  /// Where each pointer is, by its number.
  final Map<int, Offset> _pointers = {};
  _Doing _doing = const _Idle();

  /// The kind of the pointer that came down last.
  PointerDeviceKind kind = PointerDeviceKind.touch;

  /// What the pointers are doing.
  WhiteboardPhase get phase => _doing.phase;

  /// The pointer [pointer] came down at [at]: true when the gesture is the
  /// surface's already, whatever is under it.
  bool down(int pointer, Offset at, PointerDeviceKind kind) {
    this.kind = kind;
    if (_pointers.isEmpty) {
      final press = host.pressAt(at, kind);
      if (press is PressEditor) return false;
      _pointers[pointer] = at;
      _doing = _Pressed(at, press, kind);
      return false;
    }
    _pointers[pointer] = at;
    preview.clear();
    _pinch();
    return true;
  }

  /// The pointer [pointer] went to [at]: true when it is now moving something,
  /// so that it is no tap.
  bool move(int pointer, Offset at) {
    final before = _pointers[pointer];
    if (before == null) return false;
    _pointers[pointer] = at;
    switch (_doing) {
      case _Idle():
        return false;
      case final _Pressed pressed:
        if ((at - pressed.at).distance <= _slopOf(pressed.kind)) return false;
        _begin(pressed, at);
      case _Panning():
        viewport.panBy(at - before);
      case final _Dragging drag:
        _drag(drag, at);
      case final _Resizing resize:
        _resize(resize, at);
      case final _Connecting connect:
        _connect(connect, at);
      case final _Pinching pinch:
        final (focal, span) = _fingers();
        viewport.hold(
          pinch.world,
          focal,
          pinch.span <= 0 ? pinch.zoom : pinch.zoom * span / pinch.span,
        );
    }
    return true;
  }

  /// The finger has stayed where it came down: true when it was on a card,
  /// which is chosen, and may be dragged from there.
  bool hold() {
    if (_doing case _Pressed(press: PressNode(:final id), :final kind)
        when _isFinger(kind)) {
      host.held(id);
      return true;
    }
    return false;
  }

  /// The pointer [pointer] was let go.
  void up(int pointer) {
    if (_pointers.remove(pointer) == null) return;
    final doing = _doing;
    if (doing is _Pinching) {
      // The finger left goes on moving the surface from where it is, and
      // touches no card until it is lifted too.
      if (_pointers.length > 1) return _pinch();
      _doing = _pointers.isEmpty ? const _Idle() : const _Panning();
      return;
    }
    if (_pointers.isNotEmpty) return;
    _doing = const _Idle();
    switch (doing) {
      case _Dragging():
        final (ids, by) = (preview.moving, preview.by);
        if (ids.isNotEmpty && by != Offset.zero) host.moved(ids, by);
      case _Resizing(:final id, :final box):
        if (box != null) host.resized(id, box);
      case _Connecting(:final id, :final side, :final target?):
        host.connected(id, side, target.id, target.side);
      default:
    }
    preview.clear();
  }

  /// The gesture was taken away: nothing of it stays.
  void cancel() {
    _pointers.clear();
    _doing = const _Idle();
    preview.clear();
  }

  /// The trackpad's two fingers came down at [at]. With a pointer down too,
  /// the gesture is that pointer's.
  void panZoomStart(Offset at) {
    if (_pointers.isNotEmpty) return;
    preview.clear();
    _doing = _Pinching(viewport.toWorld(at), 1, viewport.zoom);
  }

  /// They went [pan] pixels from [at], and [scale] times apart.
  void panZoomUpdate(Offset at, Offset pan, double scale) {
    if (_pointers.isNotEmpty) return;
    if (_doing case final _Pinching pinch) {
      viewport.hold(pinch.world, at + pan, pinch.zoom * scale);
    }
  }

  /// They were lifted.
  void panZoomEnd() {
    if (_pointers.isEmpty) _doing = const _Idle();
  }

  /// A mouse is precise; a finger wavers.
  static double _slopOf(PointerDeviceKind kind) =>
      _isFinger(kind) ? kTouchSlop : 3;

  static bool _isFinger(PointerDeviceKind kind) =>
      kind == PointerDeviceKind.touch || kind == PointerDeviceKind.stylus;

  void _begin(_Pressed pressed, Offset at) {
    switch (pressed.press) {
      case PressCorner(:final id, :final corner, :final box):
        _doing = _Resizing(pressed.at, id, corner, box);
        _resize(_doing as _Resizing, at);
      case PressSide(:final id, :final side):
        _doing = _Connecting(id, side);
        _connect(_doing as _Connecting, at);
      case PressNode(:final id)
          when !_isFinger(pressed.kind) || host.isSelected(id):
        if (!host.isSelected(id)) host.grab(id);
        final (:ids, :origin) = host.grabbed(id);
        _doing = _Dragging(pressed.at, ids, origin);
        _drag(_doing as _Dragging, at);
      case PressNode() || PressSurface() || PressEditor():
        // From here, not from where it came down: the surface does not jump
        // by the slop.
        _doing = const _Panning();
    }
  }

  void _drag(_Dragging drag, Offset at) => preview.move(
    drag.ids,
    dragStep(drag.origin, (at - drag.at) / viewport.zoom, free: host.free),
  );

  void _resize(_Resizing resize, Offset at) {
    final box = resizeStep(
      resize.from,
      resize.corner,
      (at - resize.at) / viewport.zoom,
      free: host.free,
    );
    resize.box = box;
    preview.resize(resize.id, box);
  }

  void _connect(_Connecting connect, Offset at) {
    final world = viewport.toWorld(at);
    final under = host.targetAt(world, from: connect.id);
    connect.target = under == null
        ? null
        : (id: under.id, side: WhiteboardSide.nearest(under.box, world));
    preview.draw((
      from: connect.id,
      side: connect.side,
      to: world,
      target: under?.id,
    ));
  }

  void _pinch() {
    final (focal, span) = _fingers();
    _doing = _Pinching(viewport.toWorld(focal), span, viewport.zoom);
  }

  /// The point between the pointers, and how far they are from it on average.
  (Offset, double) _fingers() {
    final all = _pointers.values;
    final focal = all.reduce((a, b) => a + b) / all.length.toDouble();
    final span =
        all.map((at) => (at - focal).distance).reduce((a, b) => a + b) /
        all.length;
    return (focal, span);
  }
}

sealed class _Doing {
  const new(this.phase);

  final WhiteboardPhase phase;
}

final class _Idle extends _Doing {
  const new() : super(WhiteboardPhase.idle);
}

final class _Pressed extends _Doing {
  const new(this.at, this.press, this.kind) : super(WhiteboardPhase.pressed);

  final Offset at;
  final WhiteboardPress press;
  final PointerDeviceKind kind;
}

final class _Panning extends _Doing {
  const new() : super(WhiteboardPhase.panning);
}

final class _Dragging extends _Doing {
  const new(this.at, this.ids, this.origin) : super(WhiteboardPhase.dragging);

  final Offset at;
  final Set<String> ids;
  final Offset origin;
}

final class _Resizing extends _Doing {
  new(this.at, this.id, this.corner, this.from)
    : super(WhiteboardPhase.resizing);

  final Offset at;
  final String id;
  final WhiteboardCorner corner;
  final Rect from;
  Rect? box;
}

final class _Connecting extends _Doing {
  new(this.id, this.side) : super(WhiteboardPhase.connecting);

  final String id;
  final WhiteboardSide side;
  ({String id, WhiteboardSide side})? target;
}

final class _Pinching extends _Doing {
  const new(this.world, this.span, this.zoom) : super(WhiteboardPhase.pinching);

  /// The whiteboard point between the fingers.
  final Offset world;
  final double span;
  final double zoom;
}
