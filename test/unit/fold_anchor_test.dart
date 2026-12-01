// The folds a tab remembers (#1396): each as its line and what the line said,
// put back on the nearest line that still says the same, and written into the
// note's memento, which keeps them across a restart.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/fold_anchor.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:niman/src/workspace/note_places.dart';

void main() {
  group('what an anchor keeps of a line', () {
    test('its text, trimmed', () {
      expect(FoldAnchor.textOf('  ## Title  \t'), '## Title');
      expect(FoldAnchor.textOf(''), '');
    });

    test('at most textLimit units, never half of a surrogate pair', () {
      final long = 'a' * 200;
      expect(FoldAnchor.textOf(long).length, FoldAnchor.textLimit);
      final pair = '${'a' * (FoldAnchor.textLimit - 1)}\u{1F600}more';
      final kept = FoldAnchor.textOf(pair);
      expect(kept, 'a' * (FoldAnchor.textLimit - 1));
      expect(
        kept.codeUnits.every((unit) => unit < 0xD800 || unit > 0xDFFF),
        isTrue,
      );
    });

    test('and is written and read back', () {
      const anchor = FoldAnchor(line: 12, text: '- item');
      expect(FoldAnchor.fromJson(anchor.toJson()), anchor);
      expect(FoldAnchor.fromJson({'l': -1, 't': 'x'}), isNull);
      expect(FoldAnchor.fromJson({'l': 3, 't': ''}), isNull);
      expect(FoldAnchor.fromJson({'l': '3', 't': 'x'}), isNull);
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
    }) => relocateFold(
      anchor,
      lineCount: lines.length,
      lineAt: (line) => lines[line],
      taken: taken,
      window: window,
    );

    test('on its own line when it still says the same', () {
      final lines = ['a', '```dart', 'b'];
      expect(relocate(lines, const FoldAnchor(line: 1, text: '```dart')), 1);
    });

    test('on the nearest line that says it, the one below first', () {
      final lines = ['x', 'x', '## T', 'x', '## T', 'x'];
      // Equally far either side: what an edit above pushed down.
      expect(relocate(lines, const FoldAnchor(line: 3, text: '## T')), 4);
      expect(relocate(lines, const FoldAnchor(line: 5, text: '## T')), 4);
      expect(relocate(lines, const FoldAnchor(line: 0, text: '## T')), 2);
    });

    test('nowhere when no line says it within the window', () {
      final lines = List.generate(200, (i) => i == 150 ? '## T' : 'x');
      const anchor = FoldAnchor(line: 10, text: '## T');
      expect(relocate(lines, anchor), isNull);
      expect(relocate(lines, anchor, window: 140), 150);
      expect(relocate(lines, anchor, window: 139), isNull);
    });

    test('passing a line another anchor has', () {
      final lines = ['```', 'x', '```'];
      const anchor = FoldAnchor(line: 0, text: '```');
      expect(relocate(lines, anchor, taken: {0}), 2);
      expect(relocate(lines, anchor, taken: {0, 2}), isNull);
    });

    test('a line past the note is looked around, not read', () {
      final lines = ['## T'];
      const anchor = FoldAnchor(line: 100, text: '## T');
      expect(relocate(lines, anchor), isNull);
      expect(relocate(lines, anchor, window: 120), 0);
    });

    test('it finds what a slow search over every line finds', () {
      final random = Random(1396);
      for (var round = 0; round < 200; round++) {
        final lines = [
          for (var i = 0; i < 1 + random.nextInt(40); i++)
            ['a', 'b', 'c'][random.nextInt(3)],
        ];
        final anchor = FoldAnchor(
          line: random.nextInt(60) - 5,
          text: ['a', 'b', 'c', 'd'][random.nextInt(4)],
        );
        // The slow answer: every line that says it, the nearest, the one below
        // first among two equally near.
        int? expected;
        var best = 1 << 30;
        for (var line = 0; line < lines.length; line++) {
          if (lines[line] != anchor.text) continue;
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
  });

  group('in the memento', () {
    const folds = [
      FoldAnchor(line: 3, text: '- alpha'),
      FoldAnchor(line: 8, text: '```dart'),
    ];

    test('they are written and read back', () {
      const memento = NoteMemento(selectionExtent: 5, folds: folds);
      final json = jsonDecode(jsonEncode(memento.toJson()));
      expect(NoteMemento.fromJson(json).folds, folds);
      expect(NoteMemento.fromJson(json), memento);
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
          {'l': 3, 't': 'a'},
          'junk',
          {'l': 'x', 't': 'b'},
          {'l': 4, 't': 'c'},
        ],
      });
      expect(read.folds, [
        const FoldAnchor(line: 3, text: 'a'),
        const FoldAnchor(line: 4, text: 'c'),
      ]);
      expect(NoteMemento.fromJson(const {'folds': 'no'}).folds, isNull);
    });

    test('folds alone are a place worth keeping; none, nothing', () {
      expect(const NoteMemento(folds: folds).isEmpty, isFalse);
      expect(const NoteMemento(folds: []).isEmpty, isTrue);
    });

    test('a memento that knows none keeps the ones it had, one that knows '
        'none are folded does not', () {
      const before = NoteMemento(selectionExtent: 1, folds: folds);
      const unknown = NoteMemento(selectionExtent: 2);
      expect(unknown.keepingScrollOf(before).folds, folds);
      expect(unknown.keepingScrollOf(before).selectionExtent, 2);
      const unfolded = NoteMemento(selectionExtent: 2, folds: []);
      expect(unfolded.keepingScrollOf(before).folds, isEmpty);
    });

    test('copyWith keeps them, and they are part of equality', () {
      const memento = NoteMemento(folds: folds, editorKind: 'source');
      expect(memento.copyWith(preview: true).folds, folds);
      expect(memento == const NoteMemento(editorKind: 'source'), isFalse);
      expect(
        memento == const NoteMemento(folds: folds, editorKind: 'source'),
        isTrue,
      );
      expect(
        memento.hashCode,
        const NoteMemento(folds: folds, editorKind: 'source').hashCode,
      );
    });

    test('the places of the notes closed keep them across a restart', () {
      final places = const NotePlaces().remember(
        'a.md',
        const NoteMemento(selectionExtent: 4, folds: folds),
      );
      final back = NotePlaces.fromJson(jsonDecode(jsonEncode(places.toJson())));
      expect(back['a.md']?.folds, folds);
      // Only folds, nothing else: still a place.
      final onlyFolds = const NotePlaces().remember(
        'b.md',
        const NoteMemento(folds: folds),
      );
      expect(onlyFolds['b.md']?.folds, folds);
    });
  });
}
