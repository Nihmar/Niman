// The alignment of the blocks of two texts of one chapter (#1534): what was
// kept, changed, added and removed, with a block split, joined and moved
// told as what it is, and no more work than the edit asks for.
//
// Performance tests print; the absolutes do not gate (see test/perf).
// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_align.dart';

void main() {
  group('blocks', () {
    test('a block with other words is changed, the rest kept', () {
      final entries = alignBlocks(
        [AlignBlock.of('a b c d'), AlignBlock.of('x y z')],
        [AlignBlock.of('a b c e'), AlignBlock.of('x y z')],
      );
      expect(entries.map((e) => e.kind), [AlignKind.changed, AlignKind.kept]);
    });

    test('one block split in two is one changed and one added', () {
      final entries = alignBlocks(
        [AlignBlock.of('prima frase del testo seconda frase del testo')],
        [
          AlignBlock.of('prima frase del testo'),
          AlignBlock.of('seconda frase del testo'),
        ],
      );
      expect(entries.map((e) => e.kind), [AlignKind.changed, AlignKind.added]);
    });

    test('two joined are one changed and one removed', () {
      final entries = alignBlocks(
        [
          AlignBlock.of('prima frase del testo'),
          AlignBlock.of('seconda frase del testo'),
        ],
        [AlignBlock.of('prima frase del testo seconda frase del testo')],
      );
      expect(entries.map((e) => e.kind), [
        AlignKind.changed,
        AlignKind.removed,
      ]);
    });

    test('a block that moved is kept, moved', () {
      final entries = alignBlocks(
        [
          AlignBlock.of('alfa uno'),
          AlignBlock.of('beta due'),
          AlignBlock.of('gamma tre'),
        ],
        [
          AlignBlock.of('beta due'),
          AlignBlock.of('alfa uno'),
          AlignBlock.of('gamma tre'),
        ],
      );
      expect(entries.where((e) => e.moved), hasLength(1));
    });

    test('a key says what makes two blocks the same', () {
      final entries = alignBlocks(
        [
          const AlignBlock('k', ['a']),
        ],
        [
          const AlignBlock('k', ['b']),
        ],
      );
      expect(entries.single.kind, AlignKind.kept);
    });
  });

  group('where characters went', () {
    test('what is the same is in runs, in order', () {
      final runs = keptRuns(
        'Il capitano rideva ancora.',
        'Il vecchio capitano rideva molto ancora.',
      );
      expect(runs.first, (oldStart: 0, newStart: 0, length: 3));
      const old = 'Il capitano rideva ancora.';
      const neu = 'Il vecchio capitano rideva molto ancora.';
      for (final r in runs) {
        expect(
          old.substring(r.oldStart, r.oldStart + r.length),
          neu.substring(r.newStart, r.newStart + r.length),
        );
      }
      final kept = runs.fold<int>(0, (n, r) => n + r.length);
      expect(kept, greaterThan(old.length - 3));
    });

    test('a word changed inside keeps what stays of it', () {
      final runs = keptRuns('tempestosa', 'tempestuosa');
      expect(runs.map((r) => r.length).reduce((a, b) => a + b), 10);
    });

    test('short words of one shape are not aligned by their spaces', () {
      final runs = keptRuns('a b a b a b a', 'a b a b a b');
      expect(runs.first, (oldStart: 0, newStart: 0, length: 11));
      expect(runs, hasLength(1));
    });

    test('a deleted text has no run', () {
      expect(keptRuns('abc', 'xyz'), isEmpty);
      expect(keptRuns('', 'xyz'), isEmpty);
    });
  });

  test('10000 blocks with a small edit are not aligned in quadratic time', () {
    final blocks = [
      for (var i = 0; i < 10000; i++)
        AlignBlock.of('Paragrafo numero $i con le sue parole.'),
    ];
    final edited = [...blocks]
      ..[5000] = AlignBlock.of('Paragrafo numero 5000 con altre parole.')
      ..insert(7000, AlignBlock.of('Un blocco nuovo.'))
      ..removeAt(2000);
    final clock = Stopwatch()..start();
    final entries = alignBlocks(blocks, edited);
    final ms = clock.elapsedMilliseconds;
    print('10000 blocks, 3 edits aligned in $ms ms');
    expect(entries.where((e) => e.kind != AlignKind.kept), hasLength(3));
    expect(ms, lessThan(20000));
  });
}
