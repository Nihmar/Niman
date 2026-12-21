/// The chips of the pages a pane holds (#712): the place pinned in a pane and
/// the one opened beside the notes, at the far end of the pane's row.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/pinned_tab_chip.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_tab_switch.dart';
import 'package:niman/src/ui/shell_workspace.dart';

/// The chips of the content places pinned in the panes.
final class ShellPageChips {
  /// The chips of [nav]'s places, in [workspace]'s panes; a press does what
  /// [tabs] says.
  new({required this.nav, required this.tabs, required this.workspace});

  /// Where the shell is: the places pinned and beside the notes.
  final ShellNavigationState nav;

  /// The moves between places, which a chip's press and close are.
  final ShellTabSwitch tabs;

  /// The panes, one of them focused.
  final ShellWorkspace workspace;

  /// The chips at the end of [pane]'s row.
  List<Widget> chips(int pane) {
    final split = workspace.value.isSplit;
    final pinned = nav.contentTab;
    return [
      if (pinned != null &&
          pane == tabs.contentPaneShown &&
          !(split && pinned == nav.beside))
        _chip(
          pinned,
          pane,
          onTap: () => tabs.showContentTab(pinned, pane),
          onClose: tabs.closeContentTab,
        ),
      if (nav.beside case final beside? when split && pane == _besidePane)
        _chip(beside, pane, onTap: tabs.showBeside, onClose: tabs.closeBeside),
    ];
  }

  static const int _besidePane = ShellNavigationState.besidePane;

  Widget _chip(
    ShellTab place,
    int pane, {
    required VoidCallback onTap,
    required VoidCallback onClose,
  }) {
    final w = workspace.value;
    final destination = destinationOf(place);
    return PinnedTabChip(
      tabKey: Key('content-tab-${place.name}'),
      closeKey: Key('content-tab-close-${place.name}'),
      icon: destination.icon,
      label: destination.label,
      selected: tabs.pageIn(pane) == place,
      focused: !w.isSplit || w.focused == pane,
      onTap: onTap,
      onClose: onClose,
    );
  }
}
