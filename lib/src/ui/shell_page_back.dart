import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_shelf.dart';
import 'package:niman/src/ui/shell_tab_switch.dart';
import 'package:niman/src/ui/shell_workspace.dart';

/// The page on screen as Back asks it, before the history of the notes: a
/// page inside the Books goes up a level of its own first.
final class ShellPageBack {
  /// Asks [shelf]'s page while [tabs] has it in the pane of [workspace] that
  /// is focused, which is the one a mouse's button was pressed over.
  new({
    required ShellNavigationState nav,
    required this.tabs,
    required this.workspace,
    required this.shelf,
  }) : changes = Listenable.merge([
         nav.tabListenable,
         workspace.controller,
         shelf.inside,
       ]);

  /// Which page a pane draws.
  final ShellTabSwitch tabs;

  /// The panes, one of them focused.
  final ShellWorkspace workspace;

  /// The Books.
  final ShellShelf shelf;

  /// Told when [available] may answer otherwise.
  final Listenable changes;

  bool get _onShelf => tabs.pageIn(workspace.value.focused) == ShellTab.shelf;

  /// Whether the page has a level to go up.
  bool get available => _onShelf && shelf.inside.value;

  /// Goes up a level: true when the page did, or one pushed over the shell.
  bool take() => shelf.popPushed() || (_onShelf && shelf.leavePage());
}
