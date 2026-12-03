/// How far the dock's resize handle reaches over the panes' trailing edge
/// (#1413), told to what stands there.
library;

import 'package:flutter/widgets.dart';

/// A thumb's handle for the dock is wider than the gap it stands in: it lies
/// over the panes' edge (#849), and takes the pointer there. A control pinned
/// at that edge, the toolbar's format panel button, keeps [of] clear of it,
/// where the panes themselves stay as wide as they were.
final class DockHandleReach extends InheritedWidget {
  /// Tells what is under [child] that the handle reaches [reach] over its
  /// trailing edge.
  const new({required this.reach, required super.child, super.key});

  /// The handle's reach over the edge, in logical pixels.
  final double reach;

  /// The reach above [context]: none where no handle stands there.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DockHandleReach>()?.reach ?? 0;

  @override
  bool updateShouldNotify(DockHandleReach oldWidget) =>
      reach != oldWidget.reach;
}
