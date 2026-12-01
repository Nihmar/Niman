/// The containers a block stands in, as source ranges: the lists, the
/// quotes and the heading sections that hold it, innermost first — what
/// Expand selection climbs past a block (#1398).
///
/// Read off the blocks the pane already holds (`BlockIndex.blockAt` is a
/// binary search), a block at a time and only as far as the caller climbs:
/// the note is never scanned again, and a walk goes on only through the
/// blocks of the one list, quote or section it measures.
library;

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// A range of the note: `(start, end)` source offsets.
typedef SourceRange = (int, int);

/// The containers of the blocks of [_buffer], from the blocks [_blockOf]
/// answers.
final class BlockContainers {
  /// The containers of the blocks [_blockOf] gives for [_buffer]'s lines.
  new(this._buffer, this._blockOf);

  final SourceBuffer _buffer;
  final Block? Function(int line) _blockOf;

  Block? _before(Block block) =>
      block.startLine <= 0 ? null : _blockOf(block.startLine - 1);

  Block? _after(Block block) =>
      block.endLine >= _buffer.lineCount ? null : _blockOf(block.endLine);

  /// Lines `[first, last]`, whole.
  SourceRange _lines(int first, int last) => (
    _buffer.offsetOfLine(first),
    _buffer.offsetOfLine(last) + _buffer.lineLengthAt(last),
  );

  bool _blank(Block block) => block.kind == BlockKind.blank;

  /// The list items [block] stands in, innermost first, each with its
  /// sub-items and what goes on with it; at last the whole list.
  Iterable<SourceRange> lists(Block block) sync* {
    if (block.listDepth < 0) return;
    final opener = _itemOf(block);
    if (opener == null) return;
    var item = opener;
    while (true) {
      yield _subtree(item);
      final parent = _parentItem(item);
      if (parent == null) break;
      item = parent;
    }
    yield _wholeList(item);
  }

  /// The item [block] is in: itself for the block that opens one, else the
  /// closest one before it at its depth.
  Block? _itemOf(Block block) {
    if (block.kind == BlockKind.listItem) return block;
    for (var at = _before(block); at != null; at = _before(at)) {
      if (at.kind == BlockKind.listItem && at.listDepth <= block.listDepth) {
        return at;
      }
      if (at.listDepth < 0 && !_blank(at)) return null;
    }
    return null;
  }

  /// The item that holds [item]: the closest one before it at a lesser depth.
  Block? _parentItem(Block item) {
    if (item.listDepth <= 0) return null;
    for (var at = _before(item); at != null; at = _before(at)) {
      if (at.kind == BlockKind.listItem && at.listDepth < item.listDepth) {
        return at;
      }
      if (at.listDepth < 0 && !_blank(at)) return null;
    }
    return null;
  }

  /// [item], its sub-items and the blocks that go on with it, without the
  /// blank lines after them.
  SourceRange _subtree(Block item) {
    var last = item.endLine - 1;
    for (var at = _after(item); at != null; at = _after(at)) {
      if (_blank(at)) continue;
      final inside =
          at.listDepth > item.listDepth ||
          (at.listDepth == item.listDepth && at.kind != BlockKind.listItem);
      if (!inside) break;
      last = at.endLine - 1;
    }
    return _lines(item.startLine, last);
  }

  /// The list a top-level [item] is in: its siblings before and after it,
  /// with the blank lines between them.
  SourceRange _wholeList(Block item) {
    var first = item;
    for (
      var at = _beforeNonBlank(first);
      at != null;
      at = _beforeNonBlank(at)
    ) {
      if (at.listDepth < 0) break;
      first = at;
    }
    var last = item.endLine - 1;
    for (
      var at = _afterNonBlank(item);
      at != null && at.listDepth >= 0;
      at = _afterNonBlank(at)
    ) {
      last = at.endLine - 1;
    }
    return _lines(first.startLine, last);
  }

  Block? _beforeNonBlank(Block block) {
    var at = _before(block);
    while (at != null && _blank(at)) {
      at = _before(at);
    }
    return at;
  }

  Block? _afterNonBlank(Block block) {
    var at = _after(block);
    while (at != null && _blank(at)) {
      at = _after(at);
    }
    return at;
  }

  /// The quotes [block] stands in, innermost first: the lines around it
  /// that are in as many quotes as it is, then in one fewer.
  Iterable<SourceRange> quotes(Block block) sync* {
    for (var depth = block.quoteDepth; depth > 0; depth--) {
      var first = block.startLine;
      for (
        var at = _before(block);
        at != null && at.quoteDepth >= depth;
        at = _before(at)
      ) {
        first = at.startLine;
      }
      var last = block.endLine - 1;
      for (
        var at = _after(block);
        at != null && at.quoteDepth >= depth;
        at = _after(at)
      ) {
        last = at.endLine - 1;
      }
      yield _lines(first, last);
    }
  }

  /// The heading sections that hold [block], innermost first: the one a
  /// heading opens, then the one of the heading above it, as far as there
  /// are any. A section runs to the next heading of its level or above.
  Iterable<SourceRange> sections(Block block) sync* {
    var heading = block.kind == BlockKind.heading
        ? block
        : _headingBefore(block);
    while (heading != null) {
      yield _section(heading);
      heading = _headingAbove(heading);
    }
  }

  /// The closest heading before [block].
  Block? _headingBefore(Block block) {
    for (var at = _before(block); at != null; at = _before(at)) {
      if (at.kind == BlockKind.heading && at.divDepth <= block.divDepth) {
        return at;
      }
    }
    return null;
  }

  /// The closest heading before [heading] of a lesser level.
  Block? _headingAbove(Block heading) {
    for (var at = _before(heading); at != null; at = _before(at)) {
      if (at.kind == BlockKind.heading &&
          at.headingLevel < heading.headingLevel &&
          at.divDepth <= heading.divDepth) {
        return at;
      }
    }
    return null;
  }

  /// The section [heading] opens, without the blank lines at its end.
  SourceRange _section(Block heading) {
    var end = _buffer.lineCount;
    for (var at = _after(heading); at != null; at = _after(at)) {
      if (at.divDepth < heading.divDepth ||
          (at.kind == BlockKind.heading &&
              at.headingLevel <= heading.headingLevel &&
              at.divDepth == heading.divDepth)) {
        end = at.startLine;
        break;
      }
    }
    var last = end - 1;
    while (last > heading.startLine && _buffer.lineAt(last).trim().isEmpty) {
      last--;
    }
    return _lines(heading.startLine, last);
  }
}
