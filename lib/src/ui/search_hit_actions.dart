/// What a search hit's menu choice does (#712, #1454), out of
/// `search_screen.dart`: the menu names the action, this runs it.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/note_menu_source.dart';
import 'package:niman/src/ui/search_hit_menu.dart';

/// The other ways a hit opens, where the shell has them (#712): in a new
/// tab, in the other pane, and as a row of the tree.
typedef SearchHitOpens = ({
  void Function(String path) newTab,
  void Function(String path) beside,
  void Function(String path) reveal,
});

/// Runs [choice] on the hit at library [path].
///
/// [open] is the screen's own open; [opens], null on a phone, the shell's
/// other ways; [replace] runs the single-note replace; [noteAction] runs one
/// of the note actions the tree row's menu has (#1454).
Future<void> runSearchHitChoice(
  SearchHitChoice choice,
  String path, {
  required SearchHitOpens? opens,
  required void Function(String path) open,
  required Future<void> Function(String path) replace,
  required Future<void> Function(String value) noteAction,
}) async {
  switch (choice) {
    case SearchHitOwn(:final action):
      switch (action) {
        case SearchHitAction.open:
          open(path);
        case SearchHitAction.newtab:
          opens?.newTab(path);
        case SearchHitAction.beside:
          opens?.beside(path);
        case SearchHitAction.reveal:
          opens?.reveal(path);
        case SearchHitAction.replace:
          await replace(path);
      }
    case SearchHitNote(:final value):
      await noteAction(value);
  }
}

/// Opens the menu of the hit at library [path] — at [anchor] where a pointer
/// aims, as a sheet on a phone — and runs the choice. [mark] makes the hit
/// the current one, for the choices that act on it.
Future<void> showSearchHitActions(
  BuildContext context, {
  required String path,
  required SearchHitOpens? opens,
  required NoteMenuSource? menu,
  required void Function(String path) mark,
  required void Function(String path) open,
  required Future<void> Function(String path) replace,
  Rect? anchor,
}) async {
  final groups = await menu?.groups(path) ?? const [];
  if (!context.mounted) return;
  final choice = await showSearchHitMenu(
    context,
    opens: opens != null,
    groups: groups,
    anchor: anchor,
  );
  if (!context.mounted || choice == null) return;
  if (choice is SearchHitOwn && choice.action.marksHit) mark(path);
  await runSearchHitChoice(
    choice,
    path,
    opens: opens,
    open: open,
    replace: replace,
    noteAction: (value) async {
      if (!context.mounted) return;
      await menu?.run(context, path, value, anchor ?? Rect.zero);
    },
  );
}
