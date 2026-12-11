/// The entries of a tab's right-click menu that are about notes rather than
/// the row (#712, #1452, #1454): reopening a closed tab, showing the note in
/// the tree, and what the tree row's menu does to a note, from the same list.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/shell_row_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/workspace/workspace_tab.dart';

/// What a menu value starts with when it names one of the shared note
/// actions ([noteMenuGroups]) rather than a [NoteTabAction].
const String noteActionPrefix = 'note:';

/// The entries for the note in [tab], values being a [NoteTabAction]'s name
/// or [noteActionPrefix] and a shared entry's value.
///
/// *Reopen closed tab* is there for any tab, a new one too, and disabled
/// while [canReopen] is false; the note's own entries — *Reveal in tree*,
/// then [groups], the actions every menu about a note shares — are for a
/// tab with a note in it.
List<PopupMenuEntry<String>> noteTabMenuItems(
  BuildContext context,
  WorkspaceTab tab, {
  required bool canReopen,
  required List<List<RowMenuEntry>> groups,
}) {
  final error = Theme.of(context).colorScheme.error;
  return [
    menuDivider(context),
    menuItem(
      context,
      key: Key('tab-menu-${NoteTabAction.reopenClosed.name}'),
      value: NoteTabAction.reopenClosed.name,
      enabled: canReopen,
      child: Text(AppStrings.shortcutReopenTab),
    ),
    if (!tab.isBlank) ...[
      menuDivider(context),
      menuItem(
        context,
        key: Key('tab-menu-${NoteTabAction.reveal.name}'),
        value: NoteTabAction.reveal.name,
        child: Text(AppStrings.revealInTree),
      ),
      for (final group in groups) ...[
        menuDivider(context),
        for (final entry in group)
          menuItem(
            context,
            key: Key('tab-menu-note-${entry.value}'),
            value: '$noteActionPrefix${entry.value}',
            child: Text(
              entry.label,
              style: entry.destructive ? TextStyle(color: error) : null,
            ),
          ),
      ],
    ],
  ];
}
