/// Finds the whiteboard cards that intersect a viewport (#1609): a grid of
/// buckets, so panning and zooming ask only about what is near the screen.
library;

import 'dart:ui' show Rect;

import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// A spatial index of the nodes by a grid of world-unit cells.
final class WhiteboardIndex {
  /// Indexes [nodes] with cells [cellSize] units square.
  new(Iterable<WhiteboardNode> nodes, {this.cellSize = 512}) {
    for (final node in nodes) {
      final rect = _rectOf(node);
      final left = (rect.left / cellSize).floor();
      final top = (rect.top / cellSize).floor();
      final right = (rect.right / cellSize).floor();
      final bottom = (rect.bottom / cellSize).floor();
      // A huge node (a group over a big canvas) is kept apart rather than
      // in hundreds of buckets; there are few groups.
      if ((right - left + 1) * (bottom - top + 1) > 64) {
        _large.add((node, rect));
        continue;
      }
      for (var y = top; y <= bottom; y++) {
        for (var x = left; x <= right; x++) {
          (_cells[(x, y)] ??= []).add((node, rect));
        }
      }
    }
  }

  /// The size of one grid cell, in whiteboard units.
  final double cellSize;

  final Map<(int, int), List<(WhiteboardNode, Rect)>> _cells = {};
  final List<(WhiteboardNode, Rect)> _large = [];

  /// The nodes whose box meets [world], each once, in no particular order.
  List<WhiteboardNode> visible(Rect world) {
    final left = (world.left / cellSize).floor();
    final top = (world.top / cellSize).floor();
    final right = (world.right / cellSize).floor();
    final bottom = (world.bottom / cellSize).floor();
    final seen = <String>{};
    final out = <WhiteboardNode>[];
    for (var y = top; y <= bottom; y++) {
      for (var x = left; x <= right; x++) {
        for (final (node, rect)
            in _cells[(x, y)] ?? const <(WhiteboardNode, Rect)>[]) {
          if (seen.add(node.id) && rect.overlaps(world)) out.add(node);
        }
      }
    }
    for (final (node, rect) in _large) {
      if (seen.add(node.id) && rect.overlaps(world)) out.add(node);
    }
    return out;
  }

  static Rect _rectOf(WhiteboardNode node) =>
      Rect.fromLTWH(node.x, node.y, node.width, node.height);
}
