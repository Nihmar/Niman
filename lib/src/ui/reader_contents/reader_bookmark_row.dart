/// One bookmark of the reader's panel, and its menu (#1573).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_row.dart';
import 'package:niman/src/ui/strings.dart';

/// What a bookmark's menu offers.
enum ReaderBookmarkAct {
  /// Another name.
  rename,

  /// The link to its place, copied.
  copyLink,

  /// Taking it away.
  remove,
}

/// A row: the bookmark's name, the first words of what it is on, and where it
/// is; filled, with the accent at its edge, while it is on screen, ringed
/// while the keys are on it. Its menu is behind the button at its end, a right
/// click and a long press.
final class ReaderBookmarkRow extends StatelessWidget {
  /// The row of [bookmark], the one at [index].
  const new({
    required this.bookmark,
    required this.index,
    required this.current,
    required this.cursor,
    required this.onPick,
    required this.onAct,
    super.key,
  });

  /// The bookmark.
  final ReaderBookmark bookmark;

  /// Its index among the file's.
  final int index;

  /// The one on screen.
  final ValueListenable<int> current;

  /// The one the keys are on.
  final ValueListenable<int?> cursor;

  /// Goes to it.
  final VoidCallback onPick;

  /// Something picked in its menu.
  final ValueChanged<ReaderBookmarkAct> onAct;

  Future<void> _menu(BuildContext context, Rect? anchor) async {
    // This row's own, whatever is drawn in its place meanwhile.
    final chosen = onAct;
    final act = await showActionSheet<ReaderBookmarkAct>(
      context,
      sheetKey: const Key('reader-bookmark-menu'),
      anchor: anchor,
      items: (context) => [
        _act(
          context,
          ReaderBookmarkAct.rename,
          Icons.drive_file_rename_outline,
          AppStrings.actionRename,
        ),
        _act(
          context,
          ReaderBookmarkAct.copyLink,
          Icons.link,
          AppStrings.copyPlaceLink,
        ),
        menuDivider(context),
        _act(
          context,
          ReaderBookmarkAct.remove,
          Icons.delete_outline,
          AppStrings.actionDelete,
        ),
      ],
    );
    if (act != null) chosen(act);
  }

  static Widget _act(
    BuildContext context,
    ReaderBookmarkAct act,
    IconData icon,
    String label,
  ) {
    final color = act == ReaderBookmarkAct.remove
        ? Theme.of(context).colorScheme.error
        : null;
    return ListTile(
      key: Key('reader-bookmark-${act.name}'),
      leading: Icon(icon, color: color),
      title: Text(label, style: color == null ? null : TextStyle(color: color)),
      onTap: () => Navigator.pop(context, act),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([current, cursor]),
    builder: (context, _) => _row(
      context,
      current: current.value == index,
      cursor: cursor.value == index,
    ),
  );

  Widget _row(
    BuildContext context, {
    required bool current,
    required bool cursor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    void menuAt(Offset at) => unawaited(_menu(context, menuAnchorAt(at)));
    return Semantics(
      selected: current,
      button: true,
      child: Material(
        color: current ? scheme.secondaryContainer : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: cursor
              ? BorderSide(color: scheme.primary, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // The keyboard is the filter's, whose arrows move over the rows.
          canRequestFocus: false,
          onTap: onPick,
          onSecondaryTapUp: (tap) => menuAt(tap.globalPosition),
          onLongPress: () => unawaited(_menu(context, menuAnchorOf(context))),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: current
                  ? BorderDirectional(
                      start: BorderSide(color: scheme.primary, width: 3),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Expanded(child: _text(context, scheme, current: current)),
                Builder(
                  builder: (context) => IconButton(
                    key: Key('reader-bookmark-more-$index'),
                    tooltip: AppStrings.audioMoreActions,
                    icon: const Icon(Icons.more_vert),
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        unawaited(_menu(context, menuAnchorOf(context))),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _text(
    BuildContext context,
    ColorScheme scheme, {
    required bool current,
  }) {
    final texts = Theme.of(context).textTheme;
    final quiet = current
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    Text line(String text, TextStyle? style) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: ReaderContentsMetrics.inset,
        top: 8,
        bottom: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line(
            bookmark.name,
            texts.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: current ? scheme.onSecondaryContainer : scheme.onSurface,
            ),
          ),
          if (bookmark.words.isNotEmpty)
            line(
              '“${bookmark.words}…”',
              texts.bodySmall?.copyWith(color: quiet),
            ),
          if (bookmark.at.isNotEmpty)
            line(bookmark.at, texts.labelSmall?.copyWith(color: quiet)),
        ],
      ),
    );
  }
}
