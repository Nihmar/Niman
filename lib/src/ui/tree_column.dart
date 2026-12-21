/// The notes column of the wide shell: its header, the pane, the
/// lines at its foot, and the selection's bars.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/tree_selection_flow.dart';

/// The column's parts, top to bottom.
///
/// The selection's header covers the header and its bar stands under the
/// foot lines (#1549): the pane above gives the bar its height from its
/// bottom edge, so no row moves under the pointer.
final class TreeColumn extends StatelessWidget {
  /// The column of [pane] under [header] and over [foot], with [selection]'s
  /// bars.
  const new({
    required this.selection,
    required this.header,
    required this.headerHeight,
    required this.pane,
    required this.foot,
    super.key,
  });

  /// The touch selection of the pane.
  final TreeSelectionFlow selection;

  /// The header line.
  final Widget header;

  /// The header's height, which the selection's header covers.
  final double headerHeight;

  /// The notes: the tree or the grid.
  final Widget pane;

  /// The lines at the foot: what is being read, what is being synced.
  final Widget foot;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        selection.overHeader(header, height: headerHeight),
        const Divider(height: 1),
        Expanded(child: pane),
        foot,
        selection.atFoot(),
      ],
    );
  }
}
