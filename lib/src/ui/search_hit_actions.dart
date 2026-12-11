/// What a search hit's menu choice does (#712, #1451), out of
/// `search_screen.dart`: the menu names the action, this runs it.
library;

import 'package:niman/src/links/suggester.dart';
import 'package:niman/src/ui/note_reference_copy.dart';
import 'package:niman/src/ui/search_hit_menu.dart';

/// The other ways a hit opens, where the shell has them (#712): in a new
/// tab, in the other pane, and as a row of the tree.
typedef SearchHitOpens = ({
  void Function(String path) newTab,
  void Function(String path) beside,
  void Function(String path) reveal,
});

/// Runs [action] on the hit at library [path].
///
/// [open] is the screen's own open; [opens], null on a phone, the shell's
/// other ways; [replace] runs the single-note replace; [suggester] is the
/// library's wikilink suggester, asked only for a copy as a wikilink.
Future<void> runSearchHitAction(
  SearchHitAction action,
  String path, {
  required SearchHitOpens? opens,
  required void Function(String path) open,
  required Future<void> Function(String path) replace,
  required Future<WikilinkSuggester?> Function() suggester,
}) async {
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
    case SearchHitAction.copyPath:
      await copyNotePath(path);
    case SearchHitAction.copyWikilink:
      await copyNoteWikilink(path, suggester: await suggester());
  }
}
