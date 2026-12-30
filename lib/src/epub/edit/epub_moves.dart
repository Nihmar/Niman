/// Where a place of a chapter went when its text was edited (#1536).
///
/// A place is what a link, a highlight or the reading position of a book
/// names: a line of the chapter, and for a passage the characters of the
/// block that starts there, in the text it is drawn as (`epub_moves_blocks`).
/// From the chapter's text before and after an edit this answers where any of
/// them is now, or that it is gone, and what the passage's quote reads now.
///
/// - Blocks that read the same are the same block, wherever they moved to
///   (`alignBlocks`); between them, the blocks that changed are laid end to
///   end, old and new, and `keptRuns` says where each character went
///   (`MoveGroup`), so a paragraph split, two joined and one changed in
///   the middle are all the same thing.
/// - A passage covers what was typed inside it and what took the place of
///   what it held; what was typed at its edges is outside it. A passage is
///   gone when nothing of its words is left (a third of its letters).
/// - A passage that a split cuts in two is a mark of the first piece's
///   paragraph quoting all of it, as a selection over several paragraphs
///   is: its words are not lost for a line break. One that two paragraphs
///   joined is a mark of the one paragraph.
/// - A mark with no characters quotes a paragraph, or a run of them: its
///   quote is found in the old text, and moved as a passage is.
/// - A mark whose characters are not the words it quotes in the old text
///   (it was made against another text) is found by its quote when the old
///   text has it once, and left alone otherwise ([MoveKind.unknown]). Which
///   also makes moving a mark twice no move: found by its words, it is
///   found again where it was.
///
/// Plain data: made in an isolate, sent back, asked many times.
library;

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';
import 'package:niman/src/epub/edit/epub_moves_group.dart';
import 'package:niman/src/epub/edit/epub_quote_key.dart';
import 'package:niman/src/epub/edit/epub_quote_match.dart';

/// What became of a place.
enum MoveKind {
  /// Nothing: the place and the words are as they were.
  kept,

  /// The place moved, the words are the same.
  moved,

  /// The words of the passage changed: its quote reads another text.
  edited,

  /// The passage is not in the chapter any more.
  gone,

  /// The place does not say what it is: its characters are not the words it
  /// quotes, and the old text does not have them once. Left alone.
  unknown,
}

/// A place of a chapter, after an edit.
final class PlaceMove {
  /// What became of the place: where it is now.
  const new(
    this.kind, {
    required this.line,
    this.chars,
    this.quote,
    this.quoteKept = false,
  });

  /// What became of it.
  final MoveKind kind;

  /// The line of the chapter now; the place's own when it is [MoveKind.gone]
  /// or [MoveKind.unknown].
  final int line;

  /// The characters now; null for a place that names none.
  final ({int start, int end})? chars;

  /// What the passage's quote reads now, as a quote is written; null when it
  /// is the same words.
  final String? quote;

  /// Whether the passage's words changed and its quote was left as it is: the
  /// quote says more or less than the passage (a title above it, a comment
  /// under it, words left out) and so is the user's, never written over.
  final bool quoteKept;

  /// Whether the place is written differently.
  bool get changes => kind == MoveKind.moved || kind == MoveKind.edited;

  @override
  String toString() => 'PlaceMove(${kind.name}, $line, $chars, $quote)';
}

/// The passage of the old text a place stands for: pieces of old blocks.
typedef _Piece = ({int block, int start, int end});

/// Every block that changed, old and new together: the words of a paragraph
/// that went to another stretch of the chapter, past a block that stayed,
/// are found here when they are not in the stretch they left.
final class _Pool {
  const new(this.group, this.slotOf);

  final MoveGroup group;

  /// The slot of each old block in [group]; -1 for one that stayed.
  final List<int> slotOf;
}

/// The most text, old and new, a pool is made of.
const int _poolLimit = 200000;

_Pool? _poolOf(
  List<DrawnBlock> oldBlocks,
  List<DrawnBlock> newBlocks,
  List<int> kept,
  List<BlockAlign> entries,
) {
  final keptNew = {
    for (final e in entries)
      if (e.kind == AlignKind.kept) e.newIndex,
  };
  final gone = [
    for (var i = 0; i < oldBlocks.length; i++)
      if (kept[i] < 0) i,
  ];
  final came = [
    for (var j = 0; j < newBlocks.length; j++)
      if (!keptNew.contains(j)) j,
  ];
  if (gone.isEmpty || came.isEmpty) return null;
  var size = 0;
  for (final i in gone) {
    size += oldBlocks[i].text.length;
  }
  for (final j in came) {
    size += newBlocks[j].text.length;
  }
  if (size > _poolLimit) return null;
  final slotOf = List<int>.filled(oldBlocks.length, -1);
  for (final (slot, block) in gone.indexed) {
    slotOf[block] = slot;
  }
  return _Pool(
    MoveGroup(
      gone,
      came,
      [for (final i in gone) oldBlocks[i].text],
      [for (final j in came) newBlocks[j].text],
    ),
    slotOf,
  );
}

/// Where the places of a chapter went.
final class ChapterMoves {
  new _(
    this._old,
    this._new,
    this._keptOf,
    this._groupOf,
    this._slotOf,
    this._groups,
    this._pairedNew,
    this._pool, {
    required this.unchanged,
  });

  /// The moves from the text [oldMarkdown] to [newMarkdown], two texts of one
  /// chapter as the editor converts it.
  factory between(String oldMarkdown, String newMarkdown) {
    if (oldMarkdown == newMarkdown) return identity;
    final oldBlocks = drawnBlocksOf(oldMarkdown);
    final newBlocks = drawnBlocksOf(newMarkdown);
    final entries = alignBlocks(
      [for (final b in oldBlocks) AlignBlock.of(b.text, key: b.key)],
      [for (final b in newBlocks) AlignBlock.of(b.text, key: b.key)],
    );
    final kept = List<int>.filled(oldBlocks.length, -1);
    final paired = List<int>.filled(oldBlocks.length, -1);
    final groupOf = List<int>.filled(oldBlocks.length, -1);
    final slotOf = List<int>.filled(oldBlocks.length, -1);
    final groups = <MoveGroup>[];
    var oldIn = <int>[];
    var newIn = <int>[];
    var lastChanged = false;
    var stretches = 0;
    void flush() {
      if (oldIn.isEmpty && newIn.isEmpty) return;
      stretches++;
      if (oldIn.isNotEmpty && newIn.isNotEmpty) {
        for (final (slot, block) in oldIn.indexed) {
          groupOf[block] = groups.length;
          slotOf[block] = slot;
        }
        groups.add(
          MoveGroup(
            oldIn,
            newIn,
            [for (final i in oldIn) oldBlocks[i].text],
            [for (final i in newIn) newBlocks[i].text],
          ),
        );
      }
      oldIn = <int>[];
      newIn = <int>[];
    }

    for (final entry in entries) {
      switch (entry.kind) {
        case AlignKind.kept:
          kept[entry.oldIndex] = entry.newIndex;
          if (!entry.moved) {
            flush();
            lastChanged = false;
          }
        case AlignKind.changed:
          // Two blocks changed one after the other are two stretches.
          if (lastChanged) flush();
          oldIn.add(entry.oldIndex);
          newIn.add(entry.newIndex);
          paired[entry.oldIndex] = entry.newIndex;
          lastChanged = true;
        case AlignKind.removed:
          oldIn.add(entry.oldIndex);
          lastChanged = false;
        case AlignKind.added:
          newIn.add(entry.newIndex);
          lastChanged = false;
      }
    }
    flush();
    return ChapterMoves._(
      oldBlocks,
      newBlocks,
      kept,
      groupOf,
      slotOf,
      groups,
      paired,
      stretches > 1 ? _poolOf(oldBlocks, newBlocks, kept, entries) : null,
      unchanged: false,
    );
  }

  /// `between` made on another isolate: a chapter is long, and what is read
  /// of it is the whole.
  static Future<ChapterMoves> compute(String oldMarkdown, String newMarkdown) =>
      runApart(() => ChapterMoves.between(oldMarkdown, newMarkdown));

  /// No edit: every place is where it was.
  static final ChapterMoves identity = ChapterMoves._(
    const <DrawnBlock>[],
    const <DrawnBlock>[],
    const <int>[],
    const <int>[],
    const <int>[],
    const <MoveGroup>[],
    const <int>[],
    null,
    unchanged: true,
  );

  /// Whether the chapter's text is the same: nothing moves.
  final bool unchanged;

  final List<DrawnBlock> _old;
  final List<DrawnBlock> _new;
  final List<int> _keptOf;
  final List<int> _groupOf;
  final List<int> _slotOf;
  final List<MoveGroup> _groups;
  final List<int> _pairedNew;
  final _Pool? _pool;

  /// The blocks as quotes compare them, read once for all the marks of a
  /// chapter.
  late final List<QuoteKey> _oldKeys = [
    for (final block in _old) QuoteKey.of(block.text),
  ];
  late final List<QuoteKey> _newKeys = [
    for (final block in _new) QuoteKey.of(block.text),
  ];

  /// Where the place at [line] — and [chars] of its block, and [quote] when
  /// it has one — of the old text is now.
  PlaceMove move(int line, {({int start, int end})? chars, String quote = ''}) {
    if (unchanged) return PlaceMove(MoveKind.kept, line: line, chars: chars);
    final at = _blockAt(_old, line);
    if (at < 0) return PlaceMove(MoveKind.unknown, line: line, chars: chars);
    final key = QuoteKey.of(quote).text;
    if (chars != null && _followed(line, chars, quote)) {
      return PlaceMove(MoveKind.kept, line: line, chars: chars);
    }
    final pieces = _piecesOf(at, chars, key, quote);
    if (pieces == null) {
      return PlaceMove(MoveKind.unknown, line: line, chars: chars);
    }
    if (pieces.isEmpty) return _moveLine(at, line, chars);
    return _movePassage(at, line, chars, pieces, key);
  }

  /// The line of the new text the reader should be left at for [line] of the
  /// old: where it went, or — for a paragraph that is gone — where what came
  /// after it is.
  int nearestLine(int line) {
    if (unchanged) return line;
    final near = _nearest(line);
    if (near == null) return 0;
    final (:block, :from) = near;
    return switch (from) {
      0 => _lineIn(block, line - _old[_blockAt(_old, line)].startLine),
      > 0 => _new[block].startLine,
      _ => _new[block].endLine - 1,
    };
  }

  /// The paragraph of the new text [nearestLine] is in: its first line, and
  /// what it is drawn as. Null when nothing of the old text is left.
  ({int line, String text})? nearestBlock(int line) {
    final near = unchanged ? null : _nearest(line);
    if (near == null) return null;
    final block = _new[near.block];
    return (line: block.startLine, text: block.text);
  }

  /// The words of the old text at [chars] of the paragraph at [line], as a
  /// quote compares them; null when it has no such characters.
  String? oldWords(int line, ({int start, int end}) chars) {
    final at = _blockAt(_old, line);
    if (at < 0) return null;
    final text = _old[at].text;
    if (chars.start < 0 ||
        chars.start >= chars.end ||
        chars.end > text.length) {
      return null;
    }
    return QuoteKey.of(text.substring(chars.start, chars.end)).text;
  }

  /// The new block nearest to [line] of the old text, and which way it was
  /// found: `from` is 0 for the block's own, 1 for the one of a block after
  /// it, -1 for the one of a block before it.
  ({int block, int from})? _nearest(int line) {
    if (_new.isEmpty) return null;
    final at = _blockAt(_old, line);
    if (at < 0) return null;
    final home = _homeOf(at);
    if (home >= 0) return (block: home, from: 0);
    for (var next = at + 1; next < _old.length; next++) {
      final found = _homeOf(next);
      if (found >= 0) return (block: found, from: 1);
    }
    for (var before = at - 1; before >= 0; before--) {
      final found = _homeOf(before);
      if (found >= 0) return (block: found, from: -1);
    }
    return null;
  }

  /// Whether a mark was made against the new text, or followed already: its
  /// characters are its words there, and more so than here. The same notes
  /// asked again move nothing twice, whether the quote is the passage or the
  /// user's own (a quote left as it was reads the old text better than the
  /// new, but the characters followed it: they read the new one better).
  bool _followed(int line, ({int start, int end}) chars, String quote) {
    if (QuoteKey.of(quote).text.isEmpty) return false;
    final now = _blockAt(_new, line);
    final before = _blockAt(_old, line);
    if (now < 0 || before < 0) return false;
    if (!_believed(_new[now].text, chars, quote)) return false;
    return !_believed(_old[before].text, chars, quote) ||
        _score(_new[now].text, chars, quote) >
            _score(_old[before].text, chars, quote);
  }

  static double _score(
    String text,
    ({int start, int end}) chars,
    String quote,
  ) => quoteScore(text.substring(chars.start, chars.end), quote);

  /// Whether the characters [chars] of [text] are what [quote] says.
  static bool _believed(
    String text,
    ({int start, int end}) chars,
    String quote,
  ) =>
      chars.start >= 0 &&
      chars.start < chars.end &&
      chars.end <= text.length &&
      quoteBelieves(text.substring(chars.start, chars.end), quote);

  PlaceMove _moveLine(int at, int line, ({int start, int end})? chars) {
    final home = _homeOf(at);
    if (home < 0) return PlaceMove(MoveKind.gone, line: line, chars: chars);
    final moved = _lineIn(home, line - _old[at].startLine);
    return PlaceMove(
      moved == line ? MoveKind.kept : MoveKind.moved,
      line: moved,
    );
  }

  PlaceMove _movePassage(
    int at,
    int line,
    ({int start, int end})? chars,
    List<_Piece> pieces,
    String quoteKey,
  ) {
    final span = _sameWords(pieces) ?? _spanOf(pieces);
    if (span == null) {
      return PlaceMove(MoveKind.gone, line: line, chars: chars);
    }
    final oldWords = QuoteKey.of(_textOf(_old, pieces)).text;
    final newWords = QuoteKey.of(_newTextOf(span)).text;
    final sameBlock = span.start.block == span.end.block;
    final moved = _lineIn(
      span.start.block,
      pieces.first.block == at ? line - _old[at].startLine : 0,
    );
    final now = chars == null || !sameBlock
        ? null
        : (start: span.start.offset, end: span.end.offset);
    final edited = oldWords != newWords;
    // The quote is rewritten only when it is exactly the old passage.
    final exact = quoteKey.isEmpty || quoteKey == oldWords;
    final kind = edited
        ? MoveKind.edited
        : (moved != line || now != chars ? MoveKind.moved : MoveKind.kept);
    return PlaceMove(
      kind,
      line: moved,
      chars: now,
      quote: edited && exact ? newWords : null,
      quoteKept: edited && !exact,
    );
  }

  /// The passage the place stands for, as pieces of old blocks; null when it
  /// cannot be told; empty when it names no passage.
  List<_Piece>? _piecesOf(
    int at,
    ({int start, int end})? chars,
    String key,
    String quote,
  ) {
    final text = _old[at].text;
    if (chars != null) {
      final fits =
          chars.start >= 0 &&
          chars.start < chars.end &&
          chars.end <= text.length;
      // The characters are believed unless the quote contradicts them.
      if (fits && (key.isEmpty || _believed(text, chars, quote))) {
        return [(block: at, start: chars.start, end: chars.end)];
      }
      if (key.isEmpty) return null;
      final found = _findOnce(key);
      return found == null ? null : [found];
    }
    if (key.isEmpty) return const [];
    final found = _findFrom(at, key);
    if (found != null) return found;
    // A quote that is not in the text the way it is drawn (it was made of the
    // paragraph's words, a note's number and a picture left out) stands for
    // its paragraph.
    return text.isEmpty ? const [] : [(block: at, start: 0, end: text.length)];
  }

  /// The one place the old text has [key], as a passage of one block.
  _Piece? _findOnce(String key) {
    _Piece? found;
    for (final (i, words) in _oldKeys.indexed) {
      for (
        var from = words.text.indexOf(key);
        from != -1;
        from = words.text.indexOf(key, from + 1)
      ) {
        if (found != null) return null;
        found = (
          block: i,
          start: words.rawStart(from),
          end: words.rawEnd(from + key.length),
        );
      }
    }
    return found;
  }

  /// The first place from block [at] on that has [key], over as many blocks
  /// as it takes; null when it is not there.
  List<_Piece>? _findFrom(int at, String key) {
    final windows = <(int, QuoteKey, int)>[];
    final text = StringBuffer();
    var length = 0;
    final wanted = key.length + _oldKeys[at].text.length;
    for (var i = at; i < _old.length && length < wanted; i++) {
      final words = _oldKeys[i];
      if (words.text.isEmpty) continue;
      if (windows.isNotEmpty) {
        text.write(' ');
        length++;
      }
      windows.add((i, words, length));
      text.write(words.text);
      length += words.text.length;
    }
    final from = text.toString().indexOf(key);
    if (from == -1) return null;
    final to = from + key.length;
    return [
      for (final (i, words, base) in windows)
        if (base < to && base + words.text.length > from)
          (
            block: i,
            start: words.rawStart(from > base ? from - base : 0),
            end: words.rawEnd(
              to < base + words.text.length ? to - base : words.text.length,
            ),
          ),
    ];
  }

  /// Where [pieces] went: from the first that is still there to the last.
  NewSpan? _spanOf(List<_Piece> pieces) {
    NewSpan? first;
    NewSpan? last;
    for (final piece in pieces) {
      final span = _spanOfPiece(piece);
      if (span == null) continue;
      first ??= span;
      last = span;
    }
    if (first == null || last == null) return null;
    return (start: first.start, end: last.end);
  }

  /// Where the words of a passage are, when the old text had them once and
  /// the new text has them once: the passage as it was, wherever it went — a
  /// paragraph moved into another that was joined and changed is past what a
  /// diff in order can follow.
  NewSpan? _sameWords(List<_Piece> pieces) {
    if (pieces.length != 1) return null;
    final piece = pieces.single;
    // A block that stayed as it was says itself where its words are.
    if (_keptOf[piece.block] >= 0) return null;
    final key = QuoteKey.of(
      _old[piece.block].text.substring(piece.start, piece.end),
    ).text;
    if (key.length < 3 || _occurrences(_oldKeys, key) != 1) return null;
    for (final (i, words) in _newKeys.indexed) {
      final at = words.text.indexOf(key);
      if (at == -1) continue;
      if (_occurrences(_newKeys, key) != 1) return null;
      return (
        start: (block: i, offset: words.rawStart(at)),
        end: (block: i, offset: words.rawEnd(at + key.length)),
      );
    }
    return null;
  }

  /// How many times [blocks] have [key], two being as many as are told.
  static int _occurrences(List<QuoteKey> blocks, String key) {
    var count = 0;
    for (final QuoteKey(:text) in blocks) {
      for (
        var at = text.indexOf(key);
        at != -1;
        at = text.indexOf(key, at + 1)
      ) {
        if (++count > 1) return count;
      }
    }
    return count;
  }

  NewSpan? _spanOfPiece(_Piece piece) {
    final near = _localSpan(piece);
    if (near != null) return near;
    final pool = _pool;
    final slot = pool?.slotOf[piece.block] ?? -1;
    return slot < 0 ? null : pool!.group.span(slot, piece.start, piece.end);
  }

  NewSpan? _localSpan(_Piece piece) {
    final kept = _keptOf[piece.block];
    if (kept >= 0) {
      return (
        start: (block: kept, offset: piece.start),
        end: (block: kept, offset: piece.end),
      );
    }
    final group = _groupOf[piece.block];
    if (group < 0) return null;
    return _groups[group].span(_slotOf[piece.block], piece.start, piece.end);
  }

  /// The new block that [at] of the old text went to; -1 when none did.
  int _homeOf(int at) {
    final kept = _keptOf[at];
    if (kept >= 0) return kept;
    final group = _groupOf[at];
    if (group >= 0 && _old[at].text.isNotEmpty) {
      final place = _groups[group].home(_slotOf[at]);
      if (place != null) return place.block;
    }
    final pool = _pool;
    if (pool != null && pool.slotOf[at] >= 0 && _old[at].text.isNotEmpty) {
      final place = pool.group.home(pool.slotOf[at]);
      if (place != null) return place.block;
    }
    return _pairedNew[at];
  }

  /// The line of new block [block], [offset] lines in, kept within it.
  int _lineIn(int block, int offset) {
    final b = _new[block];
    final within = offset < 0 ? 0 : offset;
    final last = b.endLine - b.startLine - 1;
    return b.startLine + (within > last ? last : within);
  }

  /// The words of [pieces] in the old text.
  static String _textOf(List<DrawnBlock> blocks, List<_Piece> pieces) => pieces
      .map((p) => blocks[p.block].text.substring(p.start, p.end))
      .join(' ');

  /// The words of [span] in the new text.
  String _newTextOf(NewSpan span) {
    final a = span.start;
    final b = span.end;
    if (a.block == b.block) {
      return _new[a.block].text.substring(a.offset, b.offset);
    }
    return [
      _new[a.block].text.substring(a.offset),
      for (var i = a.block + 1; i < b.block; i++) _new[i].text,
      _new[b.block].text.substring(0, b.offset),
    ].join(' ');
  }

  /// The block of [blocks] that holds [line]; the one after it when [line]
  /// is between two; -1 when there is none.
  static int _blockAt(List<DrawnBlock> blocks, int line) {
    if (blocks.isEmpty) return -1;
    var low = 0;
    var high = blocks.length - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      if (blocks[middle].startLine <= line) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    if (line < blocks[low].endLine) return low;
    return low + 1 < blocks.length ? low + 1 : low;
  }
}
