/// The place and the zoom at which a whiteboard is all on screen (#1609).
library;

import 'dart:math' as math;
import 'dart:ui';

import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// Where to look at [nodes] from, and how close, for all the cards to be in
/// [viewport]: never closer than their own size, nor farther than [minZoom].
(Offset, double) fitWhiteboard(
  List<WhiteboardNode> nodes,
  Size viewport, {
  required double minZoom,
}) {
  var left = double.infinity;
  var top = double.infinity;
  var right = -double.infinity;
  var bottom = -double.infinity;
  for (final node in nodes) {
    if (node.isGroup) continue;
    left = math.min(left, node.x);
    top = math.min(top, node.y);
    right = math.max(right, node.x + node.width);
    bottom = math.max(bottom, node.y + node.height);
  }
  if (left == double.infinity) return (Offset.zero, 1);
  const padding = 48.0;
  final width = math.max(1, right - left + padding * 2);
  final height = math.max(1, bottom - top + padding * 2);
  final zoom = math
      .min(viewport.width / width, viewport.height / height)
      .clamp(minZoom, 1.0);
  return (Offset(left - padding, top - padding), zoom);
}
