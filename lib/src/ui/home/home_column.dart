/// The Home on a phone (#535): the tiles in two columns, in the order they
/// are kept in — each as wide as the page and as tall as its grid cell until
/// it is sized there, and the actions at least as tall as their buttons
/// need: a button cut off is a button lost.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/ui/home/home_column_layout.dart';

/// The shown tiles of [layout] as a phone draws them.
final class HomeColumn extends StatelessWidget {
  /// Places [layout]'s tiles, each drawn by [tile].
  const new({required this.layout, required this.tile, super.key});

  /// The Home.
  final HomeLayout layout;

  /// Draws one tile; `fit` asks it to take its content's height.
  final Widget Function(HomeTile tile, {bool fit}) tile;

  @override
  Widget build(BuildContext context) {
    final tiles = layout.column;
    return HomeColumnLayout(
      slots: [for (final t in tiles) homeColumnSlot(t)],
      tiles: [
        for (final t in tiles)
          KeyedSubtree(
            key: ValueKey(t.id),
            child: tile(t, fit: t.kind!.phoneFits),
          ),
      ],
    );
  }
}
