import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Where the sections the source view folds end: a heading's, up to the next
/// heading of its level or above, a `columns` block's (#729), a list item's,
/// up to the end of its sub-items, a fenced code or math block's, and a
/// quote's or a callout's (#1396).
///
/// `SourceFolds` is the arithmetic of what is folded; where a section ends is
/// the view's question — so the view hands in the blocks, which know where
/// every construct starts and ends, and this keeps the answers for the buffer's
/// revision. Nothing here reads the note's lines: a section is as long to find
/// as the blocks in it, not the lines, and a heading's end is found on the
/// scan's kind column, without making a block of the ones between.
final class SourceSections {
  /// The sections of [_buffer]'s note, its lines' blocks [_blockOf] as the
  /// view reads them.
  ///
  /// [_headingFrom] answers the first heading of a level or above from a line
  /// on — `(block: null)` for none, null where the scan cannot say — and
  /// [_headingBefore] the last one below a level, up to a line.
  new({
    required this._buffer,
    required this._blockOf,
    required this._headingFrom,
    required this._headingBefore,
  });

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  /// The block holding a line, as the scan behind the colours has it, or
  /// null while there is no scan.
  final Block? Function(int line) _blockOf;

  /// The first ATX heading of a level or above that starts at or after a
  /// line, or null for "cannot say".
  final ({Block? block})? Function(int line, int maxLevel) _headingFrom;

  /// The last ATX heading of a level below the given one that starts at or
  /// before a line.
  final Block? Function(int line, int belowLevel) _headingBefore;

  /// Where each section ends, as far as it has been asked, for the buffer
  /// revision [_endsRevision].
  final Map<int, int?> _ends = <int, int?>{};
  int _endsRevision = -1;

  /// The heading level of line [line], or null when it is not an ATX heading.
  int? headingLevel(int line) => _headingAt(line)?.headingLevel;

  Block? _headingAt(int line) {
    final block = _blockOf(line);
    return block != null && block.startLine == line && block.isAtxHeading
        ? block
        : null;
  }

  /// Where the range opened on [line] ends — a heading's section, a list
  /// item with what is under it, a code block, a quote — or null when [line]
  /// opens none.
  int? endOf(int line) {
    final revision = _buffer().revision;
    if (revision != _endsRevision) {
      _ends.clear();
      _endsRevision = revision;
    }
    if (_ends.containsKey(line)) return _ends[line];
    return _ends[line] = _endOf(line);
  }

  int? _endOf(int line) {
    final block = _blockOf(line);
    if (block == null || block.startLine != line) return null;
    if (block.divRole == DivRole.opensColumns) {
      return _columnsEnd(line, block.divDepth);
    }
    if (block.isAtxHeading) return _headingEnd(block);
    return switch (block.kind) {
      BlockKind.fencedCode ||
      BlockKind.math ||
      BlockKind.quote => block.endLine,
      BlockKind.listItem => _itemEnd(block),
      _ => null,
    };
  }

  /// Whether [block] ends the section of the heading of [level] at [depth]
  /// divs in: a block in fewer divs does, and a heading of its level or above
  /// in as many (a heading in more does not: a column's own).
  static bool _endsSection(Block block, int level, int depth) =>
      block.divDepth < depth ||
      (block.divDepth == depth &&
          block.isAtxHeading &&
          block.headingLevel <= level);

  /// Where the section under [heading] ends: the next heading of its level
  /// or above, or the note's end.
  int _headingEnd(Block heading) {
    final count = _buffer().lineCount;
    final depth = heading.divDepth;
    final level = heading.headingLevel;
    // Not in a column: the next heading of its level is the first on the kind
    // column from here, whatever it is in.
    if (depth == 0) {
      final found = _headingFrom(heading.endLine, level);
      if (found != null) return found.block?.startLine ?? count;
    }
    // In a column, or the scan owes the rest of the note: block by block,
    // which scans on only as far as the section goes.
    var at = heading.endLine;
    while (at < count) {
      final block = _blockOf(at);
      if (block == null || block.endLine <= at) break;
      if (_endsSection(block, level, depth)) return block.startLine;
      at = block.endLine;
    }
    return count;
  }

  /// Where the list item [item] ends: past its continuation lines and its
  /// sub-items — the blocks after it in a deeper list, and the ones in its own
  /// list that are not another item — less the blank lines it ends on.
  int _itemEnd(Block item) {
    final count = _buffer().lineCount;
    var end = item.endLine;
    var at = end;
    while (at < count) {
      final next = _blockOf(at);
      if (next == null || !_inside(next, item) || next.endLine <= at) break;
      at = next.endLine;
      if (next.kind != BlockKind.blank) end = at;
    }
    return end;
  }

  /// Whether [block], after the list item [item], belongs to it.
  static bool _inside(Block block, Block item) =>
      block.listDepth > item.listDepth ||
      (block.listDepth == item.listDepth && block.kind != BlockKind.listItem);

  /// Where the `columns` block opened on [line], [depth] divs in, ends
  /// (#729): past its closer, or at the first line outside it when its
  /// container ends it.
  int _columnsEnd(int line, int depth) {
    final count = _buffer().lineCount;
    var at = line + 1;
    while (at < count) {
      final block = _blockOf(at);
      if (block == null) break;
      if (block.divDepth <= depth) {
        return block.divRole == DivRole.closesColumns && block.divDepth == depth
            ? block.endLine
            : block.startLine;
      }
      at = block.endLine;
    }
    return count;
  }

  /// Where the range opened on [line] would fold to, when it is worth
  /// folding: a heading with two lines or more under it, the legacy editor's
  /// rule, and any other range with a line to hide.
  int? foldableEnd(int line) {
    final end = endOf(line);
    if (end == null) return null;
    // A heading and a `columns` block need two lines under them; the ranges
    // the blocks give, one.
    final opensBlock =
        _headingAt(line) == null &&
        _blockOf(line)?.divRole != DivRole.opensColumns;
    return end - line - 1 < (opensBlock ? 1 : 2) ? null : end;
  }

  /// Whether [line] opens a range [foldableEnd] would fold — what the gutter
  /// asks of every line it draws, so it looks no further than the first lines
  /// of the range: the block's own length, the next block or two, never the
  /// end of a long section.
  bool canFold(int line) {
    final block = _blockOf(line);
    if (block == null || block.startLine != line) return false;
    if (block.divRole == DivRole.opensColumns) return foldableEnd(line) != null;
    if (block.isAtxHeading) return _headingHasBody(block);
    return switch (block.kind) {
      BlockKind.fencedCode ||
      BlockKind.math ||
      BlockKind.quote => block.lineCount >= 2,
      BlockKind.listItem => block.lineCount >= 2 || _itemHasChild(block),
      _ => false,
    };
  }

  /// Whether the section under [heading] has two lines or more: the blocks
  /// after it are walked until two lines are in, or something ends it.
  bool _headingHasBody(Block heading) {
    final count = _buffer().lineCount;
    final level = heading.headingLevel;
    final depth = heading.divDepth;
    final needed = heading.startLine + 3;
    var at = heading.endLine;
    while (at < needed) {
      if (at >= count) return false;
      final block = _blockOf(at);
      if (block == null || block.endLine <= at) return false;
      if (_endsSection(block, level, depth)) return false;
      at = block.endLine;
    }
    return true;
  }

  /// Whether the list item [item] has anything after its own lines that
  /// belongs to it, apart from blank lines.
  bool _itemHasChild(Block item) {
    final count = _buffer().lineCount;
    var at = item.endLine;
    while (at < count) {
      final next = _blockOf(at);
      if (next == null || !_inside(next, item) || next.endLine <= at) {
        return false;
      }
      if (next.kind != BlockKind.blank) return true;
      at = next.endLine;
    }
    return false;
  }

  /// The first line of the innermost heading section [line] is in that can be
  /// folded — the nearest heading at or above it, else the one above that
  /// holds it, up to a heading of the first level — or null.
  int? headingAround(int line) {
    var below = 7;
    while (below > 1) {
      final heading = _headingBefore(line, below);
      if (heading == null) return null;
      below = heading.headingLevel;
      final end = foldableEnd(heading.startLine);
      if (end != null && end > line) return heading.startLine;
    }
    return null;
  }
}
