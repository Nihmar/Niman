/// The scroll gestures over a note's head, handed to the note.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Scrolls the note by what is done over [child], its head: a finger or a
/// trackpad dragged on it, a wheel turned over it. The head lies over the
/// note's scroll view and not in it, so the gestures do not get there alone.
final class NoteHeadScroll extends StatefulWidget {
  /// Makes the gestures over [child] move [scroll].
  const new({required this.scroll, required this.child, super.key});

  /// The note's scroll.
  final ScrollController scroll;

  /// The head.
  final Widget child;

  @override
  State<NoteHeadScroll> createState() => _NoteHeadScrollState();
}

final class _NoteHeadScrollState extends State<NoteHeadScroll> {
  Drag? _drag;
  ScrollHoldController? _hold;

  ScrollPosition? get _position => widget.scroll.positions.lastOrNull;

  bool get _scrolls {
    final position = _position;
    return position != null &&
        position.hasContentDimensions &&
        position.physics.shouldAcceptUserOffset(position);
  }

  void _down(DragDownDetails details) {
    if (_scrolls) _hold = _position!.hold(() => _hold = null);
  }

  void _start(DragStartDetails details) {
    if (_scrolls) _drag = _position!.drag(details, () => _drag = null);
  }

  void _cancel() {
    _hold?.cancel();
    _drag?.cancel();
  }

  void _signal(PointerSignalEvent event) {
    if (!_scrolls) return;
    if (event is PointerScrollInertiaCancelEvent) {
      _position!.pointerScroll(0);
    } else if (event is PointerScrollEvent && event.scrollDelta.dy != 0) {
      GestureBinding.instance.pointerSignalResolver.register(event, (event) {
        if (!mounted || !_scrolls) return;
        _position!.pointerScroll((event as PointerScrollEvent).scrollDelta.dy);
      });
    }
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: _signal,
    child: GestureDetector(
      excludeFromSemantics: true,
      supportedDevices: ScrollConfiguration.of(context).dragDevices,
      onVerticalDragDown: _down,
      onVerticalDragStart: _start,
      onVerticalDragUpdate: (details) => _drag?.update(details),
      onVerticalDragEnd: (details) => _drag?.end(details),
      onVerticalDragCancel: _cancel,
      child: widget.child,
    ),
  );
}
