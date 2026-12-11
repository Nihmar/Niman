import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/shell_row_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// What a search hit's menu was asked to do.
enum SearchHitAction {
  /// Open the hit, as a tap does.
  open,

  /// Open the hit in a new tab.
  newtab,

  /// Open the hit in the other pane.
  beside,

  /// Show the hit as a row of the tree.
  reveal,

  /// Replace in the hit's note alone (T-M3-10).
  replace;

  /// Whether the choice makes the hit the current one in the list: the ways
  /// to open it do, the actions that only read or change its note do not.
  bool get marksHit => switch (this) {
    open || newtab || beside => true,
    reveal || replace => false,
  };
}

/// What a result row's menu chose (#1454): one of the search's own entries,
/// or one of the note actions the tree row's menu has too.
sealed class SearchHitChoice {
  const new();
}

/// One of the search's own entries.
final class SearchHitOwn extends SearchHitChoice {
  /// The choice of [action].
  const new(this.action);

  /// What was chosen.
  final SearchHitAction action;
}

/// One of the shared note actions: the entry whose value is [value].
final class SearchHitNote extends SearchHitChoice {
  /// The choice of the note action [value].
  const new(this.value);

  /// The entry's value, as `rowMenuGroups` names it.
  final String value;
}

/// Shows a result row's menu: with [opens] set — where the shell has them —
/// the ways to open it (#712), the single-note replace (T-M3-10), and the
/// note actions the tree row's menu has ([groups], #1454: pin, history,
/// export, copy, rename, move, delete…). A long press on a phone; a right
/// click, at [anchor], where a pointer aims. Null when it is dismissed.
Future<SearchHitChoice?> showSearchHitMenu(
  BuildContext context, {
  required bool opens,
  List<List<RowMenuEntry>> groups = const [],
  Rect? anchor,
}) {
  Widget row(SearchHitAction value, IconData icon, String label) => ListTile(
    key: Key('search-hit-action-${value.name}'),
    leading: Icon(icon),
    title: Text(label),
    onTap: () => Navigator.pop(context, SearchHitOwn(value)),
  );
  return showActionSheet<SearchHitChoice>(
    context,
    anchor: anchor,
    items: (context) {
      final error = Theme.of(context).colorScheme.error;
      return [
        if (opens) ...[
          row(
            SearchHitAction.open,
            Icons.open_in_browser_outlined,
            AppStrings.actionOpen,
          ),
          row(
            SearchHitAction.newtab,
            Icons.tab_outlined,
            AppStrings.openInNewTab,
          ),
          row(
            SearchHitAction.beside,
            Icons.vertical_split_outlined,
            AppStrings.openBeside,
          ),
          row(
            SearchHitAction.reveal,
            Icons.account_tree_outlined,
            AppStrings.revealInTree,
          ),
        ],
        ListTile(
          key: const Key('replace-note-action'),
          leading: const Icon(Icons.find_replace),
          title: Text(AppStrings.replaceInNoteAction),
          onTap: () => Navigator.pop(
            context,
            const SearchHitOwn(SearchHitAction.replace),
          ),
        ),
        for (final group in groups) ...[
          const Divider(height: 1, indent: 16, endIndent: 16),
          for (final entry in group)
            ListTile(
              key: Key('search-hit-action-${entry.value}'),
              leading: Icon(entry.icon),
              title: Text(entry.label),
              iconColor: entry.destructive ? error : null,
              textColor: entry.destructive ? error : null,
              onTap: () => Navigator.pop(context, SearchHitNote(entry.value)),
            ),
        ],
      ];
    },
  );
}
