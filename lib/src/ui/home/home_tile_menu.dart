/// The menus of a Home tile being edited: the steps of its ⋯, and what a
/// right click gives (#712).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';
import 'package:niman/src/ui/home/home_tile_settings.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// The steps a tile can be moved and sized by, and which of them there is
/// room for now: the others stay in the menu, disabled.
typedef HomeTileMoves = Map<HomeTileMove, bool>;

/// What [move] is called.
String homeTileMoveLabel(HomeTileMove move) => switch (move) {
  HomeTileMove.left => AppStrings.homeMoveLeft,
  HomeTileMove.right => AppStrings.homeMoveRight,
  HomeTileMove.up => AppStrings.homeMoveUp,
  HomeTileMove.down => AppStrings.homeMoveDown,
  HomeTileMove.wider => AppStrings.homeWider,
  HomeTileMove.narrower => AppStrings.homeNarrower,
  HomeTileMove.taller => AppStrings.homeTaller,
  HomeTileMove.shorter => AppStrings.homeShorter,
};

/// The rows of [moves], each a [HomeTileMove].
List<PopupMenuEntry<T>> homeTileMoveItems<T>(
  BuildContext context,
  HomeTileMoves moves,
) => [
  for (final MapEntry(key: move, value: can) in moves.entries)
    menuItem(
      context,
      key: Key('home-menu-${move.name}'),
      value: move as T,
      enabled: can,
      child: Text(homeTileMoveLabel(move)),
    ),
];

/// Opens [tile]'s menu at the point [at] on screen: its settings when it has
/// some, its [moves], Hide.
Future<void> showHomeTileMenu(
  BuildContext context,
  HomeTile tile,
  Offset at, {
  required HomeTileMoves moves,
  required ValueChanged<HomeTileMove> onMove,
  required VoidCallback onHide,
  required VoidCallback onSettings,
}) async {
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final picked = await showMenu<Object>(
    context: context,
    position: RelativeRect.fromRect(
      at & const Size(1, 1),
      Offset.zero & overlay.size,
    ),
    items: [
      if (hasTileSettings(tile))
        menuItem(
          context,
          key: Key('home-menu-settings-${tile.id}'),
          value: 'settings',
          child: Text(AppStrings.homeTileSettings),
        ),
      ...homeTileMoveItems(context, moves),
      menuItem(
        context,
        key: Key('home-menu-hide-${tile.id}'),
        value: 'hide',
        child: Text(AppStrings.homeTileHide),
      ),
    ],
  );
  if (!context.mounted) return;
  switch (picked) {
    case 'settings':
      onSettings();
    case 'hide':
      onHide();
    case final HomeTileMove move:
      onMove(move);
  }
}
