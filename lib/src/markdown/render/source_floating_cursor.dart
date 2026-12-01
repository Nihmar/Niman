import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';

/// The iOS floating cursor (#1399): a long press on the space bar turns the
/// keyboard into a trackpad, and the platform reports the finger's moves as
/// [RawFloatingCursorPoint]s.
///
/// The way `EditableText` and `RenderEditable` take them: a start remembers
/// where the caret is and where the finger began, every move carries a
/// drawn caret by the finger's distance from there — kept inside the note —
/// and the end settles it on the real caret. Unlike a `TextField`, the real
/// caret follows on every move, through the same hit test a tap uses, so
/// typewriter mode and the reveal follow it as they follow any other move.
///
/// The drawn caret keeps to the *text*: it is held in the note's scrolled
/// coordinates, so when the view scrolls — the reveal, typewriter mode —
/// it stays over the same characters instead of landing on others and
/// moving the caret again.
final class SourceFloatingCursor {
  /// The floating cursor of the view's [_selection].
  new({
    required this._selection,
    required this._caretRectAt,
    required this._noteBox,
    required this._scrollOffset,
    required this._offsetAt,
    required this._placeCaret,
    required this._holdSync,
  });

  /// The caret.
  final SelectionModel Function() _selection;

  /// The rectangle of a caret at an offset, in global coordinates, or null
  /// where that line is not drawn.
  final Rect? Function(int offset) _caretRectAt;

  /// The box the note is drawn in.
  final RenderBox? Function() _noteBox;

  /// How far the note is scrolled.
  final double Function() _scrollOffset;

  /// The note offset under a global point, or null off the text.
  final int? Function(Offset global) _offsetAt;

  /// Puts the caret at an offset and keeps it on screen.
  final void Function(int offset) _placeCaret;

  /// Holds back what the platform is told of the caret while the finger is
  /// moving it, and tells it where it ended.
  final void Function({required bool hold}) _holdSync;

  /// The key of the drawn caret, for the tests that look for it.
  static const Key caretKey = ValueKey<String>('floating-caret');

  /// How long the drawn caret takes to settle on the real one: the time
  /// `EditableText` gives it.
  static const Duration settleTime = Duration(milliseconds: 125);

  /// The inflation of the drawn caret over the real one, as `RenderEditable`
  /// draws it.
  static const EdgeInsets _grow = EdgeInsets.symmetric(
    horizontal: 0.5,
    vertical: 1,
  );

  /// The overlay the drawn caret is in, always up: it draws nothing while
  /// no drag is running.
  final OverlayPortalController overlay = OverlayPortalController();

  /// Ticks when the drawn caret moved or went.
  final ValueNotifier<int> tick = ValueNotifier<int>(0);

  /// Where the finger began, in the platform's own coordinates.
  Offset? _origin;

  /// The caret's centre when the drag began, in the note's scrolled
  /// coordinates.
  Offset? _startCenter;

  /// The drawn caret's size.
  Size _size = Size.zero;

  /// How far the finger is from where it began.
  Offset _delta = Offset.zero;

  /// Whether a frame has drawn the caret since the drag began.
  bool _built = false;

  /// Where the drawn caret is settling to, once the finger is up.
  Rect? _settleTo;

  /// Whether a drag is running, or the caret is settling after one.
  bool get isUp => _startCenter != null;

  /// Whether the finger is down.
  bool get isDragging => isUp && _settleTo == null;

  /// The drawn caret, in global coordinates, or null while none is drawn.
  Rect? get rect => _settleTo ?? _dragRect();

  /// Takes what the platform reports of the floating cursor.
  void update(RawFloatingCursorPoint point) {
    switch (point.state) {
      case FloatingCursorDragState.Start:
        _begin(point.offset ?? Offset.zero);
      case FloatingCursorDragState.Update:
        _move(point.offset);
      case FloatingCursorDragState.End:
        _end();
    }
  }

  void _begin(Offset origin) {
    _finish();
    final caret = _caretRectAt(_selection().extent);
    if (caret == null) return;
    _origin = origin;
    _delta = Offset.zero;
    _built = false;
    _startCenter = caret.center + Offset(0, _scrollOffset());
    final grown = _grow.inflateRect(caret);
    _size = Size(math.max(grown.width, 2.5), grown.height);
    _holdSync(hold: true);
    tick.value++;
  }

  void _move(Offset? at) {
    final origin = _origin;
    if (origin == null || at == null || !isDragging) return;
    _delta = at - origin;
    final drawn = _dragRect();
    if (drawn == null) return;
    tick.value++;
    final offset = _offsetAt(drawn.center);
    if (offset == null || offset == _selection().extent) return;
    _placeCaret(offset);
  }

  void _end() {
    if (!isDragging) return;
    _holdSync(hold: false);
    final caret = _caretRectAt(_selection().extent);
    // Nothing was drawn to settle, or nowhere to settle it.
    if (!_built || caret == null) {
      _finish();
      return;
    }
    _settleTo = caret;
    tick.value++;
  }

  /// Drops the drawn caret.
  void _finish() {
    if (_startCenter == null) return;
    _startCenter = null;
    _origin = null;
    _settleTo = null;
    _delta = Offset.zero;
    tick.value++;
  }

  /// The drawn caret as the finger carries it: from where the drag began,
  /// kept inside the note's visible box.
  Rect? _dragRect() {
    final start = _startCenter;
    final note = _noteBox();
    if (start == null || note == null || !note.attached) return null;
    final view = note.localToGlobal(Offset.zero) & note.size;
    final wanted = start + _delta - Offset(0, _scrollOffset());
    // The whole caret stays in the box, not only its middle.
    final half = _size.center(Offset.zero);
    final center = Offset(
      wanted.dx.clamp(
        view.left + half.dx,
        math.max(view.left + half.dx, view.right - half.dx),
      ),
      wanted.dy.clamp(
        view.top + half.dy,
        math.max(view.top + half.dy, view.bottom - half.dy),
      ),
    );
    return Rect.fromCenter(
      center: center,
      width: _size.width,
      height: _size.height,
    );
  }

  /// The drawn caret, in the overlay's coordinates.
  Widget buildOverlay(BuildContext overlayContext) {
    final overlayBox = Overlay.of(overlayContext).context.findRenderObject();
    final target = rect;
    if (target == null || overlayBox is! RenderBox || !overlayBox.hasSize) {
      return const SizedBox.shrink();
    }
    _built = true;
    final corner = overlayBox.globalToLocal(target.topLeft);
    return AnimatedPositioned(
      key: caretKey,
      duration: _settleTo == null ? Duration.zero : settleTime,
      curve: Curves.decelerate,
      left: corner.dx,
      top: corner.dy,
      width: target.width,
      height: target.height,
      onEnd: () {
        if (_settleTo != null) _finish();
      },
      child: const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xBF7AA2F7),
            borderRadius: BorderRadius.all(Radius.circular(1)),
          ),
        ),
      ),
    );
  }

  /// Lets the notifier go.
  void dispose() => tick.dispose();
}
