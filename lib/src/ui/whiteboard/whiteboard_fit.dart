/// The view that shows a whole whiteboard, for the surface and for a version
/// of the history (#1608).
library;

import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// The place and the zoom that show every card of [nodes] in [size], no nearer
/// than one to one and no farther than [least]: the groups follow from what
/// they hold.
({Offset view, double zoom}) whiteboardFit(
  List<WhiteboardNode> nodes,
  Size size, {
  required double least,
}) {
  final cards = nodes.where((node) => !node.isGroup).toList();
  if (cards.isEmpty) return (view: Offset.zero, zoom: 1);
  const padding = 48.0;
  final left = cards.map((n) => n.x).reduce(math.min) - padding;
  final top = cards.map((n) => n.y).reduce(math.min) - padding;
  final right = cards.map((n) => n.x + n.width).reduce(math.max) + padding;
  final bottom = cards.map((n) => n.y + n.height).reduce(math.max) + padding;
  return (
    view: Offset(left, top),
    zoom: math
        .min(size.width / (right - left), size.height / (bottom - top))
        .clamp(least, 1.0),
  );
}
