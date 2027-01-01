/// The rows of notes a Home tile lists (#535): the recently modified, the
/// pinned, a saved search's results.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/home/home_tile_frame.dart';
import 'package:niman/src/ui/home/home_tile_room.dart';
import 'package:path/path.dart' as p;

/// One row: the note's path, what it is called, and a short text at the
/// row's end (when it was modified) or null.
typedef HomeNoteRow = ({String path, String title, String? end});

/// [note] as a row, its frontmatter title or else its file name.
HomeNoteRow homeNoteRow(Note note, {String? end}) => (
  path: note.path,
  title: note.title ?? p.basenameWithoutExtension(note.name),
  end: end,
);

/// Notes, one row each, as many as the tile's height holds.
final class HomeNoteList extends StatelessWidget {
  /// Lists [rows]; a tap opens one through [onOpen]. [empty] is what
  /// shows when there is none.
  const new({
    required this.rows,
    required this.onOpen,
    required this.empty,
    this.icon,
    this.endFrom = narrowHomeTile,
    super.key,
  });

  /// The notes, in order.
  final List<HomeNoteRow> rows;

  /// The width from which a row has room for its `end`: under it
  /// the title takes the whole row.
  final double endFrom;

  /// Opens a note by path.
  final void Function(String path) onOpen;

  /// What the tile says with no note.
  final String empty;

  /// The one icon every row wears, or null for each file's own.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return HomeTileEmpty(empty);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Not scrollable: a tile shows what its height holds, and a scroll
    // inside the phone's scrolling column would fight it.
    return LayoutBuilder(
      builder: (context, box) => _list(
        context,
        theme,
        muted,
        width: box.maxWidth,
        ends: homeTileHolds(context, box.maxWidth, endFrom),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    ThemeData theme,
    TextStyle? muted, {
    required double width,
    required bool ends,
  }) {
    return ListView(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final row in rows)
          InkWell(
            key: Key('home-note-${row.path}'),
            borderRadius: BorderRadius.circular(6),
            onTap: () => onOpen(row.path),
            child: SizedBox(
              height: homeRowHeight(context),
              child: Row(
                children: [
                  Icon(
                    icon ?? fileIconFor(row.path),
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      row.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (row.end case final text? when ends) ...[
                    const SizedBox(width: 8),
                    HomeRowEnd(
                      width: width,
                      child: Text(text, style: muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
