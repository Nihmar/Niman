/// One column of the wide shell's left island, kept mounted while another
/// place's column shows.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/hidden_slot.dart';

/// [child], the column of a place, out of sight and still when it is not
/// [shown]: no layout, paint, hit test, ticker or focus, and its state, its
/// scroll and its query kept for the way back.
final class PlaceColumnSlot extends StatelessWidget {
  /// Shows or hides [child]. With [retainLayout] a hidden column stays laid
  /// out, so showing it paints and nothing more: the search's, whose layout
  /// costs frames.
  const new({
    required this.shown,
    required this.child,
    this.retainLayout = false,
    super.key,
  });

  /// Whether this is the column of the place on screen.
  final bool shown;

  /// The column.
  final Widget child;

  /// Whether the column keeps its layout while hidden.
  final bool retainLayout;

  @override
  Widget build(BuildContext context) {
    final slot = TickerMode(enabled: shown, child: child);
    if (retainLayout) {
      return Visibility(
        visible: shown,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: ExcludeFocus(excluding: !shown, child: slot),
      );
    }
    return HiddenSlot(hidden: !shown, child: slot);
  }
}
