// The alignment of two Markdown texts of one chapter, block by block
// (#1534).
//
// Performance tests print; the absolutes do not gate (see test/perf).
// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/chapter_align.dart';
import 'package:niman/src/epub/edit/chapter_align_markdown.dart';

String _index(int at) => at < 0 ? '' : '$at';

String _entry(BlockAlign e) {
  final moved = e.moved ? '-moved' : '';
  return '${e.kind.name}$moved(${_index(e.oldIndex)},${_index(e.newIndex)})';
}

List<String> _kinds(ChapterAlignment a) => a.entries.map(_entry).toList();

void main() {
  group('blocks of two texts', () {
    test(
      'what reads the same is kept, whatever way the Markdown writes it',
      () {
        final a = alignChapterMarkdown(
          'Uno *due* tre.\n\nQuattro.',
          'Uno _due_ tre.\n\nQuattro.',
        );
        expect(_kinds(a), ['kept(0,0)', 'kept(1,1)']);
      },
    );

    test('a block with other words is changed, one added, one removed', () {
      final a = alignChapterMarkdown(
        'Uno due tre quattro.\n\nCinque sei.\n\nSette.',
        'Uno due tre quattro cinque.\n\nNuovo blocco qui.\n\nSette.',
      );
      expect(_kinds(a), [
        'changed(0,0)',
        'removed(1,)',
        'added(,1)',
        'kept(2,2)',
      ]);
    });

    test('a paragraph split is a block changed and one added', () {
      final a = alignChapterMarkdown(
        'Prima frase del testo. Seconda frase del testo.\n\nFine.',
        'Prima frase del testo.\n\nSeconda frase del testo.\n\nFine.',
      );
      expect(a.entries.map((e) => e.kind), [
        AlignKind.changed,
        AlignKind.added,
        AlignKind.kept,
      ]);
    });

    test('two paragraphs joined are a block changed and one removed', () {
      final a = alignChapterMarkdown(
        'Prima frase del testo.\n\nSeconda frase del testo.\n\nFine.',
        'Prima frase del testo. Seconda frase del testo.\n\nFine.',
      );
      expect(a.entries.map((e) => e.kind), [
        AlignKind.changed,
        AlignKind.removed,
        AlignKind.kept,
      ]);
    });

    test('a block that moved a little is kept, and says it moved', () {
      final a = alignChapterMarkdown(
        'Alfa uno.\n\nBeta due.\n\nGamma tre.',
        'Beta due.\n\nAlfa uno.\n\nGamma tre.',
      );
      expect(a.entries.where((e) => e.moved), hasLength(1));
      expect(a.entries.where((e) => e.kind == AlignKind.kept), hasLength(3));
    });

    test(
      'lines, list items, quotes and tables are blocks with their lines',
      () {
        final a = alignChapterMarkdown(
          '# Titolo\n\n- uno\n\n- due\n\n> citato\n\n'
              '| a | b |\n| --- | --- |\n| c | d |',
          '# Titolo\n\n- uno\n\n- tre\n\n> citato\n\n'
              '| a | b |\n| --- | --- |\n| c | d |',
        );
        expect(a.oldBlocks.map((b) => (b.firstLine, b.lastLine)), [
          (0, 0),
          (2, 2),
          (4, 4),
          (6, 6),
          (8, 10),
        ]);
        expect(a.entries.map((e) => e.kind), [
          AlignKind.kept,
          AlignKind.kept,
          AlignKind.removed,
          AlignKind.added,
          AlignKind.kept,
          AlignKind.kept,
        ]);
      },
    );

    test('a note cited by another number is the same note', () {
      final a = alignChapterMarkdown(
        'Testo[^1] e[^2].\n\n[^1]: Prima.\n\n[^2]: Seconda.',
        'Testo[^2] e[^1].\n\n[^1]: Seconda.\n\n[^2]: Prima.',
      );
      expect(a.entries.where((e) => e.kind == AlignKind.kept), isNotEmpty);
    });

    test('a note with other words is the note of its label', () {
      List<String> aligned(String before, String after) => [
        for (final e in alignChapterMarkdown(before, after).entries) '$e',
      ];
      // No word stayed.
      expect(aligned('a[^1]\n\n[^1]: wolf', 'a[^1]\n\n[^1]: fox'), [
        'kept(0, 0)',
        'changed(1, 1)',
      ]);
      // Another note says now what this one said.
      expect(
        aligned(
          'a[^1] b[^2]\n\n[^1]: wolf\n\n[^2]: fox',
          'a[^1] b[^2]\n\n[^1]: fox\n\n[^2]: fox',
        ),
        ['kept(0, 0)', 'changed(1, 1)', 'kept(2, 2)'],
      );
      // The words are more like another note's, or a paragraph's.
      expect(
        aligned(
          'the old grey wolf\n\na[^1] b[^2]\n\n[^1]: one two\n\n'
              '[^2]: red blue green',
          'x\n\na[^1] b[^2]\n\n[^1]: red blue black\n\n'
              '[^2]: the old grey fox',
        ),
        [
          'removed(0, -1)',
          'added(-1, 0)',
          'kept(1, 1)',
          'changed(2, 2)',
          'changed(3, 3)',
        ],
      );
      // One taken out, the other numbered anew.
      expect(
        aligned(
          'a[^1] b[^2]\n\n[^1]: one two\n\n[^2]: red blue green',
          'a b[^1]\n\n[^1]: red blue black',
        ),
        ['changed(0, 0)', 'removed(1, -1)', 'changed(2, 1)'],
      );
    });

    test('the generic alignment pairs by words', () {
      final entries = alignBlocks(
        [AlignBlock.of('a b c d'), AlignBlock.of('x y z')],
        [AlignBlock.of('a b c e'), AlignBlock.of('x y z')],
      );
      expect(entries.map((e) => e.kind), [AlignKind.changed, AlignKind.kept]);
    });
  });

  test('a chapter of 10000 blocks with a small edit is not quadratic', () {
    final blocks = [
      for (var i = 0; i < 10000; i++) 'Paragrafo numero $i con le sue parole.',
    ];
    final old = blocks.join('\n\n');
    final edited = [...blocks]
      ..[5000] = 'Paragrafo numero 5000 con altre parole.'
      ..insert(7000, 'Un blocco nuovo.')
      ..removeAt(2000);
    final clock = Stopwatch()..start();
    final a = alignChapterMarkdown(old, edited.join('\n\n'));
    final ms = clock.elapsedMilliseconds;
    print('10000 blocks, 3 edits aligned in $ms ms');
    expect(a.entries.where((e) => e.kind != AlignKind.kept), hasLength(3));
    expect(ms, lessThan(20000));
  });
}
