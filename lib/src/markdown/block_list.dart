/// A note's blocks, kept in chunks that a copy shares, each chunk with the
/// lines it has moved by.
///
/// The block scanner's list, and the one it hands out: two costs of a flat
/// list were a note's length where they should have been an edit's
/// (`docs/records/huge-notes.md`), on the 246 MB note of 2 M blocks:
///
/// * **A copy.** The read pane takes the editor's blocks when it opens, and
///   the list was copied whole: 13–50 ms.
/// * **A move.** An Enter moves every block after it down a line. The
///   scanner owed that move rather than making it, but a reader that wanted
///   the whole list paid it: 50–110 ms on the frame that opened the pane
///   after an Enter in the middle of the note.
///
/// So the blocks live in chunks of about [BlockList.chunkSize], and each
/// chunk carries a shift: the lines every block in it has moved since it was
/// stored. Moving everything past an index adds to the shifts of the chunks
/// after it and moves the blocks of one chunk — O(chunks + chunk), about
/// 3 000 steps for 2 M blocks. A copy takes the chunks and their shifts, and
/// the two share every chunk until one writes to it, which copies that one
/// first (the scheme `LineStore` uses for a note's lines).
///
/// The chunks store their blocks packed ([BlockChunk], #1196): a million blocks
/// as `Block` objects were 98 MB. To everyone else it is a `List<Block>`
/// that cannot be changed: a block read is made from its chunk's columns, moved
/// by the chunk's shift — a new object each time, so a reader that asks twice
/// keeps what it got, and one that walks the list for a few blocks asks the
/// chunks for those alone (`matching`, `divBlocks`, `fenceQuoteBlocks`).
library;

import 'dart:collection';

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_chunk.dart';

/// Chunked blocks with per-chunk shifts, shared by copies until written.
final class BlockList with ListMixin<Block> implements List<Block> {
  /// Holds [blocks].
  new([List<Block> blocks = const <Block>[]]) {
    for (var at = 0; at < blocks.length; at += chunkSize) {
      final end = at + chunkSize < blocks.length
          ? at + chunkSize
          : blocks.length;
      _chunks.add(BlockChunk.of(blocks, at, end));
      _shifts.add(0);
      _owned.add(true);
    }
    _restart();
  }

  /// A list holding what [other] holds now, apart from it: a write to either
  /// is not seen by the other. O(chunks).
  new sharing(BlockList other) : _length = other._length {
    _chunks.addAll(other._chunks);
    _shifts.addAll(other._shifts);
    _starts = List<int>.of(other._starts);
    _owned.addAll(List<bool>.filled(other._owned.length, false));
    other._owned.fillRange(0, other._owned.length, false);
  }

  /// How many blocks a chunk is cut to, and half of what it may grow to
  /// before it is cut again.
  static const int chunkSize = 1024;

  final List<BlockChunk> _chunks = <BlockChunk>[];

  /// The lines each chunk's blocks have moved since they were stored.
  final List<int> _shifts = <int>[];

  /// Whether this list may write to chunk *c* in place: false for a chunk it
  /// shares with a copy.
  final List<bool> _owned = <bool>[];

  /// The quote blocks that hold a `:::` line, where they are, in order: the
  /// chunks that hold none are not walked, and the blocks of the others that
  /// are not such quotes are not made.
  Iterable<Block> get fenceQuoteBlocks sync* {
    for (var at = 0; at < _chunks.length; at++) {
      final chunk = _chunks[at];
      if (chunk.fenceQuoteCount == 0) continue;
      final shift = _shifts[at];
      for (var local = 0; local < chunk.length; local++) {
        if (chunk.kindAt(local) == BlockKind.quote &&
            chunk.holdsFenceAt(local)) {
          yield chunk.blockAt(local, shift);
        }
      }
    }
  }

  /// How many fence lines of fenced divs the list holds (#729).
  int get divCount {
    var count = 0;
    for (final chunk in _chunks) {
      count += chunk.divCount;
    }
    return count;
  }

  /// The indices of the fence lines of fenced divs, in order: the chunks
  /// that hold none are not walked.
  Iterable<int> get divIndices sync* {
    for (var at = 0; at < _chunks.length; at++) {
      final chunk = _chunks[at];
      if (chunk.divCount == 0) continue;
      for (var local = 0; local < chunk.length; local++) {
        if (chunk.kindAt(local) == BlockKind.div) yield _starts[at] + local;
      }
    }
  }

  /// The fence lines of fenced divs, where they are, in order: the chunks
  /// that hold none are not walked, and the blocks of the others that are not
  /// fence lines are not made.
  Iterable<Block> get divBlocks sync* {
    for (var at = 0; at < _chunks.length; at++) {
      final chunk = _chunks[at];
      if (chunk.divCount == 0) continue;
      final shift = _shifts[at];
      for (var local = 0; local < chunk.length; local++) {
        if (chunk.kindAt(local) == BlockKind.div) {
          yield chunk.blockAt(local, shift);
        }
      }
    }
  }

  /// Where each chunk starts, and the length after the last.
  List<int> _starts = <int>[0];

  /// The chunk the last read landed in.
  int _cursor = 0;

  int _length = 0;

  @override
  int get length => _length;

  @override
  Block operator [](int index) {
    RangeError.checkValidIndex(index, this, 'index', _length);
    final chunk = _chunkOf(index);
    return _chunks[chunk].blockAt(index - _starts[chunk], _shifts[chunk]);
  }

  /// The blocks [test] accepts, where they are, in order.
  ///
  /// A block is made to be asked about, with its lines where they are now,
  /// so each one [test] sees costs an object: [kind] spares that for the
  /// blocks of another kind, which are skipped on the chunk's own column. A
  /// reader after the headings of 2 M blocks makes a block per heading, not
  /// one per block.
  Iterable<Block> matching(
    bool Function(Block block) test, {
    BlockKind? kind,
  }) sync* {
    for (var at = 0; at < _chunks.length; at++) {
      final chunk = _chunks[at];
      final shift = _shifts[at];
      for (var local = 0; local < chunk.length; local++) {
        if (kind != null && chunk.kindAt(local) != kind) continue;
        final block = chunk.blockAt(local, shift);
        if (test(block)) yield block;
      }
    }
  }

  /// The first block of [kind] that starts at or after [line] and [test]
  /// accepts, or null: what a reader after the next heading of a section asks
  /// (#1396).
  ///
  /// Read off the chunks' kind column from the block [line] is at, so the
  /// blocks of other kinds in between cost no object, and the walk is the
  /// number of blocks between, never the lines.
  Block? firstFrom(int line, BlockKind kind, bool Function(Block block) test) {
    var low = 0;
    var high = _length;
    while (low < high) {
      final mid = (low + high) >> 1;
      if (this[mid].startLine < line) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    if (low >= _length) return null;
    for (var at = _chunkOf(low); at < _chunks.length; at++) {
      final chunk = _chunks[at];
      final shift = _shifts[at];
      for (
        var local = low > _starts[at] ? low - _starts[at] : 0;
        local < chunk.length;
        local++
      ) {
        if (chunk.kindAt(local) != kind) continue;
        final block = chunk.blockAt(local, shift);
        if (test(block)) return block;
      }
    }
    return null;
  }

  /// The last block of [kind] that starts at or before [line] and [test]
  /// accepts, or null: [firstFrom], looking back.
  Block? lastUpTo(int line, BlockKind kind, bool Function(Block block) test) {
    var low = 0;
    var high = _length;
    while (low < high) {
      final mid = (low + high) >> 1;
      if (this[mid].startLine <= line) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    final last = low - 1;
    if (last < 0) return null;
    for (var at = _chunkOf(last); at >= 0; at--) {
      final chunk = _chunks[at];
      final shift = _shifts[at];
      final top = last - _starts[at];
      for (
        var local = top < chunk.length ? top : chunk.length - 1;
        local >= 0;
        local--
      ) {
        if (chunk.kindAt(local) != kind) continue;
        final block = chunk.blockAt(local, shift);
        if (test(block)) return block;
      }
    }
    return null;
  }

  // Changed only through [shiftFrom] and [splice]: a reader holds a copy, and
  // a copy that could be written as a list would be a second way in.
  @override
  void operator []=(int index, Block value) =>
      throw UnsupportedError('A block list is changed by splice');

  @override
  set length(int newLength) =>
      throw UnsupportedError('A block list is changed by splice');

  /// Moves every block from [index] on [delta] lines down (up, when
  /// negative). O(chunks + chunk).
  void shiftFrom(int index, int delta) {
    if (delta == 0 || index >= _length) return;
    var chunk = _chunkOf(index);
    final local = index - _starts[chunk];
    if (local > 0) {
      // The chunk the index falls inside: its blocks from there on move, the
      // ones before stay where its shift already puts them.
      _own(chunk);
      _chunks[chunk].shiftFrom(local, delta);
      chunk++;
    }
    for (; chunk < _chunks.length; chunk++) {
      _shifts[chunk] += delta;
    }
  }

  /// Replaces the blocks `[start, end)` with [blocks], which are where they
  /// are now. O(the blocks written + the chunks).
  void splice(int start, int end, List<Block> blocks) {
    RangeError.checkValidRange(start, end, _length);
    if (start == end && blocks.isEmpty) return;
    final first = start == _length ? _chunks.length - 1 : _chunkOf(start);
    final last = end == start
        ? first
        : end == _length
        ? _chunks.length - 1
        : _chunkOf(end - 1);
    final from = start - _starts[first];
    final to = end - _starts[last];
    final firstShift = _shifts[first];
    final lastShift = _shifts[last];
    // The chunks the splice runs through are written anew, with no shift of
    // their own: the blocks kept from them are moved to where they are.
    final head = _chunks[first];
    final tail = _chunks[last];
    final touched = <Block>[
      for (var at = 0; at < from; at++) head.blockAt(at, firstShift),
      ...blocks,
      for (var at = to; at < tail.length; at++) tail.blockAt(at, lastShift),
    ];
    final cut = <BlockChunk>[];
    if (touched.length <= 2 * chunkSize) {
      if (touched.isNotEmpty) cut.add(BlockChunk.of(touched));
    } else {
      for (var at = 0; at < touched.length; at += chunkSize) {
        final stop = at + chunkSize < touched.length
            ? at + chunkSize
            : touched.length;
        cut.add(BlockChunk.of(touched, at, stop));
      }
    }
    _chunks.replaceRange(first, last + 1, cut);
    _shifts.replaceRange(first, last + 1, List<int>.filled(cut.length, 0));
    _owned.replaceRange(first, last + 1, List<bool>.filled(cut.length, true));
    _restart();
  }

  /// Makes chunk [chunk] this list's own, copying it if a copy shares it.
  void _own(int chunk) {
    if (_owned[chunk]) return;
    _chunks[chunk] = _chunks[chunk].toOwn();
    _owned[chunk] = true;
  }

  /// The chunk block [index] is in: the last read's, or its neighbour's —
  /// a walk down the list — or found by the chunk starts.
  int _chunkOf(int index) {
    final chunk = _cursor;
    if (index >= _starts[chunk]) {
      if (index < _starts[chunk + 1]) return chunk;
      if (chunk + 2 < _starts.length && index < _starts[chunk + 2]) {
        return _cursor = chunk + 1;
      }
    }
    var low = 0;
    var high = _chunks.length - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      if (_starts[middle] <= index) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return _cursor = low;
  }

  /// Recomputes the chunk starts after the chunks changed, O(chunks).
  void _restart() {
    if (_chunks.isEmpty) {
      _chunks.add(BlockChunk.of(const <Block>[]));
      _shifts.add(0);
      _owned.add(true);
    }
    final starts = List<int>.filled(_chunks.length + 1, 0);
    for (var at = 0; at < _chunks.length; at++) {
      starts[at + 1] = starts[at] + _chunks[at].length;
    }
    _starts = starts;
    _length = starts.last;
    _cursor = 0;
  }
}
