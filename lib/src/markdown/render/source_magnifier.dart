import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The platform's magnifier over the line a finger is dragging the caret or a
/// selection handle on (#1399): the loupe Android and iOS draw above a text
/// field's handle, so the character under the fingertip can be seen.
///
/// It is Flutter's own — [TextMagnifier.adaptiveMagnifierConfiguration], the
/// Material loupe on Android and the Cupertino one on iOS — placed from the
/// same [MagnifierInfo] a `TextField` hands it: the caret's rectangle, the
/// bounds of its line and of the note. The desktop platforms build none, and
/// a mouse never asks for one.
final class SourceMagnifier {
  /// The magnifier of the view's [_buffer], shown in [_context]'s overlay.
  new({
    required this._context,
    required this._buffer,
    required this._noteBox,
    required this._caretRectAt,
  });

  /// The view's context, which finds the root overlay.
  final BuildContext Function() _context;

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  /// The box the note is drawn in.
  final RenderBox? Function() _noteBox;

  /// The rectangle of a caret at an offset, in global coordinates, or null
  /// where that line is not drawn.
  final Rect? Function(int offset) _caretRectAt;

  final MagnifierController _controller = MagnifierController();
  final ValueNotifier<MagnifierInfo> _info = ValueNotifier<MagnifierInfo>(
    MagnifierInfo.empty,
  );

  /// Whether a magnifier is in the overlay.
  bool get isUp => _controller.overlayEntry != null;

  /// Shows the magnifier over the line of [offset], or moves it there: the
  /// finger is at [global] and the caret is at [offset].
  void follow(Offset global, int offset) {
    final context = _context();
    if (!context.mounted) return;
    final info = _infoAt(context, global, offset);
    if (info == null) return;
    if (isUp) {
      _info.value = info;
      return;
    }
    _info.value = info;
    final built = TextMagnifier.adaptiveMagnifierConfiguration.magnifierBuilder(
      context,
      _controller,
      _info,
    );
    // The desktop platforms build none.
    if (built == null) return;
    _controller.show(context: context, builder: (_) => built);
  }

  /// Takes the magnifier away.
  void hide() {
    if (!isUp) return;
    _controller.hide();
  }

  /// Takes the magnifier away, for a view that is going.
  void dispose() => _controller.hide();

  /// What the magnifier is placed from, in the root overlay's coordinates, or
  /// null while the line of [offset] is not drawn.
  MagnifierInfo? _infoAt(BuildContext context, Offset global, int offset) {
    final overlay = Overlay.of(
      context,
      rootOverlay: true,
    ).context.findRenderObject();
    final note = _noteBox();
    final caret = _caretRectAt(offset);
    if (overlay is! RenderBox ||
        !overlay.hasSize ||
        note == null ||
        !note.attached ||
        caret == null) {
      return null;
    }
    final buffer = _buffer();
    final line = buffer.lineOf(offset.clamp(0, buffer.length));
    final start = buffer.offsetOfLine(line);
    final first = _caretRectAt(start);
    final last = _caretRectAt(start + buffer.lineLengthAt(line));
    final field = note.localToGlobal(Offset.zero) & note.size;
    // A line of one row is bounded by its first and last character, so the
    // loupe stops at the text's end as a text field's does; a wrapped one
    // has no single row to say, and the note's width stands in for it.
    var bounds = Rect.fromLTRB(
      field.left,
      caret.top,
      field.right,
      caret.bottom,
    );
    if (first != null && last != null && (first.top - last.top).abs() < 1) {
      bounds = Rect.fromLTRB(
        math.min(first.left, caret.left),
        caret.top,
        math.max(last.right, caret.right),
        caret.bottom,
      );
    }
    Rect toOverlay(Rect rect) => Rect.fromPoints(
      overlay.globalToLocal(rect.topLeft),
      overlay.globalToLocal(rect.bottomRight),
    );
    return MagnifierInfo(
      globalGesturePosition: overlay.globalToLocal(global),
      caretRect: toOverlay(caret),
      currentLineBoundaries: toOverlay(bounds),
      fieldBounds: toOverlay(field),
    );
  }
}
