/// The whiteboard's grid of dots, which cards snap to (#1610).
library;

import 'dart:ui' show Offset, Rect;

import 'package:niman/src/whiteboard/whiteboard_editing.dart'
    show WhiteboardCorner;

/// How far apart the dots are, in whiteboard units.
const double whiteboardGrid = 32;

/// The least a card measures on a side.
const double whiteboardLeastSide = 40;

/// [value] on the nearest line of the grid.
double snapToGrid(double value) =>
    (value / whiteboardGrid).roundToDouble() * whiteboardGrid;

/// [point] on the nearest dot.
Offset snapPoint(Offset point) =>
    Offset(snapToGrid(point.dx), snapToGrid(point.dy));

/// [box] grown to the dots around it.
Rect snapAround(Rect box) => Rect.fromLTRB(
  (box.left / whiteboardGrid).floorToDouble() * whiteboardGrid,
  (box.top / whiteboardGrid).floorToDouble() * whiteboardGrid,
  (box.right / whiteboardGrid).ceilToDouble() * whiteboardGrid,
  (box.bottom / whiteboardGrid).ceilToDouble() * whiteboardGrid,
);

/// How far a card at [origin] goes when it is dragged by [delta]: to the dot
/// nearest to where it would be, or, [free], exactly there. What else is
/// dragged goes by the same amount, so the distances between them stay.
Offset dragStep(Offset origin, Offset delta, {required bool free}) =>
    free ? delta : snapPoint(origin + delta) - origin;

/// [box] with [corner] dragged by [delta]: the two sides that meet there go to
/// the grid unless [free], the other two stay, and it never gets smaller than
/// [whiteboardLeastSide].
Rect resizeStep(
  Rect box,
  WhiteboardCorner corner,
  Offset delta, {
  required bool free,
}) {
  double place(double value) => free ? value : snapToGrid(value);
  final left =
      corner == WhiteboardCorner.topLeft ||
      corner == WhiteboardCorner.bottomLeft;
  final top =
      corner == WhiteboardCorner.topLeft || corner == WhiteboardCorner.topRight;
  final x = place((left ? box.left : box.right) + delta.dx);
  final y = place((top ? box.top : box.bottom) + delta.dy);
  const least = whiteboardLeastSide;
  return Rect.fromLTRB(
    left ? (x > box.right - least ? box.right - least : x) : box.left,
    top ? (y > box.bottom - least ? box.bottom - least : y) : box.top,
    left ? box.right : (x < box.left + least ? box.left + least : x),
    top ? box.bottom : (y < box.top + least ? box.top + least : y),
  );
}
