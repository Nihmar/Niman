/// The right dock (#175): the note's outline, its tags, its links, its tasks
/// and its history, one at a time, beside the note on a window wide enough
/// for both — and the journal's calendar (#7), which is the library's, not the
/// note's.
///
/// It follows the focused pane's note: with the window split, the dock
/// speaks for the note the next key would go to. Closing it gives the
/// width back; whether it is open, and which pane it shows, are kept with
/// the workspace.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/dock/dock_pane_rail.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/workspace/workspace.dart';

/// The feature [pane] belongs to (#1109), or null for a core one: the
/// note's own, and the library's journal calendar for the journal.
LibraryFeature? featureOfDockPane(DockPane pane) => switch (pane) {
  DockPane.journal => LibraryFeature.journal,
  DockPane.tasks => LibraryFeature.todo,
  DockPane.outline ||
  DockPane.spelling ||
  DockPane.tags ||
  DockPane.links ||
  DockPane.history ||
  DockPane.lint => null,
};

/// The dock: the pane's name and a close over the pane shown, and a rail of
/// pane tabs on its right edge (#1450). A pane whose feature is off in
/// [features] has no tab, and the dock shows the
/// outline in its place until it is back; the pane it was left on is kept.
final class RightDock extends StatelessWidget {
  /// Shows [pane], built by [paneBuilder].
  const new({
    required this.pane,
    required this.onPane,
    required this.onClose,
    required this.paneBuilder,
    this.features = const Features(),
    super.key,
  });

  /// The library's features.
  final Features features;

  /// Whether [pane] has a place in the dock.
  bool _offers(DockPane pane) => switch (featureOfDockPane(pane)) {
    final feature? => features.isOn(feature),
    null => true,
  };

  /// The pane showing.
  final DockPane pane;

  /// Shows another pane.
  final ValueChanged<DockPane> onPane;

  /// Closes the dock.
  final VoidCallback onClose;

  /// Builds a pane's body.
  final Widget Function(DockPane pane) paneBuilder;

  /// The panes a dragged dock always leaves beside it (#297): past this,
  /// the dock stops growing rather than squeezing the note away. Its own
  /// width is the library's `dockWidth`.
  static const double minPanesWidth = 360;

  /// A window at least this wide has room for the dock beside a note
  /// column; below it the dock does not dock — it opens over the note
  /// instead (see `DockOverlay`), and the docked state stays as it was
  /// chosen.
  static const double minWindowWidth = 1000;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shown = _offers(pane) ? pane : DockPane.outline;
    return Material(
      key: const Key('right-dock'),
      color: scheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 38,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      dockPaneLabel(shown),
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('dock-close'),
                  tooltip: AppStrings.sidePanelTooltip,
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  icon: const Icon(Icons.close),
                  onPressed: onClose,
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: paneBuilder(shown)),
                const VerticalDivider(width: 1),
                DockPaneRail(
                  pane: shown,
                  panes: [
                    for (final each in DockPane.values)
                      if (_offers(each)) each,
                  ],
                  onPane: onPane,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
