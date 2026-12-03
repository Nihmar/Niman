import 'dart:math' as math;

import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// What a click selects, and what a drag that goes on from it extends by.
enum DragUnit {
  /// One caret: the drag extends by characters.
  character,

  /// A double click: the word under it, and the drag extends by words.
  word,

  /// A triple click: the line, and the drag extends by lines.
  line,
}

/// The selection a mouse drag makes (#1393): from where the press went down
/// to where the pointer is, by the unit the click count chose.
///
/// A double or triple click takes its word or line at once, and that first
/// selection stays whole as the drag goes on: the end that moves snaps to
/// the word or line under the pointer, in the direction of the drag, as
/// VS Code does.
final class SourceDragSelection {
  /// The drag selection over [_buffer].
  new(this._buffer);

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  DragUnit _unit = DragUnit.character;
  int _from = 0;
  int _to = 0;

  /// The `[start, end)` the unit takes around [offset]: a word never crosses
  /// a line, and a line is its text without the terminator.
  (int, int) rangeAt(int offset, DragUnit unit) {
    final buffer = _buffer();
    switch (unit) {
      case DragUnit.character:
        return (offset, offset);
      case DragUnit.word:
        final line = buffer.lineOf(offset);
        final lineStart = buffer.offsetOfLine(line);
        final text = buffer.lineAt(line);
        final (start, end) = wordRangeAt(text, offset - lineStart);
        return (
          lineStart + math.min(start, text.length),
          lineStart + math.min(end, text.length),
        );
      case DragUnit.line:
        final line = buffer.lineOf(offset);
        final start = buffer.offsetOfLine(line);
        return (start, start + buffer.lineLengthAt(line));
    }
  }

  /// A press at [offset] begins a drag by [unit]: the range it first selects,
  /// which the drag keeps whole.
  (int, int) begin(int offset, DragUnit unit) {
    _unit = unit;
    final range = rangeAt(offset, unit);
    _from = range.$1;
    _to = range.$2;
    return range;
  }

  /// A drag from [anchor], which a Shift+click left in place: by characters.
  void beginAt(int anchor) {
    _unit = DragUnit.character;
    _from = _to = anchor;
  }

  /// The selection, as its anchor and its moving end, with the pointer at
  /// [offset].
  (int, int) extend(int offset) {
    if (_unit == DragUnit.character) return (_from, offset);
    final (start, end) = rangeAt(offset, _unit);
    if (start < _from) return (_to, start);
    if (end > _to) return (_from, end);
    return (_from, _to);
  }
}
