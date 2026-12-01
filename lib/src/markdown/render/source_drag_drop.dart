import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/edit/edit_step.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Moving the selection by dragging it with the mouse (#1393): a press inside
/// the selection arms it, a drag past the slop starts it and draws a caret
/// where the text would land, and the release drops the text there — or
/// copies it with Control (⌥ on a Mac).
///
/// The pointer asks whether a press arms it, hands it the moves and the
/// release with the offset under them, and keeps the selection drag, the
/// caret and the edge scroll to itself while this one runs.
final class SourceDragDrop {
  /// The drag and drop of the view's [_buffer] and [_selection].
  new({
    required this._buffer,
    required this._selection,
    required this._caretRectAt,
    required this._noteBox,
    required this._replace,
    required this._placeCaret,
  });

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  /// The selection.
  final SelectionModel Function() _selection;

  /// The rectangle of a caret at an offset, in global coordinates, or null
  /// where that line is not drawn.
  final Rect? Function(int offset) _caretRectAt;

  /// The box the note is drawn in.
  final RenderBox? Function() _noteBox;

  /// Replaces `[start, end)` as one undo step of its own: `text` stands for
  /// it, `hunks` say what changed in it, and `caret` is the selection after.
  final void Function(
    int start,
    int end,
    String text,
    SelectionModel caret,
    List<EditHunk>? hunks,
  )
  _replace;

  /// Puts the caret at an offset.
  final void Function(int offset) _placeCaret;

  /// The overlay the drop caret is drawn in, always up: it draws nothing
  /// while no drag is running.
  final OverlayPortalController overlay = OverlayPortalController();

  /// The offset the text would land at, or null when there is no drop caret:
  /// no drag is running, or the pointer is over the selection itself.
  final ValueNotifier<int?> at = ValueNotifier<int?>(null);

  /// How far the pointer goes before a press in the selection is a drag.
  static const double slop = kTouchSlop;

  bool _armed = false;
  bool _started = false;
  bool _left = false;
  Offset _pressAt = Offset.zero;
  int _pressOffset = 0;
  int _start = 0;
  int _end = 0;

  /// Whether a press went down in the selection and has not been let go.
  bool get armed => _armed;

  /// Whether the press has become a drag.
  bool get dragging => _started;

  /// Whether a mouse press at [offset], [global], arms a drag: it is inside
  /// a selection that is not collapsed. The end of the selection is not
  /// inside it, so a press just after the last character begins a selection
  /// of its own.
  bool arm(int offset, Offset global) {
    final selection = _selection();
    if (selection.isCollapsed ||
        offset < selection.start ||
        offset >= selection.end) {
      return false;
    }
    _armed = true;
    _started = false;
    _left = false;
    _pressAt = global;
    _pressOffset = offset;
    _start = selection.start;
    _end = selection.end;
    return true;
  }

  /// Whether [offset] is in the selection being dragged, or at its edges:
  /// dropped there the text would not move.
  bool _inside(int offset) => offset >= _start && offset <= _end;

  /// The pointer moved to [global], over [offset] — null where no line is.
  void move(Offset global, int? offset) {
    if (!_armed) return;
    if (!_started) {
      if ((global - _pressAt).distance <= slop) return;
      _started = true;
    }
    if (offset == null || _inside(offset)) {
      at.value = null;
      return;
    }
    _left = true;
    at.value = offset;
  }

  /// The button went up over [offset]: the text lands there, or — when the
  /// press never became a drag, or never left the selection — it was a click.
  void release(int? offset) {
    if (!_armed) return;
    final started = _started;
    final left = _left;
    final start = _start;
    final end = _end;
    final pressed = _pressOffset;
    cancel();
    if (started && offset != null && !(offset >= start && offset <= end)) {
      _drop(start, end, offset, copy: _copyHeld());
    } else if (!started || !left) {
      _placeCaret(pressed);
    }
  }

  /// Calls the drag off, leaving the selection where it is.
  void cancel() {
    _armed = false;
    _started = false;
    _left = false;
    at.value = null;
  }

  /// Whether the key that copies instead of moving is down: Control, or ⌥ on
  /// a Mac.
  static bool _copyHeld() {
    final keyboard = HardwareKeyboard.instance;
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => keyboard.isAltPressed,
      _ => keyboard.isControlPressed,
    };
  }

  /// Puts `[start, end)` at [to], outside it: copied, or moved as one step,
  /// of which the history keeps the two changes and not the text between.
  void _drop(int start, int end, int to, {required bool copy}) {
    final buffer = _buffer();
    final text = buffer.substring(start, end);
    final length = end - start;
    if (copy) {
      _replace(
        to,
        to,
        text,
        SelectionModel(anchor: to, extent: to + length),
        null,
      );
    } else if (to > end) {
      _replace(
        start,
        to,
        buffer.substring(end, to) + text,
        SelectionModel(anchor: to - length, extent: to),
        [
          EditHunk(gap: 0, removed: text, inserted: ''),
          EditHunk(gap: to - end, inserted: text),
        ],
      );
    } else {
      _replace(
        to,
        end,
        text + buffer.substring(to, start),
        SelectionModel(anchor: to, extent: to + length),
        [
          EditHunk(gap: 0, inserted: text),
          EditHunk(gap: start - to, removed: text, inserted: ''),
        ],
      );
    }
  }

  /// The drop caret, in the overlay's coordinates.
  Widget buildOverlay(BuildContext overlayContext) {
    final offset = at.value;
    final note = _noteBox();
    final overlayBox = Overlay.of(overlayContext).context.findRenderObject();
    if (offset == null ||
        note == null ||
        !note.attached ||
        overlayBox is! RenderBox ||
        !overlayBox.hasSize) {
      return const SizedBox.shrink();
    }
    final rect = _caretRectAt(offset);
    final view = note.localToGlobal(Offset.zero) & note.size;
    if (rect == null || !view.overlaps(rect)) return const SizedBox.shrink();
    final corner = overlayBox.globalToLocal(rect.topLeft);
    return Positioned(
      left: corner.dx,
      top: corner.dy,
      width: math.max(rect.width, 2),
      height: rect.height,
      child: const IgnorePointer(child: ColoredBox(color: Color(0xFF7AA2F7))),
    );
  }

  /// Lets the notifier go.
  void dispose() => at.dispose();
}
