/// The long blocks of the read view, cut into pieces the sliver lays out one by
/// one.
library;

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Where in a longer block a piece of it is: a code block's first carries the
/// opening fence and its last the closing one; and the whole block, which a
/// code piece's copy button copies (#541) and a table's columns are measured
/// over.
typedef BlockPiece = ({bool first, bool last, Block whole});

/// Which entries of the read view's block list are pieces of a longer block: a
/// code block, or a table.
///
/// A block is the sliver's unit of layout, laid out whole the moment any of it
/// scrolls into view: a fence of 12 000 lines — a log pasted in, or a note
/// whose fence never closes — took 74 s for that one frame (0.0.9 stress
/// test). Pieces are laid out as the viewport reaches them, like any other
/// block.
final class ReadPieces {
  /// The lines a code block is drawn in pieces of, past twice as many.
  static const int codeLines = 200;

  /// The lines a table is drawn in pieces of, past twice as many: a row is a
  /// paragraph a cell.
  static const int tableLines = 25;

  /// Which entries of the block list are pieces of a longer block, and where in
  /// it; other blocks have another map.
  Map<int, BlockPiece> get all => _pieces;
  Map<int, BlockPiece> _pieces = const {};

  /// Whether any entry is a piece.
  bool get isNotEmpty => _pieces.isNotEmpty;

  /// Entry [index]'s place in the block it is a piece of, or null when it is a
  /// block of its own.
  BlockPiece? operator [](int index) => _pieces[index];

  /// Forgets every piece.
  void clear() => _pieces = const {};

  /// [blocks] of [buffer], every long one cut into pieces, each an entry of its
  /// own; the tables only when [tables] says so.
  List<Block> pieced(
    List<Block> blocks,
    SourceBuffer buffer, {
    required bool tables,
  }) {
    clear();
    if (!blocks.any(isLong)) return blocks;
    final pieces = <int, BlockPiece>{};
    final out = <Block>[];
    for (final block in blocks) {
      final table = block.kind == BlockKind.table;
      if (!isLong(block) ||
          table && (!tables || _holdsWidgets(block, buffer))) {
        out.add(block);
        continue;
      }
      final lines = table ? tableLines : codeLines;
      for (var at = block.startLine; at < block.endLine; at += lines) {
        final end = at + lines < block.endLine ? at + lines : block.endLine;
        pieces[out.length] = (
          first: at == block.startLine,
          last: end == block.endLine,
          whole: block,
        );
        out.add(
          Block(
            kind: block.kind,
            startLine: at,
            endLine: end,
            quoteDepth: block.quoteDepth,
            listDepth: block.listDepth,
            fenceInfo: block.fenceInfo,
            footnote: block.footnote,
            divDepth: block.divDepth,
          ),
        );
      }
    }
    if (pieces.isEmpty) return blocks;
    _pieces = pieces;
    return out;
  }

  /// Whether [block] is long enough to be cut into pieces.
  static bool isLong(Block block) => switch (block.kind) {
    BlockKind.fencedCode ||
    BlockKind.indentedCode => block.lineCount > 2 * codeLines,
    BlockKind.table => block.lineCount > 2 * tableLines,
    _ => false,
  };

  /// Whether a cell of table [block] may hold a formula or a picture. Only the
  /// cells laid out can say how wide one is, so the columns of such a table are
  /// not known from its text: it is drawn whole.
  static bool _holdsWidgets(Block block, SourceBuffer buffer) {
    for (var line = block.startLine; line < block.endLine; line++) {
      if (_widget.hasMatch(buffer.lineAt(line))) return true;
    }
    return false;
  }

  static final RegExp _widget = RegExp(r'!\[|\$(?:[^$|]|\\\|)+\$');
}
