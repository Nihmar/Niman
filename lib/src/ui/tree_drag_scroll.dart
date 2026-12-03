/// A list that scrolls itself while a row is dragged near its top or bottom
/// edge (#1071), so a target that is off screen can be reached without
/// letting go.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/edge_scroll.dart';
import 'package:niman/src/ui/tree_drag.dart';

/// [child], a scrollable list moved by [controller], that scrolls while a
/// [TreeRowDrag] is held near its top or bottom edge, faster the
/// closer to the edge; and that tells [onEnd] when the drag is over.
final class TreeDragScroll extends StatefulWidget {
  /// Makes [child] scroll [controller] under a drag.
  const new({
    required this.controller,
    required this.child,
    this.onEnd,
    super.key,
  });

  /// The list's scroll position.
  final ScrollController controller;

  /// Runs when a drag has ended, wherever it was let go.
  final VoidCallback? onEnd;

  /// The list.
  final Widget child;

  @override
  State<TreeDragScroll> createState() => _TreeDragScrollState();
}

final class _TreeDragScrollState extends State<TreeDragScroll> {
  Offset? _pointer;

  late final EdgeScroller _scroller = EdgeScroller(
    controller: () => widget.controller,
    velocity: _velocity,
  );

  @override
  void initState() {
    super.initState();
    TreeRowDrag.active.addListener(_onActive);
  }

  @override
  void dispose() {
    TreeRowDrag.active.removeListener(_onActive);
    _scroller.stop();
    super.dispose();
  }

  void _onActive() {
    if (TreeRowDrag.active.value) return;
    _scroller.stop();
    _pointer = null;
    widget.onEnd?.call();
  }

  /// The pointer moved: while a row is dragged, its place says whether the
  /// list scrolls.
  void _moved(PointerMoveEvent event) {
    if (!TreeRowDrag.active.value) return;
    _pointer = event.position;
    _scroller.update();
  }

  /// Pixels per second, negative upwards, for the pointer's place: zero
  /// outside the edge zones, and outside the list's width — a drag headed
  /// for the editor is not asking for the list to move.
  double _velocity() {
    final at = _pointer;
    final box = context.findRenderObject();
    if (at == null || box is! RenderBox || !box.attached || !box.hasSize) {
      return 0;
    }
    final local = box.globalToLocal(at);
    if (local.dx < 0 || local.dx > box.size.width) return 0;
    return edgeScrollVelocity(y: local.dy, height: box.size.height);
  }

  @override
  Widget build(BuildContext context) =>
      Listener(onPointerMove: _moved, child: widget.child);
}
