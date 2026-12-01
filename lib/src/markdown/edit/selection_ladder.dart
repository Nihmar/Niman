/// What Expand selection selects next (#1398): from a caret or a selection,
/// the smallest thing of the note's structure that holds it and is more.
///
/// The steps, each taken only when it holds the selection and is larger
/// than it: the word; the text of an inline construct — emphasis, a link,
/// a code span — and the construct whole; a table's cell; the sentence;
/// the line's text, past its marker, and the line; then, from the blocks
/// the pane holds, the block (a fenced code's content, then the fences
/// too), the lists and quotes it stands in, the heading sections that hold
/// it, and the note.
///
/// The steps of a line cost its length; the rest walk the blocks of the one
/// list, quote or section they measure, and only as far as the selection
/// needs ([BlockContainers]).
library;

import 'dart:math' as math;

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/edit/block_containers.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/line_prefix.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/sentence_range.dart';
import 'package:niman/src/markdown/live_inlines.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/table/markdown_table.dart';

export 'package:niman/src/markdown/edit/block_containers.dart' show SourceRange;

/// The structure of a note, asked for a selection.
final class SelectionLadder {
  /// The ladder of [_buffer]'s note, from its blocks [_blockOf] and the
  /// constructs [_spansOf] reads on a line; both null-safe for a note whose
  /// scan is not there yet, which climbs by lines and the note.
  new(this._buffer, {required this._blockOf, required this._spansOf})
    : _containers = BlockContainers(_buffer, _blockOf);

  final SourceBuffer _buffer;
  final Block? Function(int line) _blockOf;
  final List<LineSpan> Function(int line) _spansOf;
  final BlockContainers _containers;

  /// The selection one step up from [selection], or null at the note.
  SelectionModel? expand(SelectionModel selection) {
    final length = _buffer.length;
    final from = selection.start.clamp(0, length);
    final to = selection.end.clamp(0, length);
    final line = _buffer.lineOf(from);
    final block = _blockOf(line);
    var best = _smallest(_ofLine(line, block, from, to), from, to);
    best ??= _firstHolding(_ofBlock(block), from, to);
    if (best == null && block != null) {
      best = _firstHolding(_containers.sections(block), from, to);
    }
    best ??= (0, length) == (from, to) ? null : (0, length);
    return best == null
        ? null
        : SelectionModel(anchor: best.$1, extent: best.$2);
  }

  /// Whether [range] holds `[from, to)` and is more than it.
  bool _holds(SourceRange range, int from, int to) =>
      range.$1 <= from && range.$2 >= to && (range.$1 < from || range.$2 > to);

  /// The smallest of [ranges] that holds `[from, to)` and is more than it.
  SourceRange? _smallest(Iterable<SourceRange> ranges, int from, int to) {
    SourceRange? best;
    for (final range in ranges) {
      if (!_holds(range, from, to)) continue;
      if (best == null || range.$2 - range.$1 < best.$2 - best.$1) {
        best = range;
      }
    }
    return best;
  }

  /// The first of [ranges], each holding the one before, that holds
  /// `[from, to)` and is more than it: the walk that makes them stops there.
  SourceRange? _firstHolding(Iterable<SourceRange> ranges, int from, int to) {
    for (final range in ranges) {
      if (_holds(range, from, to)) return range;
    }
    return null;
  }

  /// What the line holding the selection offers: all of it small enough to
  /// be measured at once.
  List<SourceRange> _ofLine(int line, Block? block, int from, int to) {
    final lineStart = _buffer.offsetOfLine(line);
    final text = _buffer.lineAt(line);
    final lineEnd = lineStart + text.length;
    if (to > lineEnd) return const <SourceRange>[];
    final verbatim = verbatimQuotesOf(block);
    final body = lineBodyColumn(text, verbatim: verbatim);
    final ranges = <SourceRange>[];
    final prose = verbatim == null;
    final a = from - lineStart;
    final b = to - lineStart;
    final word = _wordAt(text, a);
    if (word != null) ranges.add((lineStart + word.$1, lineStart + word.$2));
    if (prose) {
      for (final span in _spansOf(line)) {
        ranges
          ..add((lineStart + span.start, lineStart + span.end))
          ..add((lineStart + span.innerStart, lineStart + span.innerEnd));
      }
    }
    if (block?.kind == BlockKind.table) {
      for (final (start, end) in MarkdownTable.cellRangesOf(text)) {
        final cell = text.substring(start, end);
        final left = start + cell.length - cell.trimLeft().length;
        final right = end - (cell.length - cell.trimRight().length);
        if (left < right) ranges.add((lineStart + left, lineStart + right));
      }
    } else if (prose) {
      final sentence = sentenceAround(text, a, b, bodyStart: body);
      if (sentence != null) {
        ranges.add((lineStart + sentence.$1, lineStart + sentence.$2));
      }
    }
    return ranges
      ..add((lineStart + body, lineEnd))
      ..add((lineStart, lineEnd));
  }

  /// The word at [at] of [text], the one the caret stands in or at the end
  /// of; null in a run of spaces or punctuation.
  (int, int)? _wordAt(String text, int at) {
    if (text.isEmpty) return null;
    var index = at.clamp(0, text.length);
    final onWord = index < text.length && _wordUnit(text, index);
    if (!onWord) {
      if (index == 0 || !_wordUnit(text, index - 1)) return null;
      index--;
    }
    final range = wordRangeAt(text, index);
    return range.$1 < range.$2 ? range : null;
  }

  bool _wordUnit(String text, int index) =>
      isWordChar(text.substring(index, math.min(index + 2, text.length)));

  /// What [block] offers: itself, a fenced code's content, and the lists and
  /// quotes around it, in the order they hold one another.
  Iterable<SourceRange> _ofBlock(Block? block) sync* {
    if (block == null || block.kind == BlockKind.blank) return;
    final last = block.endLine - 1;
    if (block.kind == BlockKind.fencedCode && last - block.startLine >= 2) {
      yield _fenced(block);
    }
    yield (
      _buffer.offsetOfLine(block.startLine),
      _buffer.offsetOfLine(last) + _buffer.lineLengthAt(last),
    );
    yield* _merged(_containers.lists(block), _containers.quotes(block));
  }

  /// A fenced code's lines between its fences; its closing fence, when it
  /// has one, left out.
  SourceRange _fenced(Block block) {
    final closed = _closes(_buffer.lineAt(block.endLine - 1));
    final last = closed ? block.endLine - 2 : block.endLine - 1;
    return (
      _buffer.offsetOfLine(block.startLine + 1),
      _buffer.offsetOfLine(last) + _buffer.lineLengthAt(last),
    );
  }

  bool _closes(String line) {
    final text = line.trimLeft().replaceFirst(RegExp(r'^(>\s*)+'), '');
    return text.startsWith('```') || text.startsWith('~~~');
  }

  /// Two climbs, each larger as it goes, as one: the smaller of the two
  /// heads first.
  Iterable<SourceRange> _merged(
    Iterable<SourceRange> a,
    Iterable<SourceRange> b,
  ) sync* {
    final left = a.iterator;
    final right = b.iterator;
    var hasLeft = left.moveNext();
    var hasRight = right.moveNext();
    while (hasLeft || hasRight) {
      final takeLeft =
          hasLeft &&
          (!hasRight ||
              left.current.$2 - left.current.$1 <=
                  right.current.$2 - right.current.$1);
      if (takeLeft) {
        yield left.current;
        hasLeft = left.moveNext();
      } else {
        yield right.current;
        hasRight = right.moveNext();
      }
    }
  }
}
