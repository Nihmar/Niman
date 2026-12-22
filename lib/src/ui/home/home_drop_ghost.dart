/// The outline of where a dragged Home tile will stand, on the grid and in
/// the phone's column.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/home/home_tile_frame.dart';

/// Where the dragged tile will land, at the size it will have.
final class HomeDropGhost extends StatelessWidget {
  /// Creates the outline.
  const new({super.key = const Key('home-drop-ghost')});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        border: Border.all(color: scheme.primary, width: 2),
        borderRadius: BorderRadius.circular(HomeTileFrame.radius),
      ),
    );
  }
}
