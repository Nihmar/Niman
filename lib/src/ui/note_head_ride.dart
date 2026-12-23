/// Moves a note's head with the note's scroll, without laying it out again.
library;

import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Draws [child] as far up as [scroll] is scrolled.
///
/// Where it is, is read when it is painted and hit: after the frame's layout,
/// which may have moved the scroll.
final class NoteHeadRide extends SingleChildRenderObjectWidget {
  /// Moves [child] with [scroll], drawing it again when [moved] ticks.
  const new({
    required this.scroll,
    required this.moved,
    required super.child,
    super.key,
  });

  /// The note's scroll.
  final ScrollController scroll;

  /// Ticks when the note moved.
  final Listenable moved;

  @override
  RenderNoteHeadRide createRenderObject(BuildContext context) =>
      RenderNoteHeadRide(scroll: scroll, moved: moved);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderNoteHeadRide renderObject,
  ) {
    renderObject
      ..scroll = scroll
      ..moved = moved;
  }
}

/// The render object of [NoteHeadRide].
final class RenderNoteHeadRide extends RenderProxyBox {
  /// Moves its child with [scroll], as [moved] ticks.
  new({required this.scroll, required this._moved});

  /// The note's scroll.
  ScrollController scroll;

  /// Ticks when the note moved.
  Listenable get moved => _moved;
  Listenable _moved;
  set moved(Listenable value) {
    if (identical(value, _moved)) return;
    if (attached) {
      _moved.removeListener(_onMoved);
      value.addListener(_onMoved);
    }
    _moved = value;
    markNeedsPaint();
  }

  /// Whether any of the head was on screen when it was last looked at.
  bool _shown = true;

  ScrollPosition? get _position {
    // A rebuild briefly attaches the controller to two: the last is new.
    final position = scroll.positions.lastOrNull;
    return position != null && position.hasPixels ? position : null;
  }

  double get _offset => _position?.pixels ?? 0;

  bool get _onScreen => _offset < size.height;

  void _onMoved() {
    if (!hasSize) return;
    final shown = _onScreen;
    if (!shown && !_shown) return;
    if (shown != _shown) markNeedsSemanticsUpdate();
    _shown = shown;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _moved.addListener(_onMoved);
  }

  @override
  void detach() {
    _moved.removeListener(_onMoved);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_onScreen) super.paint(context, offset.translate(0, -_offset));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(0, -_offset, 0, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: Offset(0, -_offset),
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (!hasSize || _onScreen) super.visitChildrenForSemantics(visitor);
  }

  /// Something in the head asks to be seen — a field being typed in, as the
  /// keyboard comes up: the head is no part of the note's scroll view, so the
  /// note is scrolled from here.
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    final position = _position;
    final head = child;
    if (descendant != null && head != null && position != null) {
      final target = MatrixUtils.transformRect(
        descendant.getTransformTo(head),
        rect ?? descendant.paintBounds,
      );
      final pane = position.viewportDimension;
      final to = target.top < _offset || target.height > pane
          ? target.top
          : target.bottom > _offset + pane
          ? target.bottom - pane
          : _offset;
      if (to != _offset) {
        unawaited(
          position.moveTo(
            to.clamp(position.minScrollExtent, position.maxScrollExtent),
            duration: duration == Duration.zero ? null : duration,
            curve: curve,
          ),
        );
      }
    }
    super.showOnScreen(
      descendant: descendant,
      rect: rect,
      duration: duration,
      curve: curve,
    );
  }
}
