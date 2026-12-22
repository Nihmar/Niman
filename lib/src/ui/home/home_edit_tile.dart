/// A Home tile in edit mode, on the desktop's grid and in the phone's
/// column: its content dimmed and inert, dragged by its body, its tools on
/// top.
library;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';
import 'package:niman/src/ui/home/home_icons.dart';
import 'package:niman/src/ui/home/home_tile_frame.dart';
import 'package:niman/src/ui/home/home_tile_grab.dart';
import 'package:niman/src/ui/home/home_tile_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// One tile being edited.
final class HomeEditTile extends StatelessWidget {
  /// [tile] over [content], what the Home draws of it.
  const new({
    required this.tile,
    required this.content,
    required this.lifted,
    required this.moves,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.onMove,
    required this.onHide,
    required this.onSettings,
    required this.onMenuAt,
    this.toolsUnderTitle = false,
    super.key,
  });

  /// The tile.
  final HomeTile tile;

  /// The tile as the Home draws it.
  final Widget content;

  /// Whether it is being dragged.
  final bool lifted;

  /// The steps of its menu.
  final HomeTileMoves moves;

  /// A drag of the tile began, at a point on screen.
  final bool Function(Offset at) onStart;

  /// The drag moved.
  final GestureDragUpdateCallback onUpdate;

  /// The drag ended.
  final void Function({required bool drop}) onEnd;

  /// A step was picked.
  final ValueChanged<HomeTileMove> onMove;

  /// The tile is to be hidden.
  final VoidCallback onHide;

  /// Opens the tile's settings; null for one that has none.
  final VoidCallback? onSettings;

  /// Opens the tile's menu at a point on screen (#712).
  final ValueChanged<Offset> onMenuAt;

  /// Whether the tools stand under the title rather than beside it: a tile
  /// half a phone wide has no room for both, and has to say which one it is.
  final bool toolsUnderTitle;

  /// Where the tools start.
  double get _toolsTop => toolsUnderTitle ? 28 : 4;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: homeTileTitle(tile),
      // The menu's steps, for a screen reader that has the tile in hand.
      customSemanticsActions: {
        for (final MapEntry(key: move, value: can) in moves.entries)
          if (can)
            CustomSemanticsAction(label: homeTileMoveLabel(move)): () =>
                onMove(move),
        CustomSemanticsAction(label: AppStrings.homeTileHide): onHide,
      },
      child: Material(
        elevation: lifted ? 8 : 0,
        // The content is see-through: over another tile, both would be read.
        color: lifted ? scheme.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(HomeTileFrame.radius),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            GestureDetector(
              onSecondaryTapUp: (details) => onMenuAt(details.globalPosition),
              child: MouseRegion(
                cursor: lifted
                    ? SystemMouseCursors.grabbing
                    : SystemMouseCursors.grab,
                child: HomeTileGrab(
                  key: Key('home-drag-${tile.id}'),
                  onStart: onStart,
                  onUpdate: onUpdate,
                  onEnd: onEnd,
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: Opacity(opacity: 0.55, child: content),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outline),
                    borderRadius: BorderRadius.circular(HomeTileFrame.radius),
                  ),
                ),
              ),
            ),
            Positioned(top: _toolsTop, right: 4, child: _tools(scheme)),
          ],
        ),
      ),
    );
  }

  Widget _tools(ColorScheme scheme) {
    final style = IconButton.styleFrom(
      backgroundColor: scheme.surface,
      visualDensity: VisualDensity.compact,
      iconSize: 16,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onSettings case final settings?)
          IconButton(
            key: Key('home-settings-${tile.id}'),
            style: style,
            tooltip: AppStrings.homeTileSettings,
            onPressed: settings,
            icon: const Icon(Icons.tune),
          ),
        PopupMenuButton<HomeTileMove>(
          key: Key('home-move-${tile.id}'),
          tooltip: AppStrings.homeTileMove,
          style: style,
          icon: const Icon(Icons.more_horiz),
          onSelected: onMove,
          itemBuilder: (context) => homeTileMoveItems(context, moves),
        ),
        IconButton(
          key: Key('home-hide-${tile.id}'),
          style: style,
          tooltip: AppStrings.homeTileHide,
          onPressed: onHide,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
