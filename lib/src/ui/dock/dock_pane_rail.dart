/// The right dock's pane switcher (#1450): a vertical rail of icons on the
/// dock's right edge, one per pane, all always in view.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/workspace/workspace.dart';

/// The name of [pane], as its tooltip and the dock's header say it.
String dockPaneLabel(DockPane pane) => switch (pane) {
  DockPane.outline => AppStrings.outlineTooltip,
  DockPane.tags => AppStrings.tagsTitle,
  DockPane.links => AppStrings.linksToNoteTitle,
  DockPane.tasks => AppStrings.tasksForNoteTitle,
  DockPane.spelling => AppStrings.spellCheckTitle,
  DockPane.history => AppStrings.noteHistoryTitle,
  DockPane.journal => AppStrings.paletteGroupJournal,
  DockPane.lint => AppStrings.formatNoteTitle,
};

/// The icon of [pane]: an outline one, filled where it says the pane is the
/// one showing.
IconData dockPaneIcon(DockPane pane, {required bool selected}) =>
    switch (pane) {
      DockPane.outline => Icons.toc,
      DockPane.tags => selected ? Icons.sell : Icons.sell_outlined,
      DockPane.links => selected ? Icons.link : Icons.link_outlined,
      DockPane.tasks => selected ? Icons.check_box : Icons.check_box_outlined,
      DockPane.spelling => Icons.spellcheck,
      DockPane.history => Icons.history,
      DockPane.journal =>
        selected ? Icons.calendar_today : Icons.calendar_today_outlined,
      DockPane.lint => Icons.fact_check_outlined,
    };

/// The rail: one icon button per pane, the one showing highlighted.
///
/// It never scrolls sideways, whatever the dock's width: it takes [width]
/// of it and the pane keeps the rest. Its height is the panes' own, and a
/// window too short for them scrolls the rail rather than overflowing.
final class DockPaneRail extends StatelessWidget {
  /// Draws a tab for each of [panes].
  const new({
    required this.pane,
    required this.panes,
    required this.onPane,
    super.key,
  });

  /// What the rail takes of the dock's width.
  static const double width = 40;

  /// The pane showing, drawn as the selected tab.
  final DockPane pane;

  /// The panes there are tabs for, in order.
  final List<DockPane> panes;

  /// Shows another pane.
  final ValueChanged<DockPane> onPane;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      key: const Key('dock-pane-rail'),
      width: width,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 4),
            for (final each in panes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: IconButton(
                  key: Key('dock-pane-${each.name}'),
                  tooltip: dockPaneLabel(each),
                  isSelected: each == pane,
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  style: IconButton.styleFrom(
                    backgroundColor: each == pane
                        ? scheme.surfaceContainerHighest
                        : null,
                  ),
                  icon: Icon(dockPaneIcon(each, selected: each == pane)),
                  onPressed: () => onPane(each),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
