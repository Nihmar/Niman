/// The view the builder's drawing is seen through (#1583): the transform
/// from the drawing's coordinates to the preview's.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How far from the preview's edges a drawing shown whole stands, and how
/// far where its outermost boxes carry handles.
const double _fitMargin = 12;
const double _handlesMargin = 46;

/// The room the selection keeps round it: its outline and its handles.
const double _selectionMargin = 56;

/// The view that shows a [drawing] whole in [viewport], centred, never
/// larger than it is; with [handles], leaving the room they stand in, unless
/// the viewport has little of it.
Matrix4 fitView(Size viewport, Size drawing, {bool handles = false}) {
  double inside(double length) =>
      length -
      2 *
          (handles
              ? math.max(_fitMargin, math.min(_handlesMargin, length / 6))
              : _fitMargin);
  final scale = [
    1.0,
    inside(viewport.width) / drawing.width,
    inside(viewport.height) / drawing.height,
  ].reduce((a, b) => a < b ? a : b).clamp(0.05, 1.0);
  final dx = (viewport.width - drawing.width * scale) / 2;
  final dy = (viewport.height - drawing.height * scale) / 2;
  return Matrix4.identity()
    ..translateByDouble(dx, dy, 0, 1)
    ..scaleByDouble(scale, scale, 1, 1);
}

/// [view] moved so that the part drawn at [now] is where it was seen at
/// [before], or, with no [before], where it falls; and then as little more
/// as brings it into [viewport].
///
/// The layout moves every box at every change: what a person is working on
/// stays under their eyes, and the rest moves round it.
Matrix4 followView(
  Matrix4 view,
  Size viewport, {
  required Rect now,
  Rect? before,
}) {
  final from = MatrixUtils.transformRect(view, before ?? now);
  final to = MatrixUtils.transformRect(view, now);
  final held = from.center - to.center;
  final seen = to.shift(held);
  final by =
      held +
      Offset(
        _into(seen.left, seen.right, viewport.width),
        _into(seen.top, seen.bottom, viewport.height),
      );
  return by == Offset.zero
      ? view
      : (Matrix4.translationValues(by.dx, by.dy, 0)..multiply(view));
}

/// How far the span from [start] to [end] has to move to be inside
/// [length] with its margin; one too long for that is centred on it, and one
/// already inside does not move.
double _into(double start, double end, double length) {
  final room = (length - (end - start)) / 2;
  if (room <= 0) {
    // Part of it fills the view already, or it would be out of sight.
    if (start <= 0 && end >= length) return 0;
    return length / 2 - (start + end) / 2;
  }
  final margin = room < _selectionMargin ? room : _selectionMargin;
  if (start < margin) return margin - start;
  if (end > length - margin) return length - margin - end;
  return 0;
}
