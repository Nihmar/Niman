// A mark found by its words when its characters are not them (#1536): once
// where they are, not drawn where they are nowhere, left where it is when
// they are said twice, and nothing done for a mark that is where it says.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_mark_places.dart';
import 'package:niman/src/epub/epub_marks.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';

const String _file = 'OEBPS/ch2.xhtml';
const List<String> _one = [
  'Alpha opens the first chapter.',
  'Beta has a long sentence about quokkas in it.',
];
const List<String> _two = [
  'Gamma opens the second chapter.',
  'Delta says nothing twice. Delta says nothing twice.',
  'Epsilon speaks of the walrus and the carpenter.',
];

/// Two chapters of a few paragraphs: the second opens at line 8.
EpubDocument _book() {
  final first = _one.join('\n\n').split('\n');
  final lines = [...first, '', '---', '', ..._two.join('\n\n').split('\n')];
  final markdown = '${lines.join('\n')}\n';
  return EpubDocument(
    title: 'Two',
    markdown: markdown,
    lineCount: lines.length,
    contents: const [],
    pictures: const {},
    links: const [],
    chapters: [
      (file: 'OEBPS/ch1.xhtml', line: 0),
      (file: _file, line: first.length + 3),
    ],
    counts: EpubCounts.of(markdown),
  );
}

AnnotationMark _mark(
  int line,
  int start,
  int end,
  String quote, {
  int offset = 0,
}) => AnnotationMark(
  note: 'Two.md',
  offset: offset,
  place: EpubLocation(
    chapter: _file,
    line: line,
    chars: (start: start, end: end),
  ),
  highlight: HighlightColour.yellow,
  quote: quote,
);

void main() {
  final document = _book();
  const walrus = 'the walrus and the carpenter';
  // Epsilon is the third paragraph of the second chapter: line 4 of it.
  final at = _two[2].indexOf(walrus);

  Map<int, MarkPlacement> place(List<AnnotationMark> marks) =>
      placeMarks(document.markdown, probesFor(document, marks));

  test('a mark where it says is left alone: nothing is answered', () {
    expect(place([_mark(4, at, at + walrus.length, walrus)]), isEmpty);
  });

  test('a mark whose quote is spaced as a selection spaces it is as well', () {
    expect(
      place([
        _mark(4, at, at + walrus.length, '  the walrus\nand the carpenter '),
      ]),
      isEmpty,
    );
  });

  test('a quote the user touched does not contradict its characters', () {
    for (final quote in [
      '[!quote] A title the walrus and the carpenter',
      'the walrus and the carpenter and my comment on them',
      'The *walrus*, and the carpenter',
      'the walrus [...] carpenter',
      'the walrus and the carpenter (my italics)',
    ]) {
      expect(
        place([_mark(4, at, at + walrus.length, quote)]),
        isEmpty,
        reason: quote,
      );
    }
  });

  test('a mark is lost only when nothing like it is where it says', () {
    // Not in the chapter, and the paragraph at its characters says nothing of
    // it: taken out.
    final lost = place([_mark(4, 0, 5, 'a passage taken out')]).values.single;
    expect(lost.placing, MarkPlacing.lost);
    // Not in the chapter as quoted, but its words are where it says.
    expect(
      place([_mark(4, at, at + walrus.length, 'the walrus and a carpenter')]),
      isEmpty,
    );
  });

  test('a mark whose characters are another text finds its words', () {
    final found = place([_mark(2, 3, 9, walrus)]).values.single;
    expect(found.placing, MarkPlacing.found);
    expect(found.line, 4);
    expect(found.chars, (start: at, end: at + walrus.length));
  });

  test('a mark whose words are nowhere is lost', () {
    final found = place([_mark(4, 0, 5, 'a passage taken out')]).values.single;
    expect(found.placing, MarkPlacing.lost);
  });

  test('words said twice leave the mark where it is', () {
    expect(place([_mark(2, 0, 5, 'Delta says nothing twice.')]), isEmpty);
  });

  test('a mark with no quote, or no characters, is not looked at', () {
    expect(
      probesFor(document, [
        _mark(4, 0, 5, ''),
        const AnnotationMark(
          note: 'Two.md',
          offset: 0,
          place: EpubLocation(chapter: _file, line: 4),
          quote: 'whatever',
        ),
      ]),
      isEmpty,
    );
  });

  group('the cache', () {
    test(
      'draws a mark where its words are, and not one that is nowhere',
      () async {
        final calls = Completer<void>();
        final drawn = EpubBlockMarksCache(onPlaced: calls.complete);
        final marks = [
          _mark(2, 3, 9, walrus),
          _mark(4, 0, 5, 'a passage taken out', offset: 1),
        ];
        // At first, as they say.
        expect(drawn.of(document, marks), hasLength(2));
        await calls.future;
        final now = drawn.of(document, marks);
        expect(now, hasLength(1));
        expect(
          now.single.line,
          document.lineOfLocation(const EpubLocation(chapter: _file, line: 4)),
        );
        expect(now.single.chars, (start: at, end: at + walrus.length));
        expect(
          drawn.between(document, marks, now.single.line, now.single.line + 1),
          [marks.first],
        );
        drawn.dispose();
      },
    );

    test(
      'a book whose marks all match answers once and says nothing',
      () async {
        var heard = 0;
        final cache = EpubBlockMarksCache(onPlaced: () => heard++);
        final marks = [_mark(4, at, at + walrus.length, walrus)];
        final first = cache.of(document, marks);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(heard, 0);
        expect(identical(cache.of(document, marks), first), isTrue);
        cache.dispose();
      },
    );

    test('a link of a companion goes to where the words are', () async {
      final calls = Completer<void>();
      final cache = EpubBlockMarksCache(onPlaced: calls.complete);
      final mark = _mark(2, 3, 9, walrus);
      cache.of(document, [mark]);
      await calls.future;
      final place = cache.followed(mark.place as EpubLocation, [mark]);
      expect(place.line, 4);
      expect(place.chars, (start: at, end: at + walrus.length));
      const other = EpubLocation(chapter: _file, line: 2);
      expect(cache.followed(other, [mark]), other);
      cache.dispose();
    });
  });
}
