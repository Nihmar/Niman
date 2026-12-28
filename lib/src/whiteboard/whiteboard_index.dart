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
      final left = _cellOf(rect.left);
      final top = _cellOf(rect.top);
      final right = _cellOf(rect.right);
      final bottom = _cellOf(rect.bottom);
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
    final left = _cellOf(world.left);
    final top = _cellOf(world.top);
    final right = _cellOf(world.right);
    final bottom = _cellOf(world.bottom);
    // Asked for more cells than there are, the ones there are will do.
    final cells = (right - left + 1) * (bottom - top + 1) > _cells.length
        ? _cells.values
        : [
            for (var y = top; y <= bottom; y++)
              for (var x = left; x <= right; x++) ?_cells[(x, y)],
          ];
    // By the card itself: a file may give two of them the same id.
    final seen = Set<WhiteboardNode>.identity();
    final out = <WhiteboardNode>[];
    for (final (node, rect)
        in cells.expand((cell) => cell).followedBy(_large)) {
      if (seen.add(node) && rect.overlaps(world)) out.add(node);
    }
    return out;
  }

  /// The row or the column of [at]. A coordinate past any whiteboard's is held
  /// at a limit: `floor` answers the largest integer for it, and a loop up to
  /// that one never ends.
  int _cellOf(double at) => (at.clamp(-1e9, 1e9) / cellSize).floor();

  static Rect _rectOf(WhiteboardNode node) =>
      Rect.fromLTWH(node.x, node.y, node.width, node.height);
}
