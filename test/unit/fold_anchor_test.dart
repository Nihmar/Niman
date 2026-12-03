// The folds a tab remembers (#1396): each as its line and a hash of what the
// line said, put back on the nearest line that still says the same, and
// written into the note's memento, which keeps them across a restart — all of
// them, whatever their number.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/fold_anchor.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:niman/src/workspace/note_places.dart';

void main() {
  group('what an anchor keeps of a line', () {
    test('a hash of its text, trimmed', () {
      expect(
        FoldAnchor.hashOf('  ## Title  \t'),
        FoldAnchor.hashOf('## Title'),
      );
      expect(
        FoldAnchor.hashOf('## Title'),
        isNot(FoldAnchor.hashOf('## Other')),
      );
      expect(FoldAnchor.hashOf('a b'), isNot(FoldAnchor.hashOf('ab')));
    });

    test('the same on every run: FNV-1a, 32 bits', () {
      // The published test vectors of the algorithm.
      expect(FoldAnchor.hashOf(''), 0x811C9DC5);
      expect(FoldAnchor.hashOf('a'), 0xE40C292C);
      expect(FoldAnchor.hashOf('foobar'), 0xBF9CF968);
    });

    test('of the first textLimit units, never half of a surrogate pair', () {
      const limit = FoldAnchor.textLimit;
      expect(
        FoldAnchor.hashOf('${'a' * limit}more'),
        FoldAnchor.hashOf('${'a' * limit}other'),
      );
      expect(
        FoldAnchor.hashOf('${'a' * (limit - 1)}\u{1F600}more'),
        FoldAnchor.hashOf('a' * (limit - 1)),
        reason: 'the pair is left out whole, not cut',
      );
    });

    test('and is written and read back', () {
      final anchor = FoldAnchor.of(12, '- item');
      expect(FoldAnchor.fromJson(anchor.toJson()), anchor);
      expect(FoldAnchor.fromJson({'l': -1, 'h': 5}), isNull);
      expect(FoldAnchor.fromJson({'l': 3}), isNull);
      expect(FoldAnchor.fromJson({'l': '3', 'h': 5}), isNull);
      expect(FoldAnchor.fromJson('nope'), isNull);
      expect(FoldAnchor.fromJson(null), isNull);
    });
  });

  group('where an anchor stands after the note changed', () {
    int? relocate(
      List<String> lines,
      FoldAnchor anchor, {
      Set<int> taken = const {},
      int window = foldRelocationWindow,
      int hint = 0,
    }) => relocateFold(
      anchor,
      lineCount: lines.length,
      lineAt: (line) => lines[line],
      taken: taken,
      window: window,
      hint: hint,
    );

    test('on its own line when it still says the same', () {
      final lines = ['a', '```dart', 'b'];
      expect(relocate(lines, FoldAnchor.of(1, '```dart')), 1);
    });

    test('on the nearest line that says it, the one below first', () {
      final lines = ['x', 'x', '## T', 'x', '## T', 'x'];
      // Equally far either side: what an edit above pushed down.
      expect(relocate(lines, FoldAnchor.of(3, '## T')), 4);
      expect(relocate(lines, FoldAnchor.of(5, '## T')), 4);
      expect(relocate(lines, FoldAnchor.of(0, '## T')), 2);
    });

    test('nowhere when no line says it within the window', () {
      final lines = List.generate(200, (i) => i == 150 ? '## T' : 'x');
      final anchor = FoldAnchor.of(10, '## T');
      expect(relocate(lines, anchor), isNull);
      expect(relocate(lines, anchor, window: 140), 150);
      expect(relocate(lines, anchor, window: 139), isNull);
    });

    test('passing a line another anchor has', () {
      final lines = ['```', 'x', '```'];
      final anchor = FoldAnchor.of(0, '```');
      expect(relocate(lines, anchor, taken: {0}), 2);
      expect(relocate(lines, anchor, taken: {0, 2}), isNull);
    });

    test('a line past the note is looked around, not read', () {
      final lines = ['## T'];
      final anchor = FoldAnchor.of(100, '## T');
      expect(relocate(lines, anchor), isNull);
      expect(relocate(lines, anchor, window: 120), 0);
    });

    test('the hint is tried before the search', () {
      final lines = ['x', '## T', 'x', 'x', '## T'];
      final anchor = FoldAnchor.of(2, '## T');
      expect(relocate(lines, anchor), 1, reason: 'the nearest, without it');
      expect(relocate(lines, anchor, hint: 2), 4);
    });

    test('it finds what a slow search over every line finds', () {
      final random = Random(1396);
      for (var round = 0; round < 200; round++) {
        final lines = [
          for (var i = 0; i < 1 + random.nextInt(40); i++)
            ['a', 'b', 'c'][random.nextInt(3)],
        ];
        final text = ['a', 'b', 'c', 'd'][random.nextInt(4)];
        final anchor = FoldAnchor.of(random.nextInt(60) - 5, text);
        // The slow answer: every line that says it, the nearest, the one below
        // first among two equally near.
        int? expected;
        var best = 1 << 30;
        for (var line = 0; line < lines.length; line++) {
          if (lines[line] != text) continue;
          final distance = (line - anchor.line).abs();
          if (distance > foldRelocationWindow) continue;
          if (distance < best || (distance == best && line > expected!)) {
            best = distance;
            expected = line;
          }
        }
        expect(relocate(lines, anchor), expected, reason: '$lines, $anchor');
      }
    });

    test('a fold reads at most the window either side of its line', () {
      var reads = 0;
      final found = relocateFold(
        FoldAnchor.of(500, '## nowhere'),
        lineCount: 1000,
        lineAt: (line) {
          reads++;
          return 'x';
        },
      );
      expect(found, isNull);
      expect(reads, 2 * foldRelocationWindow + 1);
    });

    test('a thousand folds moved alike read about two lines each', () {
      // Three lines went in above a note with a heading every fourth line.
      final lines = [
        for (var i = 0; i < 4006; i++)
          if (i >= 6 && (i - 6) % 4 == 0) '## heading ${(i - 6) ~/ 4}' else 'x',
      ];
      var reads = 0;
      final taken = <int>{};
      var shift = 0;
      for (var i = 0; i < 1000; i++) {
        final anchor = FoldAnchor.of(i * 4 + 3, '## heading $i');
        final line = relocateFold(
          anchor,
          lineCount: lines.length,
          lineAt: (line) {
            reads++;
            return lines[line];
          },
          taken: taken,
          hint: shift,
        );
        expect(line, i * 4 + 6, reason: '$anchor');
        shift = line! - anchor.line;
        taken.add(line);
      }
      expect(reads, lessThan(2 * 1000 + 20));
    });
  });

  group('in the memento', () {
    final folds = [FoldAnchor.of(3, '- alpha'), FoldAnchor.of(8, '```dart')];

    test('they are written and read back', () {
      final memento = NoteMemento(selectionExtent: 5, folds: folds);
      final json = jsonDecode(jsonEncode(memento.toJson()));
      expect(NoteMemento.fromJson(json).folds, folds);
      expect(NoteMemento.fromJson(json), memento);
    });

    test('however many: nothing is dropped for their count', () {
      final many = [
        for (var line = 0; line < 20000; line += 2)
          FoldAnchor.of(line, '## heading $line'),
      ];
      final memento = NoteMemento(folds: many);
      final json = jsonDecode(jsonEncode(memento.toJson()));
      expect(NoteMemento.fromJson(json).folds, many);
      // Compact: a few bytes a fold, not the text of its line.
      expect(jsonEncode(memento.toJson()).length / many.length, lessThan(32));
    });

    test('a note with none folded writes none, and reads as unknown', () {
      const memento = NoteMemento(selectionExtent: 5, folds: []);
      expect(memento.toJson().containsKey('folds'), isFalse);
      expect(NoteMemento.fromJson(memento.toJson()).folds, isNull);
    });

    test('a malformed list is read for what is well formed', () {
      final read = NoteMemento.fromJson(const {
        'extent': 1,
        'folds': [
          {'l': 3, 'h': 7},
          'junk',
          {'l': 'x', 'h': 8},
          {'l': 4, 'h': 9},
        ],
      });
      expect(read.folds, [
        const FoldAnchor(line: 3, hash: 7),
        const FoldAnchor(line: 4, hash: 9),
      ]);
      expect(NoteMemento.fromJson(const {'folds': 'no'}).folds, isNull);
    });

    test('folds alone are a place worth keeping; none, nothing', () {
      expect(NoteMemento(folds: folds).isEmpty, isFalse);
      expect(const NoteMemento(folds: []).isEmpty, isTrue);
    });

    test('a memento that knows none keeps the ones it had, one that knows '
        'none are folded does not', () {
      final before = NoteMemento(selectionExtent: 1, folds: folds);
      const unknown = NoteMemento(selectionExtent: 2);
      expect(unknown.keepingScrollOf(before).folds, folds);
      expect(unknown.keepingScrollOf(before).selectionExtent, 2);
      const unfolded = NoteMemento(selectionExtent: 2, folds: []);
      expect(unfolded.keepingScrollOf(before).folds, isEmpty);
    });

    test('copyWith keeps them, and they are part of equality', () {
      final memento = NoteMemento(folds: folds, editorKind: 'source');
      expect(memento.copyWith(preview: true).folds, folds);
      expect(memento == const NoteMemento(editorKind: 'source'), isFalse);
      expect(
        memento == NoteMemento(folds: folds, editorKind: 'source'),
        isTrue,
      );
      expect(
        memento.hashCode,
        NoteMemento(folds: folds, editorKind: 'source').hashCode,
      );
    });

    test('the places of the notes closed keep them across a restart', () {
      final places = const NotePlaces().remember(
        'a.md',
        NoteMemento(selectionExtent: 4, folds: folds),
      );
      final back = NotePlaces.fromJson(jsonDecode(jsonEncode(places.toJson())));
      expect(back['a.md']?.folds, folds);
      // Only folds, nothing else: still a place.
      final onlyFolds = const NotePlaces().remember(
        'b.md',
        NoteMemento(folds: folds),
      );
      expect(onlyFolds['b.md']?.folds, folds);
    });
  });
}
