import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/tree.dart' show TreeRename;
import 'package:niman/src/ui/tree_rename_field.dart';

/// The rename field over the tile it edits (#707): at least 220 px wide,
/// growing past the tile over its neighbours, and staying inside the pane.
/// It is laid in the grid's [Stack], and follows the grid's scroll.
final class FolderGridRename extends StatelessWidget {
  /// The field for [note], whose tile is at [tile] in the scroll of a pane
  /// [pane] big; what it does is [renaming]'s.
  const new({
    required this.note,
    required this.renaming,
    required this.tile,
    required this.pane,
    required this.scroll,
    super.key,
  });

  /// The note or folder renamed.
  final Note note;

  /// What the field does.
  final TreeRename renaming;

  /// Its tile.
  final Rect tile;

  /// The grid's pane.
  final Size pane;

  /// The grid's scroll.
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    // The field is wider than a tile — a name needs the room — and never
    // leaves the pane.
    const fieldMin = 220.0;
    final width = math.min(math.max(fieldMin, tile.width), pane.width - 8);
    final left = (tile.center.dx - width / 2).clamp(
      4.0,
      pane.width - width - 4,
    );
    return AnimatedBuilder(
      animation: scroll,
      builder: (context, child) {
        final at = tile.top + 40 - (scroll.hasClients ? scroll.offset : 0);
        if (at + 48 < 0 || at > pane.height) return const SizedBox.shrink();
        return Positioned(left: left, top: at, width: width, child: child!);
      },
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(6),
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: TreeRenameField(
            name: note.name,
            isDir: note.isDir,
            style: Theme.of(context).textTheme.bodyMedium,
            onSubmit: renaming.submit,
            onCancel: renaming.cancel,
          ),
        ),
      ),
    );
  }
}
