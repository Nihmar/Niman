/// A note under a head that scrolls with it: the properties panel over a
/// pane's text (#157).
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/ui/note_head_ride.dart';
import 'package:niman/src/ui/note_head_scroll.dart';

/// Lays [head] over the top of the note, which leaves it the room, and moves
/// it with the note's scroll.
///
/// The head was a row above the note, taken away once the note was scrolled
/// past it: the note grew into the room it left, and its text jumped by the
/// head's height at each crossing — and on a note barely longer than its
/// pane, or in typewriter mode, the growth scrolled the note back to where
/// the head showed again (#522). Here the note's box never changes: the head
/// is part of what scrolls.
///
/// It is a sibling of the note and not a child of it, so the note's focus,
/// its keys, its gestures and its semantics are the text's alone: the head
/// holds text fields of its own.
final class NoteHeaded extends StatefulWidget {
  /// Lays [head] over the note [builder] draws, scrolled by [scroll].
  const new({
    required this.note,
    required this.head,
    required this.scroll,
    required this.builder,
    super.key,
  });

  /// Which note this is: another one's head is not a change in this one's.
  final Object note;

  /// What the note starts with, or null when it has nothing.
  final Widget? head;

  /// The scroll of the note [builder] draws.
  final ScrollController scroll;

  /// Draws the note, leaving `headExtent` at its top, above its own padding.
  final Widget Function(BuildContext context, double headExtent) builder;

  @override
  State<NoteHeaded> createState() => _NoteHeadedState();
}

final class _NoteHeadedState extends State<NoteHeaded> {
  late _HeadExtent _extent = _HeadExtent(widget.scroll);

  /// Ticks when the note's extents changed: the position may have been
  /// brought inside them, which the scroll does not tell its listeners.
  final _Tick _metrics = _Tick();

  /// What moves the head: the note scrolled, or its extents changed.
  late Listenable _moved = Listenable.merge([widget.scroll, _metrics]);

  @override
  void didUpdateWidget(NoteHeaded oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.note != widget.note || oldWidget.scroll != widget.scroll) {
      _extent = _HeadExtent(widget.scroll);
    }
    if (oldWidget.scroll != widget.scroll) {
      _moved = Listenable.merge([widget.scroll, _metrics]);
    }
  }

  @override
  void dispose() {
    _metrics.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomMultiChildLayout(
      delegate: _HeadedLayout(_extent),
      children: [
        LayoutId(
          id: _Slot.note,
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) {
              if (notification.depth == 0) _metrics.tick();
              return false;
            },
            child: LayoutBuilder(
              builder: (context, constraints) => widget.builder(
                context,
                constraints is _HeadedConstraints ? constraints.headExtent : 0,
              ),
            ),
          ),
        ),
        if (widget.head case final head?)
          LayoutId(
            id: _Slot.head,
            child: NoteHeadRide(
              scroll: widget.scroll,
              moved: _moved,
              child: RepaintBoundary(
                child: NoteHeadScroll(scroll: widget.scroll, child: head),
              ),
            ),
          ),
      ],
    ),
  );
}

enum _Slot { note, head }

final class _Tick extends ChangeNotifier {
  void tick() => notifyListeners();
}

/// How tall the head was last laid out.
final class _HeadExtent {
  new(this._scroll);

  final ScrollController _scroll;
  double? _extent;

  /// The head is [extent] tall now. A head scrolled off that grew or shrank
  /// — a key typed in the note's own YAML, a new text size — takes the
  /// scroll with it, before the note is laid out under it: the text on
  /// screen stays where it is.
  void settle(double extent) {
    final last = _extent;
    _extent = extent;
    if (last == null || last == extent) return;
    if (_scroll.positions.length != 1) return;
    final position = _scroll.position;
    if (!position.hasPixels || position.pixels <= 0) return;
    if (position.pixels >= last) position.correctBy(extent - last);
  }
}

/// The pane's size, and how much of its top is the head's.
///
/// Handed down as constraints, as `Scaffold` hands its body the bars' heights:
/// the head is laid out first and the note is built for its height in the
/// same frame.
final class _HeadedConstraints extends BoxConstraints {
  new(super.size, this.headExtent) : super.tight();

  final double headExtent;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _HeadedConstraints &&
      other.headExtent == headExtent;

  @override
  int get hashCode => Object.hash(super.hashCode, headExtent);
}

final class _HeadedLayout extends MultiChildLayoutDelegate {
  new(this._extent);

  final _HeadExtent _extent;

  @override
  void performLayout(Size size) {
    final extent = hasChild(_Slot.head)
        ? layoutChild(
            _Slot.head,
            BoxConstraints.tightFor(width: size.width),
          ).height
        : 0.0;
    _extent.settle(extent);
    layoutChild(_Slot.note, _HeadedConstraints(size, extent));
  }

  @override
  bool shouldRelayout(_HeadedLayout oldDelegate) =>
      !identical(oldDelegate._extent, _extent);
}
