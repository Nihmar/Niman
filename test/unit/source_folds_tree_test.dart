// The folds kept in trees (#1396), held to the way they were kept before — the
// flat lists `test/support/naive_folds.dart` rebuilt on every edit: the same
// mappings after any run of folds, unfolds, reveals and edits that add or take
// lines before, inside and across folded ranges, with side-by-side blocks
// among them — and an edit that costs O(log folds) entries however many folds
// there are.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/fold_tree.dart';
import 'package:niman/src/markdown/render/source_folds.dart';
import 'package:niman/src/markdown/source_edit.dart';

import '../support/naive_folds.dart';

/// Both implementations, driven alike.
final class _Pair {
  new(this.random, this.lines);

  final Random random;
  int lines;
  final SourceFolds tree = SourceFolds();
  final NaiveFolds naive = NaiveFolds();

  void fold(int line, int end) {
    tree.fold(line, end);
    naive.fold(line, end);
  }

  void foldMany(List<(int, int)> ranges) {
    tree.foldMany(ranges);
    naive.foldMany(ranges);
  }

  void unfold(int line) {
    tree.unfold(line);
    naive.unfold(line);
  }

  void unfoldAll() {
    tree.unfoldAll();
    naive.unfoldAll();
  }

  void reveal(int line) {
    expect(tree.reveal(line), naive.reveal(line), reason: 'reveal $line');
  }

  void setHosts(Map<int, int> hosts) {
    expect(tree.setHosts(hosts), naive.setHosts(hosts));
  }

  /// An edit at [first] that replaces [removed] lines with [inserted].
  ///
  /// [stretches] are the lines the scan is said to have read again, or null
  /// for "not known": the tree then asks about every fold, as the lists did.
  /// What each fold's range is after the edit is a function of the line: where
  /// the edit and the stretches cannot have changed it, what it was, moved
  /// with the lines; where they can, one of a few answers — the fold kept, its
  /// end changed, or gone.
  void edit(
    int first,
    int removed,
    int inserted, {
    required int seed,
    List<(int, int)>? stretches,
  }) {
    final edit = SourceEdit(
      firstLine: first,
      removedLines: removed,
      insertedLines: inserted,
      revision: 1,
    );
    final untouched = edit.firstUntouchedLine;
    // Where each fold would stand after the edit, were it kept.
    final moved = <int, int>{};
    for (final (anchor, end) in naive.foldedWithin(0, 1 << 30)) {
      if (anchor >= untouched) {
        moved[anchor + edit.lineDelta] = end + edit.lineDelta;
      } else if (anchor < first && end <= first) {
        moved[anchor] = end;
      } else if (anchor >= first &&
          edit.preservesLineCount &&
          untouched == anchor + 1) {
        moved[anchor] = end;
      }
    }
    final watched = <(int, int)>[(first, first + inserted), ...?stretches];
    bool near(int anchor, int end) => watched.any(
      (w) =>
          (anchor >= w.$1 && anchor <= w.$2) ||
          (end >= w.$1 && end <= w.$2 + 1),
    );
    int? endOf(int line) {
      final end = moved[line];
      if (stretches == null) {
        // Anything may have changed: a pure function of the line.
        final pick = (line * 31 + seed) % 7;
        if (end == null) return null;
        return switch (pick) {
          0 => null,
          1 => end + 1,
          2 => line + 1,
          _ => end,
        };
      }
      if (end == null) return null;
      if (!near(line, end)) return end;
      final pick = (line * 31 + seed) % 5;
      return switch (pick) {
        0 => null,
        1 => end + 2,
        _ => end,
      };
    }

    final a = tree.edited(
      edit,
      lines + edit.lineDelta,
      endOf,
      changed: stretches,
    );
    final b = naive.edited(edit, lines + edit.lineDelta, endOf);
    lines += edit.lineDelta;
    expect(a, b, reason: 'reshaped by $edit');
  }

  /// Every mapping the view reads, from the two, compared.
  void same(String reason) {
    final r =
        '$reason\n${naive.foldedWithin(0, 1 << 30)} '
        'hosts ${naive.hosts}';
    expect(tree.isEmpty, naive.isEmpty, reason: r);
    expect(tree.hiddenCount, naive.hiddenCount, reason: r);
    expect(tree.rowCount(lines), naive.rowCount(lines), reason: r);
    // A block hosted over no lines hides nothing: the lists kept it as an empty
    // range, which reads the same everywhere but here.
    expect(tree.hidden, [
      for (final range in naive.hidden)
        if (range.$2 > range.$1) range,
    ], reason: r);
    expect(tree.anchors.toList(), naive.anchors.toList(), reason: r);
    expect(tree.hosts, naive.hosts, reason: r);
    for (var line = 0; line <= lines + 2; line++) {
      final at = 'line $line, $r';
      expect(tree.rowOf(line), naive.rowOf(line), reason: at);
      expect(tree.isHidden(line), naive.isHidden(line), reason: at);
      expect(tree.isFolded(line), naive.isFolded(line), reason: at);
      expect(tree.isHost(line), naive.isHost(line), reason: at);
      expect(tree.hostOf(line), naive.hostOf(line), reason: at);
      final range = tree.foldedRangeAt(line);
      final other = naive.foldedRangeAt(line);
      expect(range?.start, other?.start, reason: at);
      expect(range?.end, other?.end, reason: at);
    }
    for (var row = 0; row < tree.rowCount(lines); row++) {
      expect(tree.lineOf(row), naive.lineOf(row), reason: 'row $row, $r');
    }
    for (var i = 0; i < 6; i++) {
      final from = random.nextInt(lines + 1);
      final to = from + random.nextInt(12);
      expect(
        tree.foldedWithin(from, to),
        naive.foldedWithin(from, to),
        reason: 'within $from $to, $r',
      );
      expect(
        tree.foldsWithin(from, to),
        naive.foldsWithin(from, to),
        reason: 'foldsWithin $from $to, $r',
      );
      expect(
        tree.unfoldedSpans(from, to).toList(),
        naive.unfoldedSpans(from, to).toList(),
        reason: 'spans $from $to, $r',
      );
    }
  }
}

void main() {
  test('a tree is the lists it replaced, over random runs of operations', () {
    final random = Random(1396);
    for (var run = 0; run < 400; run++) {
      final pair = _Pair(random, 20 + random.nextInt(60));
      final laminar = random.nextBool();
      for (var step = 0; step < 30; step++) {
        final lines = pair.lines;
        final what = random.nextInt(12);
        final label = 'run $run step $step op $what';
        switch (what) {
          case 0 || 1 || 2:
            final anchor = random.nextInt(lines - 1);
            final span = 2 + random.nextInt(laminar ? 6 : 15);
            pair.fold(anchor, min(lines, anchor + span));
          case 3:
            pair.foldMany([
              for (var i = 0; i < 3 + random.nextInt(12); i++)
                () {
                  final anchor = random.nextInt(lines - 1);
                  return (anchor, min(lines, anchor + 2 + random.nextInt(9)));
                }(),
            ]);
          case 4:
            final anchors = pair.naive.anchors.toList();
            if (anchors.isNotEmpty) {
              pair.unfold(anchors[random.nextInt(anchors.length)]);
            }
          case 5:
            pair.reveal(random.nextInt(lines));
          case 6:
            if (random.nextInt(6) == 0) pair.unfoldAll();
          case 7:
            if (random.nextInt(3) == 0) {
              final hosts = <int, int>{};
              var at = random.nextInt(8);
              while (at < lines - 3 && hosts.length < 3) {
                final end = min(lines, at + 2 + random.nextInt(5));
                hosts[at] = end;
                at = end + random.nextInt(8);
              }
              pair.setHosts(hosts);
            }
          default:
            final first = random.nextInt(lines);
            final removed = 1 + random.nextInt(min(4, lines - first));
            final inserted = random.nextInt(5);
            if (lines - removed + inserted < 6) continue;
            final stretches = switch (random.nextInt(3)) {
              0 => null,
              1 => const <(int, int)>[],
              _ => [
                for (var i = 0; i < random.nextInt(3); i++)
                  () {
                    final from = random.nextInt(lines);
                    return (from, from + random.nextInt(6));
                  }(),
              ],
            };
            pair.edit(
              first,
              removed,
              inserted,
              stretches: stretches,
              seed: random.nextInt(1000),
            );
        }
        pair.same(label);
      }
    }
  });

  test(
    'an edit that keeps the line count and touches no fold moves nothing',
    () {
      final pair = _Pair(Random(5), 100)
        ..foldMany([for (var i = 0; i < 90; i += 6) (i, i + 4)]);
      FoldTree.visits = 0;
      pair.tree.edited(
        const SourceEdit(
          firstLine: 5,
          removedLines: 1,
          insertedLines: 1,
          revision: 1,
        ),
        100,
        (line) => line + 4,
        changed: const <(int, int)>[],
      );
      // A few lookups of the neighbourhood, not a pass over the folds.
      expect(FoldTree.visits, lessThan(150));
      pair.naive.edited(
        const SourceEdit(
          firstLine: 5,
          removedLines: 1,
          insertedLines: 1,
          revision: 1,
        ),
        100,
        (line) => line + 4,
      );
      pair.same('after');
    },
  );

  test('an edit below a thousand folds looks at a few of them, not all', () {
    for (final count in [1000, 8000, 64000]) {
      final tree = SourceFolds()
        ..foldMany([for (var i = 0; i < count; i++) (i * 4, i * 4 + 3)]);
      FoldTree.visits = 0;
      // A line in the middle of the note: everything below moves.
      final changed = tree.edited(
        SourceEdit(
          firstLine: count * 2 + 3,
          removedLines: 1,
          insertedLines: 2,
          revision: 1,
        ),
        count * 4,
        (line) => line + 3,
        changed: const <(int, int)>[],
      );
      expect(changed, isFalse);
      // O(log n): a constant times the depth of the tree, whatever its size.
      final depth = (log(count) / ln2).ceil();
      expect(FoldTree.visits, lessThan(60 * depth), reason: '$count folds');
      // The folds below moved by the line the edit added.
      expect(tree.rowCount(count * 4 + 1), count * 2 + 1);
      expect(tree.isFolded(count * 2 + 5), isTrue);
      expect(tree.isFolded(count * 2), isTrue);
    }
  });
}
