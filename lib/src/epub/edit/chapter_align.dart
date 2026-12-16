/// Which block of a chapter's Markdown became which block of the edited one
/// (#1534): the alignment the write-back is made from, and what moves the
/// highlights of a book with the text (#1536).
///
/// Blocks that read the same are kept. Of the blocks between them, those that
/// share most of their words are the same block changed: a paragraph split
/// is one changed block and one added, two joined are one changed and one
/// removed. A block that moved a little is found by what it says.
library;

import 'package:niman/src/epub/edit/chapter_diff.dart';

/// What became of a block.
enum AlignKind {
  /// It reads the same.
  kept,

  /// It is the same block with other words.
  changed,

  /// It is new.
  added,

  /// It is gone.
  removed,
}

/// One block of a text, for alignment: what makes it the same as another,
/// and its words.
class AlignBlock {
  /// A block whose sameness is [key] and whose words are [words].
  const new(this.key, this.words);

  /// A block of [text], its own key.
  factory of(String text, {String? key}) =>
      AlignBlock.lazy(key ?? text, () => text);

  /// A block whose words are those of the text [text] gives, when they are
  /// asked for: most blocks are never compared by their words.
  ///
  /// [moveKey] says what the block is wherever it stands, for finding it
  /// again where it moved to: its [key] when it is none.
  factory lazy(
    String key,
    String Function() text, {
    String Function()? moveKey,
  }) = _LazyBlock;

  /// Two blocks with one key are the same.
  final String key;

  /// What a block that moved is known by: the same in blocks that differ in
  /// the kind of block they are.
  String get moveKey => key;

  /// What the block says, word by word.
  final List<String> words;
}

final class _LazyBlock extends AlignBlock {
  new(String key, this._text, {String Function()? moveKey})
    : _move = moveKey,
      super(key, const <String>[]);

  final String Function() _text;
  final String Function()? _move;
  List<String>? _words;

  @override
  String get moveKey => _move?.call() ?? key;

  @override
  List<String> get words => _words ??= wordsOf(_text());
}

/// The words of [text]: its runs of letters and digits, in lower case.
List<String> wordsOf(String text) => [
  for (final match in _word.allMatches(text)) match[0]!.toLowerCase(),
];

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

/// What became of one block, or one pair.
final class BlockAlign {
  /// An entry.
  const new(this.kind, this.oldIndex, this.newIndex, {this.moved = false});

  /// What became of it.
  final AlignKind kind;

  /// Its index in the old blocks; -1 when it is [AlignKind.added].
  final int oldIndex;

  /// Its index in the new blocks; -1 when it is [AlignKind.removed].
  final int newIndex;

  /// Whether the block is not where it was: it moves in the order.
  final bool moved;

  @override
  String toString() =>
      '${kind.name}($oldIndex, $newIndex${moved ? ', moved' : ''})';
}

/// The alignment of [oldBlocks] with [newBlocks]: every old block once and
/// every new block once, in the new order, a removed block where it was.
///
/// Where blocks differ, [refineOld] and [refineNew] may give a better key and
/// words for a block: what is the same once read, not only once written.
List<BlockAlign> alignBlocks(
  List<AlignBlock> oldBlocks,
  List<AlignBlock> newBlocks, {
  AlignBlock Function(int index)? refineOld,
  AlignBlock Function(int index)? refineNew,
}) {
  final ids = <String, int>{};
  int id(AlignBlock block) => ids.putIfAbsent(block.key, () => ids.length);
  final matches = diffMatches(
    [for (final block in oldBlocks) id(block)],
    [for (final block in newBlocks) id(block)],
  );
  final out = <BlockAlign>[];
  var i = 0;
  var j = 0;
  void gap(int i1, int j1) {
    if (refineOld != null && refineNew != null && i1 > i && j1 > j) {
      final base = i;
      final from = j;
      for (final entry in alignBlocks(
        [for (var k = i; k < i1; k++) refineOld(k)],
        [for (var k = j; k < j1; k++) refineNew(k)],
      )) {
        out.add(
          BlockAlign(
            entry.kind,
            entry.oldIndex < 0 ? -1 : entry.oldIndex + base,
            entry.newIndex < 0 ? -1 : entry.newIndex + from,
            moved: entry.moved,
          ),
        );
      }
      return;
    }
    out.addAll(_pairGap(oldBlocks, i, i1, newBlocks, j, j1));
  }

  for (final (mi, mj) in matches) {
    gap(mi, mj);
    out.add(BlockAlign(AlignKind.kept, mi, mj));
    i = mi + 1;
    j = mj + 1;
  }
  gap(oldBlocks.length, newBlocks.length);
  return _moved(out, oldBlocks, newBlocks, refineOld, refineNew);
}

/// The blocks old `[i0, i1)` and new `[j0, j1)`, none of which reads the
/// same, paired by the words they share, in order.
List<BlockAlign> _pairGap(
  List<AlignBlock> oldBlocks,
  int i0,
  int i1,
  List<AlignBlock> newBlocks,
  int j0,
  int j1,
) {
  final k = i1 - i0;
  final m = j1 - j0;
  if (k == 0 || m == 0) {
    return [
      for (var i = i0; i < i1; i++) BlockAlign(AlignKind.removed, i, -1),
      for (var j = j0; j < j1; j++) BlockAlign(AlignKind.added, -1, j),
    ];
  }
  final pairs = k * m <= _dpLimit
      ? _bestPairs(oldBlocks, i0, i1, newBlocks, j0, j1)
      : _greedyPairs(oldBlocks, i0, i1, newBlocks, j0, j1);
  final out = <BlockAlign>[];
  var i = i0;
  var j = j0;
  for (final (pi, pj) in [...pairs, (i1, j1)]) {
    for (; i < pi; i++) {
      out.add(BlockAlign(AlignKind.removed, i, -1));
    }
    for (; j < pj; j++) {
      out.add(BlockAlign(AlignKind.added, -1, j));
    }
    if (pi < i1) out.add(BlockAlign(AlignKind.changed, pi, pj));
    i = pi + 1;
    j = pj + 1;
  }
  return out;
}

const int _dpLimit = 40000;

/// How many words two blocks share, and whether they share enough to be the
/// same block: at least two fifths of the shorter one's words.
int _shared(AlignBlock a, AlignBlock b, _Words words) {
  if (a.words.isEmpty || b.words.isEmpty) return 0;
  final common = words.common(a, b);
  final shorter = a.words.length < b.words.length
      ? a.words.length
      : b.words.length;
  return common * 5 >= shorter * 2 ? common : 0;
}

/// The words of blocks compared with each other, as sorted numbers: a
/// chapter written anew has every block compared with every other, and
/// counting words by their letters took seconds.
final class _Words {
  final Map<String, int> _ids = <String, int>{};
  final Map<AlignBlock, List<int>> _sorted =
      Map<AlignBlock, List<int>>.identity();

  List<int> _of(AlignBlock block) => _sorted[block] ??= [
    for (final word in block.words) _ids.putIfAbsent(word, () => _ids.length),
  ]..sort();

  /// How many words two blocks have in common.
  int common(AlignBlock a, AlignBlock b) {
    final x = _of(a);
    final y = _of(b);
    var common = 0;
    var i = 0;
    var j = 0;
    while (i < x.length && j < y.length) {
      final by = x[i] - y[j];
      if (by == 0) common++;
      if (by <= 0) i++;
      if (by >= 0) j++;
    }
    return common;
  }
}

List<(int, int)> _bestPairs(
  List<AlignBlock> oldBlocks,
  int i0,
  int i1,
  List<AlignBlock> newBlocks,
  int j0,
  int j1,
) {
  final k = i1 - i0;
  final m = j1 - j0;
  final words = _Words();
  final score = [
    for (var a = 0; a < k; a++)
      [
        for (var b = 0; b < m; b++)
          _shared(oldBlocks[i0 + a], newBlocks[j0 + b], words),
      ],
  ];
  final dp = [for (var a = 0; a <= k; a++) List<int>.filled(m + 1, 0)];
  for (var a = k - 1; a >= 0; a--) {
    for (var b = m - 1; b >= 0; b--) {
      var best = dp[a + 1][b] > dp[a][b + 1] ? dp[a + 1][b] : dp[a][b + 1];
      if (score[a][b] > 0 && dp[a + 1][b + 1] + score[a][b] > best) {
        best = dp[a + 1][b + 1] + score[a][b];
      }
      dp[a][b] = best;
    }
  }
  final out = <(int, int)>[];
  var a = 0;
  var b = 0;
  while (a < k && b < m) {
    if (score[a][b] > 0 && dp[a][b] == dp[a + 1][b + 1] + score[a][b]) {
      out.add((i0 + a, j0 + b));
      a++;
      b++;
    } else if (dp[a][b] == dp[a + 1][b]) {
      a++;
    } else {
      b++;
    }
  }
  return out;
}

List<(int, int)> _greedyPairs(
  List<AlignBlock> oldBlocks,
  int i0,
  int i1,
  List<AlignBlock> newBlocks,
  int j0,
  int j1,
) {
  final out = <(int, int)>[];
  final words = _Words();
  var from = j0;
  for (var i = i0; i < i1; i++) {
    for (var j = from; j < j1 && j < from + 8; j++) {
      if (_shared(oldBlocks[i], newBlocks[j], words) > 0) {
        out.add((i, j));
        from = j + 1;
        break;
      }
    }
  }
  return out;
}

/// A removed block and an added one that read the same are one block that
/// moved: kept, out of order. So are those that share most of their words,
/// when they share a good many: a block moved and edited, changed, moved.
List<BlockAlign> _moved(
  List<BlockAlign> entries,
  List<AlignBlock> oldBlocks,
  List<AlignBlock> newBlocks,
  AlignBlock Function(int index)? refineOld,
  AlignBlock Function(int index)? refineNew,
) {
  final removed = [
    for (final e in entries)
      if (e.kind == AlignKind.removed) e.oldIndex,
  ];
  final added = [
    for (final e in entries)
      if (e.kind == AlignKind.added) e.newIndex,
  ];
  if (removed.isEmpty || added.isEmpty) return entries;
  AlignBlock oldOf(int i) => refineOld?.call(i) ?? oldBlocks[i];
  AlignBlock newOf(int j) => refineNew?.call(j) ?? newBlocks[j];
  final byKey = <String, List<int>>{};
  for (final i in removed) {
    (byKey[oldOf(i).moveKey] ??= <int>[]).add(i);
  }
  // Which old block each new block moved from, and whether it is the same.
  final from = <int, (int, bool)>{};
  final taken = <int>{};
  for (final j in added) {
    final queue = byKey[newOf(j).moveKey];
    if (queue != null && queue.isNotEmpty) {
      final i = queue.removeAt(0);
      taken.add(i);
      from[j] = (i, true);
    }
  }
  final restOld = [
    for (final i in removed)
      if (!taken.contains(i)) i,
  ];
  final restNew = [
    for (final j in added)
      if (!from.containsKey(j)) j,
  ];
  if (restOld.isNotEmpty &&
      restNew.isNotEmpty &&
      restOld.length * restNew.length <= _moveLimit) {
    final scored = <(int, int, int)>[];
    final words = _Words();
    final news = [for (final j in restNew) (j, newOf(j))];
    for (final i in restOld) {
      final a = oldOf(i);
      for (final (j, b) in news) {
        final common = words.common(a, b);
        final shorter = a.words.length < b.words.length
            ? a.words.length
            : b.words.length;
        if (common >= 3 && common * 10 >= shorter * 6) {
          scored.add((common, i, j));
        }
      }
    }
    scored.sort((x, y) => y.$1.compareTo(x.$1));
    for (final (_, i, j) in scored) {
      if (taken.contains(i) || from.containsKey(j)) continue;
      taken.add(i);
      from[j] = (i, false);
    }
  }
  if (from.isEmpty) return entries;
  return [
    for (final e in entries)
      if (e.kind == AlignKind.removed && taken.contains(e.oldIndex))
        ...const <BlockAlign>[]
      else if (e.kind == AlignKind.added && from.containsKey(e.newIndex))
        BlockAlign(
          from[e.newIndex]!.$2 ? AlignKind.kept : AlignKind.changed,
          from[e.newIndex]!.$1,
          e.newIndex,
          moved: true,
        )
      else
        e,
  ];
}

const int _moveLimit = 160000;

/// A stretch of text that is in both versions of a block: `length` UTF-16
/// units from `oldStart` of the old text, and from `newStart` of the new.
typedef TextRun = ({int oldStart, int newStart, int length});

/// The stretches of [oldText] that are in [newText], in order: where each
/// character of the old text went, for what points into a block by its
/// characters.
///
/// Words that read the same match first, and white space is no piece of its
/// own: two words that stayed are what match, and the space or the line
/// break between them is matched in the characters that lie between. (As a
/// piece it aligns a text of short words of one shape by its spaces, one word
/// along.) Inside the words that changed, the characters that remain in
/// order. A character not in any run was taken out or typed over.
List<TextRun> keptRuns(String oldText, String newText) {
  final a = oldText.codeUnits;
  final b = newText.codeUnits;
  final ids = <String, int>{};
  int id(String word) => ids.putIfAbsent(word, () => ids.length);
  final oldWords = _pieces(oldText);
  final newWords = _pieces(newText);
  final matches = diffMatches(
    [for (final w in oldWords) id(oldText.substring(w.$1, w.$2))],
    [for (final w in newWords) id(newText.substring(w.$1, w.$2))],
  );
  final pairs = <(int, int)>[];
  var oldAt = 0;
  var newAt = 0;
  void between(int oldTo, int newTo) {
    for (final (x, y) in diffMatches(
      a.sublist(oldAt, oldTo),
      b.sublist(newAt, newTo),
      maxEdit: 400,
    )) {
      pairs.add((oldAt + x, newAt + y));
    }
  }

  for (final (mi, mj) in matches) {
    final w = oldWords[mi];
    final v = newWords[mj];
    between(w.$1, v.$1);
    for (var k = 0; k < w.$2 - w.$1; k++) {
      pairs.add((w.$1 + k, v.$1 + k));
    }
    oldAt = w.$2;
    newAt = v.$2;
  }
  between(a.length, b.length);
  final runs = <TextRun>[];
  for (final (x, y) in pairs) {
    if (runs.isNotEmpty) {
      final last = runs.last;
      if (last.oldStart + last.length == x &&
          last.newStart + last.length == y) {
        runs[runs.length - 1] = (
          oldStart: last.oldStart,
          newStart: last.newStart,
          length: last.length + 1,
        );
        continue;
      }
    }
    runs.add((oldStart: x, newStart: y, length: 1));
  }
  return runs;
}

/// The words of [text], runs of what is not white space, as `[start, end)`.
List<(int, int)> _pieces(String text) => [
  for (final m in RegExp(r'\S+').allMatches(text)) (m.start, m.end),
];
