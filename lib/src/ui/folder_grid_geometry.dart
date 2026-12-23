import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Where the grid's tiles are (#727): the columns follow the pane's width at
/// roughly a tile's least one, and every tile is as tall as any other.
final class FolderGridGeometry {
  /// The tiles of a pane [size] big.
  new(this.size)
    : columns = math.max(
        1,
        ((size.width - padding * 2 + gap) / (_minTileWidth + gap)).floor(),
      );

  /// A tile's height.
  static const double tileHeight = 110;

  static const double _minTileWidth = 88;

  /// The room between two tiles.
  static const double gap = 4;

  /// The room around them all.
  static const double padding = 8;

  /// The pane's size.
  final Size size;

  /// How many tiles a line holds.
  final int columns;

  /// The width of a tile.
  double get tileWidth =>
      (size.width - padding * 2 - (columns - 1) * gap) / columns;

  /// Where the tile at [index] is, in the grid's own scroll.
  Rect tileAt(int index) =>
      Offset(
        padding + (index % columns) * (tileWidth + gap),
        padding + (index ~/ columns) * (tileHeight + gap),
      ) &
      Size(tileWidth, tileHeight);

  /// The index [key] takes the cursor to from [index], which may be past
  /// either end of the [count] tiles, or null for a key that is no step: the
  /// arrows, `Home`/`End` and `PgUp`/`PgDn`.
  int? stepOf(LogicalKeyboardKey key, int index, int count) {
    final page =
        columns * math.max<int>(1, (size.height / (tileHeight + gap)).floor());
    return switch (key) {
      LogicalKeyboardKey.arrowLeft => index - 1,
      LogicalKeyboardKey.arrowRight => index + 1,
      LogicalKeyboardKey.arrowUp => index - columns,
      LogicalKeyboardKey.arrowDown => index + columns,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => count - 1,
      LogicalKeyboardKey.pageUp => index - page,
      LogicalKeyboardKey.pageDown => index + page,
      _ => null,
    };
  }
}
