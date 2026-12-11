/// The entries of a tab's right-click menu that are about notes rather than
/// the row (#712, #1452): reopening a closed tab, and what can be done to
/// the note in the tab.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/workspace/workspace_tab.dart';

/// The entries for the note in [tab], values being a [NoteTabAction]'s name.
///
/// *Reopen closed tab* is there for any tab, a new one too, and disabled
/// while [canReopen] is false; the note's own entries are for a tab with a
/// note in it.
List<PopupMenuEntry<String>> noteTabMenuItems(
  BuildContext context,
  WorkspaceTab tab, {
  required bool canReopen,
}) => [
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
    for (final (action, label) in [
      (NoteTabAction.reveal, AppStrings.revealInTree),
      (NoteTabAction.copyPath, AppStrings.copyPathAction),
      if (isMarkdownNote(tab.path))
        (NoteTabAction.copyWikilink, AppStrings.copyAsWikilinkAction),
      (NoteTabAction.rename, '${AppStrings.actionRename}…'),
      (NoteTabAction.history, AppStrings.noteHistoryTitle),
      (NoteTabAction.export, '${AppStrings.exportTitle}…'),
    ])
      menuItem(
        context,
        key: Key('tab-menu-${action.name}'),
        value: action.name,
        child: Text(label),
      ),
  ],
];
