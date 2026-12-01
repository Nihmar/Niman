/// The sections the source surface has folded (#245, phase 3; the legacy
/// editor's T-M2-07): a heading's, a list item's, a code block's, a quote's.
///
/// A folded line hides the lines of its range — a heading's, up to the next
/// heading of its level or above — and the view draws **rows**, not lines: row
/// *r* is the *r*-th line nobody has hidden. So a folded section of a hundred
/// thousand lines is not a hundred thousand empty children the sliver has to
/// build and walk, it is simply not in the list; and with nothing folded the
/// mapping is the identity, at no cost.
///
/// This class is the arithmetic only — which lines are hidden, and the two
/// directions of the line ↔ row mapping. Where a range ends is the view's
/// question, because only its tokenizer and its blocks know what a heading,
/// an item or a fence is.
///
/// **Kept in trees** ([FoldTree], #1396): every fold, and the merged ranges
/// they hide, which the mapping is read off. An edit moves everything below it
/// by one lazy shift, and what it takes out of the folds it touches — so a
/// keystroke costs O(log folds) however many a note has been folded to, where
/// a list rebuilt on every edit cost 77 ms at 19 000 folds. The way the folds
/// were kept before is `test/support/naive_folds.dart`, the oracle the tree
/// is held to.
///
/// A second kind of range takes rows away the same way: the lines of a
/// side-by-side `columns` block past its opener (#729), **hosted** — drawn
/// inside the opener's row, in their columns. A hosted line answers its
/// host's row, as a folded one its heading's; it is no row of its own, and
/// is not hidden: `isHidden` and `reveal` are the folds' alone.
library;

import 'dart:collection';

import 'package:niman/src/markdown/render/fold_tree.dart';
import 'package:niman/src/markdown/source_edit.dart';

/// The folded sections, and the rows they leave.
final class SourceFolds {
  /// Nothing folded, nothing hosted.
  new();

  /// Each folded line and the end (exclusive) of the lines it hides.
  FoldTree _folds = FoldTree();

  /// The lines the folds alone hide, merged: each range's first fold's line
  /// and the end, weighted by how many lines it hides.
  FoldTree _foldRanges = FoldTree();

  /// The lines no row draws — folded or hosted — merged the same way, kept
  /// only while something is hosted: until then it is [_foldRanges].
  FoldTree _hostedRanges = FoldTree();

  /// Each side-by-side `columns` block's opener, and the end (exclusive) of
  /// the lines it hosts.
  final SplayTreeMap<int, int> _hosted = SplayTreeMap<int, int>();

  /// The ranges the rows are read off.
  FoldTree get _rows => _hosted.isEmpty ? _foldRanges : _hostedRanges;

  /// Whether nothing is folded and nothing hosted: every line is a row.
  bool get isEmpty => _folds.isEmpty && _hosted.isEmpty;

  /// These folds and hosts as they stand, to compare with after a change.
  SourceFolds copy() {
    final copy = SourceFolds()
      .._folds = _folds.copy()
      .._foldRanges = _foldRanges.copy()
      .._hostedRanges = _hostedRanges.copy();
    copy._hosted.addAll(_hosted);
    return copy;
  }

  /// The side-by-side blocks: each opener, and the end of what it hosts.
  Map<int, int> get hosts => _hosted;

  /// Whether [line] is a side-by-side block's opener, whose row draws the
  /// block.
  bool isHost(int line) => _hosted.containsKey(line);

  /// The opener of the side-by-side block hosting [line], or null: the
  /// opener itself is no hosted line.
  int? hostOf(int line) {
    final host = _hosted.lastKeyBefore(line);
    if (host == null) return null;
    return line < _hosted[host]! ? host : null;
  }

  /// Makes [hosts] — each opener and the end of its block — the
  /// side-by-side blocks; true when that changed them.
  bool setHosts(Map<int, int> hosts) {
    if (hosts.length == _hosted.length &&
        hosts.entries.every((entry) => _hosted[entry.key] == entry.value)) {
      return false;
    }
    _hosted
      ..clear()
      ..addAll(hosts);
    _rebuildRows();
    return true;
  }

  /// The folded lines, in order.
  Iterable<int> get anchors => [for (final fold in _folds.toList()) fold.key];

  /// Whether a folded line stands on a line of `[start, end)`.
  bool foldsWithin(int start, int end) {
    final fold = _folds.firstFrom(start);
    return fold != null && fold.key < end;
  }

  /// The lines of `[from, to)` no fold hides, as `[start, end)` spans in
  /// order: a hosted line is no hidden one.
  Iterable<(int, int)> unfoldedSpans(int from, int to) sync* {
    var line = from;
    final before = _foldRanges.lastBefore(from);
    final ranges = _foldRanges.range(before?.entry.key ?? from, to);
    for (final range in ranges) {
      final start = range.key + 1;
      if (range.end <= line) continue;
      if (start >= to) break;
      if (start > line) yield (line, start);
      if (range.end > line) line = range.end;
    }
    if (line < to) yield (line, to);
  }

  /// The merged hidden ranges, as `[start, end)` lines.
  List<(int, int)> get hidden => [
    for (final range in _rows.toList()) (range.key + 1, range.end),
  ];

  /// Whether the fold on [line] is there.
  bool isFolded(int line) => _folds.find(line) != null;

  /// How many lines are hidden in all.
  int get hiddenCount => _rows.sum;

  /// How many rows a note of [lines] lines shows.
  int rowCount(int lines) => lines - hiddenCount;

  /// Folds [line], hiding `[line + 1, end)`.
  void fold(int line, int end) {
    if (end <= line + 1) return;
    _folds.insert(line, end, 0);
    _refresh(line, end);
  }

  /// Folds every `(anchor, end)` of [ranges], as [fold] does one: the folds
  /// are merged once, which is the whole difference for a note folded all
  /// through (#1396).
  void foldMany(Iterable<(int, int)> ranges) {
    final valid = [
      for (final (anchor, end) in ranges)
        if (end > anchor + 1) (anchor, end),
    ];
    if (valid.isEmpty) return;
    if (valid.length <= _smallBatch) {
      for (final range in valid) {
        fold(range.$1, range.$2);
      }
      return;
    }
    for (final (anchor, end) in valid) {
      _folds.insert(anchor, end, 0);
    }
    _rebuildFolds();
  }

  /// How many folds are put in one at a time before they are merged whole.
  static const int _smallBatch = 8;

  /// Unfolds the line [line].
  void unfold(int line) {
    final fold = _folds.remove(line);
    if (fold != null) _refresh(line, fold.end);
  }

  /// Unfolds every fold, and leaves the side-by-side blocks where they are
  /// (#1396).
  void unfoldAll() {
    if (_folds.isEmpty) return;
    _folds.clear();
    _rebuildFolds();
  }

  /// Unfolds everything that hides [line]; true when anything did.
  bool reveal(int line) {
    final range = _foldRanges.lastBefore(line)?.entry;
    if (range == null || line >= range.end) return false;
    final covering = [
      for (final fold in _folds.range(range.key, line))
        if (fold.end > line) fold.key,
    ];
    if (covering.isEmpty) return false;
    covering.forEach(_folds.remove);
    _refresh(range.key, range.end);
    return true;
  }

  /// Unfolds everything, and hosts nothing.
  void clear() {
    _folds.clear();
    _hosted.clear();
    _rebuildFolds();
  }

  /// Whether [line] is folded away.
  bool isHidden(int line) {
    final range = _foldRanges.lastBefore(line)?.entry;
    return range != null && line < range.end;
  }

  /// The lines `[start, end)` the folds hide that [line] is one of, or null
  /// when it is shown: the range's first line is the one after the line that
  /// hides it.
  ({int start, int end})? foldedRangeAt(int line) {
    final range = _foldRanges.lastBefore(line)?.entry;
    if (range == null || line >= range.end) return null;
    return (start: range.key + 1, end: range.end);
  }

  /// The folds whose line is one of `[from, to)`: each line, and the end of
  /// the range it hides.
  List<(int, int)> foldedWithin(int from, int to) => [
    for (final fold in _folds.range(from, to)) (fold.key, fold.end),
  ];

  /// The row [line] is drawn in; a hidden line answers the row of the
  /// line that hides it, which is where it would be.
  int rowOf(int line) {
    final found = _rows.lastBefore(line);
    if (found == null) return line;
    final range = found.entry;
    if (line < range.end) return range.key - found.before;
    return line - found.before - range.weight;
  }

  /// The line drawn in row [row].
  int lineOf(int row) => row + _rows.weightAboveRow(row);

  // --------------------------------------------------------------- edits

  /// Follows [edit] to a note of [lines] lines: the folds after it move with
  /// the lines — all at once — and a fold whose range — or whose line's line
  /// count — the edit touched is let go, since what it hid is not what it
  /// hides now. [endOf] says where each remaining fold's range ends now, or
  /// null when the line opens none.
  ///
  /// The folds that [endOf] is asked of are the ones the edit can have
  /// changed: those on the lines it wrote, those ending there, and those on or
  /// ending at the stretches of lines [changed] says the scan read again — a
  /// fence opened above changes what is a fence below. With [changed] null
  /// that is not known and every fold is asked, as it was before the trees.
  ///
  /// Answers whether the rows changed other than by the edit's own lines, so
  /// the view knows whether its row heights can be spliced or must be
  /// measured again.
  ///
  /// A side-by-side block follows the edit too: one after it moves with the
  /// lines, and one it lands inside grows or shrinks by its lines, which
  /// changes no row — its lines are no rows. One whose opener the edit
  /// touched is let go; the view's next layout reads the blocks again.
  bool edited(
    SourceEdit edit,
    int lines,
    int? Function(int line) endOf, {
    List<(int, int)>? changed,
  }) {
    final hosts = _hosted.isNotEmpty;
    _hostsEdited(edit);
    if (_folds.isEmpty) {
      if (hosts || _hosted.isNotEmpty) _rebuildRows();
      return false;
    }
    final first = edit.firstLine;
    final untouched = edit.firstUntouchedLine;
    final delta = edit.lineDelta;
    final written = edit.insertedLines;

    // The folds the edit touched: on the lines it replaced — which go, bar a
    // line typed in that kept its place — or hiding them.
    final dropped = <FoldEntry>[];
    for (final fold in _folds.range(first, untouched)) {
      if (!edit.preservesLineCount || untouched > fold.key + 1) {
        dropped.add(fold);
      }
    }
    final around = _foldRanges.lastBefore(first)?.entry;
    if (around != null && first < around.end) {
      for (final fold in _folds.range(around.key, first)) {
        if (fold.end > first) dropped.add(fold);
      }
    }
    for (final fold in dropped) {
      _folds.remove(fold.key);
    }

    // The merged ranges the edit covers go with them, before the lines move
    // and while their places are still the ones they had.
    // Only when a fold went: the ranges a kept fold stands in are as they were.
    var windowStart = first;
    var windowEnd = first + written;
    if (dropped.isNotEmpty) {
      for (final range in _staleRanges(first, untouched)) {
        _foldRanges.remove(range.key);
        if (range.key < windowStart) windowStart = range.key;
        final end = range.end >= untouched ? range.end + delta : range.end;
        if (end > windowEnd) windowEnd = end;
      }
      for (final fold in dropped) {
        if (fold.key < windowStart) windowStart = fold.key;
      }
    }

    if (delta != 0) {
      _folds.shiftFrom(untouched, delta);
      _foldRanges.shiftFrom(untouched, delta);
    }
    var reshaped = dropped.isNotEmpty;
    // The ranges the edit covered are merged again from the folds that are
    // left, so what follows asks the ranges as they are.
    if (dropped.isNotEmpty) _refreshRanges(windowStart, windowEnd);

    // The folds whose range may have changed without being touched.
    final windows = <(int, int)>[];
    final asked = changed == null
        ? _folds.toList()
        : _candidates(first, first + written, changed);
    for (final fold in asked) {
      final now = endOf(fold.key);
      if (now == fold.end && now != null) continue;
      reshaped = true;
      _folds.remove(fold.key);
      if (now != null && now > fold.key + 1) _folds.insert(fold.key, now, 0);
      windows.add((fold.key, now == null ? fold.end : _max(fold.end, now)));
    }
    for (final (start, end) in windows) {
      _refreshRanges(start, end);
    }
    if (hosts || _hosted.isNotEmpty) {
      _rebuildRows();
    }
    return reshaped;
  }

  static int _max(int a, int b) => a > b ? a : b;

  /// The merged ranges that hold a line the edit replaced, or start on one.
  List<FoldEntry> _staleRanges(int first, int untouched) {
    final stale = <FoldEntry>[];
    final around = _foldRanges.lastBefore(first)?.entry;
    if (around != null && first < around.end) stale.add(around);
    stale.addAll(_foldRanges.range(first, untouched));
    return stale;
  }

  /// The folds, in the lines as they are now, that sit on or end on a line of
  /// `[from, to]` or of one of [changed] — the places the lines an edit wrote
  /// or the scan read again can have changed a fold's range.
  List<FoldEntry> _candidates(int from, int to, List<(int, int)> changed) {
    final byKey = <int, FoldEntry>{};
    for (final (start, end) in [(from, to), ...changed]) {
      for (final fold in _folds.range(start, end + 1)) {
        byKey[fold.key] = fold;
      }
      // A range that ends on a line of the stretch, though it starts above.
      final above = _foldRanges.lastBefore(start)?.entry;
      if (above != null && above.end >= start) {
        for (final fold in _folds.range(above.key, start)) {
          if (fold.end >= start && fold.end <= end + 1) {
            byKey[fold.key] = fold;
          }
        }
      }
    }
    return byKey.values.toList();
  }

  /// Moves the side-by-side blocks with [edit].
  void _hostsEdited(SourceEdit edit) {
    if (_hosted.isEmpty) return;
    final before = Map<int, int>.of(_hosted);
    _hosted.clear();
    final first = edit.firstLine;
    final untouched = edit.firstUntouchedLine;
    for (final MapEntry(key: host, value: end) in before.entries) {
      if (untouched <= host) {
        // Wholly above the block: it moves with the lines.
        _hosted[host + edit.lineDelta] = end + edit.lineDelta;
        continue;
      }
      if (first >= end) {
        _hosted[host] = end;
        continue;
      }
      // Inside the block, past its opener: it holds the lines it gained.
      // Typing on the opener keeps it too: the layout after the edit says
      // whether it still opens the block.
      if ((first > host || (first == host && edit.removedLines == 1)) &&
          untouched <= end) {
        _hosted[host] = end + edit.lineDelta;
      }
    }
  }

  // ------------------------------------------------------- merged ranges

  /// Merges the folds again around `[start, end)`, which a fold went in or
  /// out of: in the ranges of the folds alone, and in the rows' when
  /// something is hosted.
  void _refresh(int start, int end) {
    _refreshRanges(start, end);
    if (_hosted.isNotEmpty) _rebuildRows();
  }

  /// [_refresh] for the folds' own ranges.
  void _refreshRanges(int start, int end) {
    var from = start;
    var to = end;
    // A range already hiding the line, or ending where this one starts,
    // is part of the one it makes.
    final above = _foldRanges.lastBefore(from + 1)?.entry;
    if (above != null && above.end >= from + 1) {
      if (above.key < from) from = above.key;
      if (above.end > to) to = above.end;
    }
    final merged = <FoldEntry>[];
    int? key;
    var rangeEnd = 0;
    var limit = to;
    var cursor = from;
    while (true) {
      final fold = _folds.firstFrom(cursor);
      if (fold == null) break;
      if (fold.end <= fold.key + 1) {
        cursor = fold.key + 1;
        continue;
      }
      if (key != null && fold.key + 1 <= rangeEnd) {
        if (fold.end > rangeEnd) rangeEnd = fold.end;
      } else {
        if (key != null) {
          merged.add((key: key, end: rangeEnd, weight: rangeEnd - key - 1));
          if (rangeEnd > limit) limit = rangeEnd;
        }
        if (fold.key >= limit) {
          key = null;
          break;
        }
        key = fold.key;
        rangeEnd = fold.end;
      }
      cursor = fold.key + 1;
    }
    if (key != null) {
      merged.add((key: key, end: rangeEnd, weight: rangeEnd - key - 1));
      if (rangeEnd > limit) limit = rangeEnd;
    }
    // Whatever the tree had in the stretch is stale.
    for (
      var stale = _foldRanges.firstFrom(from);
      stale != null && stale.key < limit;
      stale = _foldRanges.firstFrom(from)
    ) {
      _foldRanges.remove(stale.key);
    }
    for (final range in merged) {
      _foldRanges.insert(range.key, range.end, range.weight);
    }
  }

  /// Merges every fold again, and the rows' ranges with them.
  void _rebuildFolds() {
    _foldRanges = FoldTree.fromSorted(
      _merged([for (final fold in _folds.toList()) (fold.key, fold.end)]),
    );
    _rebuildRows();
  }

  /// Merges the folds and the side-by-side blocks into the rows' ranges, or
  /// drops them when nothing is hosted.
  void _rebuildRows() {
    if (_hosted.isEmpty) {
      _hostedRanges = FoldTree();
      return;
    }
    final all = <(int, int)>[
      for (final fold in _folds.toList()) (fold.key, fold.end),
      for (final MapEntry(key: opener, value: end) in _hosted.entries)
        (opener, end),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    _hostedRanges = FoldTree.fromSorted(_merged(all));
  }

  /// [ranges] — each a line and the end of the lines past it — sorted by
  /// line, as the disjoint ranges they merge into.
  static List<FoldEntry> _merged(List<(int, int)> ranges) {
    final merged = <FoldEntry>[];
    int? key;
    var end = 0;
    for (final (anchor, stop) in ranges) {
      if (stop <= anchor + 1) continue;
      if (key != null && anchor + 1 <= end) {
        if (stop > end) end = stop;
        continue;
      }
      if (key != null) merged.add((key: key, end: end, weight: end - key - 1));
      key = anchor;
      end = stop;
    }
    if (key != null) merged.add((key: key, end: end, weight: end - key - 1));
    return merged;
  }
}
