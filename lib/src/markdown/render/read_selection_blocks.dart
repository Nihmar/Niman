/// What the read view has to select: its blocks in order, then its
/// footnotes, whether a frame has built them or not.
library;

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_parser.dart' show Footnote;
import 'package:niman/src/markdown/drawn_text.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/code_piece_view.dart';
import 'package:niman/src/markdown/render/read_code_pieces.dart';
import 'package:niman/src/markdown/render/read_entries.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The blocks and footnotes of [ReadEntries], as they are when it is made:
/// the text may be another by the time they are read.
final class ReadSelectionBlocks {
  /// What [entries] shows, read by [_parser].
  new(ReadEntries entries, this._parser)
    : _blocks = entries.blocks,
      _pieces = entries.pieces.all,
      _buffer = entries.shown;

  final ReadParser _parser;
  final List<Block> _blocks;
  final Map<int, CodePiece> _pieces;
  final SourceBuffer? _buffer;

  late final List<Footnote> _footnotes = switch (_buffer) {
    final buffer? => _parser.footnotesOf(buffer),
    null => const [],
  };

  /// The line the [number]-th footnote is known by, one past the note's last
  /// and on: it is drawn under the note, wherever its definition is.
  static int footnoteLine(SourceBuffer buffer, int number) =>
      buffer.lineCount + number;

  /// One past the note's own last line: a block from here on is a footnote.
  int get end => _buffer == null ? 0 : _buffer.lineCount;

  /// How many there are.
  int get length => _blocks.length + _footnotes.length;

  /// The first one on [line] or after it.
  int from(int line) {
    var low = 0;
    var high = length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (lineOf(middle) < line) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low;
  }

  /// The line the [index]-th is known by.
  int lineOf(int index) => index < _blocks.length
      ? _blocks[index].startLine
      : footnoteLine(_buffer!, index - _blocks.length + 1);

  /// The [index]-th, whole, as it is copied; empty for one with no text.
  String textOf(int index) {
    final buffer = _buffer!;
    if (index >= _blocks.length) return _footnote(index - _blocks.length);
    final block = _blocks[index];
    if (block.kind == BlockKind.blank) return '';
    final piece = _pieces[index];
    if (piece == null) return copiedTextOf(_parser.of(block, buffer));
    return codeOfPiece(buffer, block, first: piece.first, last: piece.last);
  }

  String _footnote(int index) {
    final body = [
      for (final block in _parser.ofText(
        _footnotes[index].body,
        scope: _parser.scope,
      ))
        copiedTextOf(block),
    ].where((text) => text.isNotEmpty).join('\n');
    return body.isEmpty ? '${index + 1}.' : '${index + 1}.\t$body';
  }
}
