// A note's links to a book, and the quotes they close, followed after the
// book's chapter was edited (#1536): only the places and the passages move.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/epub_place_rewrite.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';

const String _chapter = 'OEBPS/ch1.xhtml';
const String _a = 'The first paragraph says nothing of interest to anyone.';
const String _b = 'Second, a long sentence about quokkas and other marsupials.';
const String _c = 'Third has the walrus, the carpenter and some oysters.';

String _md(List<String> paragraphs) => '${paragraphs.join('\n\n')}\n';

Annotation _annotation(
  String md,
  String words, {
  String comment = '',
  bool highlight = false,
  String file = 'Books/Dune.epub',
}) {
  for (final block in drawnBlocksOf(md)) {
    final at = block.text.indexOf(words);
    if (at == -1) continue;
    final made = Annotation(
      path: file,
      place: EpubLocation(
        chapter: _chapter,
        line: block.startLine,
        chars: (start: at, end: at + words.length),
      ),
      label: 'Dune, One',
      quote: words,
      comment: comment,
    );
    return highlight ? made.highlighted(HighlightColour.green) : made;
  }
  throw StateError(words);
}

({String? text, List<EpubPlaceChange> changes}) _rewrite(
  String note,
  String before,
  String after, {
  bool quotes = true,
  String book = 'Books/Dune.epub',
}) {
  final moves = ChapterMoves.between(before, after);
  return rewriteEpubPlaces(
    note,
    isBook: (spot) => spot.target == book,
    movesOf: (chapter) => chapter == _chapter ? moves : null,
    quotes: quotes,
  );
}

void main() {
  final before = _md([_a, _b, _c]);
  final after = _md(['A new paragraph above.', _a, _b, _c]);
  const words = 'long sentence about quokkas';

  String companion(Annotation a, {LinkType type = LinkType.wikilink}) =>
      '---\nannotates: "[[Books/Dune.epub]]"\n---\n\n'
      '${a.toMarkdown(linkType: type)}';

  test('an annotation follows its paragraph, its comment untouched', () {
    final note = companion(
      _annotation(before, words, comment: 'See long sentence about quokkas.'),
    );
    final rewritten = _rewrite(note, before, after).text!;
    expect(rewritten, contains('line=4'));
    expect(rewritten, contains('See long sentence about quokkas.'));
    expect(rewritten, contains('> long sentence about quokkas\n'));
    expect(rewritten.replaceAll('line=4', 'line=2'), note);
  });

  test('a Markdown link is followed as a wikilink is', () {
    final note = companion(_annotation(before, words), type: LinkType.markdown);
    final rewritten = _rewrite(note, before, after).text!;
    expect(rewritten, contains('Books/Dune.epub#chapter=OEBPS/ch1.xhtml'));
    expect(rewritten, contains('&line=4&'));
  });

  test('the quote of a passage whose words were edited is written again', () {
    final edited = _md([
      _a,
      _b.replaceFirst('sentence about', 'sentence almost entirely about'),
      _c,
    ]);
    final note = companion(_annotation(before, words));
    final rewritten = _rewrite(note, before, edited).text!;
    expect(
      rewritten,
      contains('> long sentence almost entirely about quokkas\n'),
    );
    final link = annotationLinksIn(rewritten).single;
    expect(link.passage, 'long sentence almost entirely about quokkas');
    final place = link.place as EpubLocation;
    expect(place.chars!.end - place.chars!.start, link.passage.length);
  });

  test('a quote with marks in it is written as the note writes one', () {
    final marked = _md([
      _a,
      'Second has [a] *star* and more words after it.',
      _c,
    ]);
    final edited = _md([
      _a,
      'Second has [a] *star* and some more words after it.',
      _c,
    ]);
    final note = companion(_annotation(marked, 'has [a] star and more words'));
    final rewritten = _rewrite(note, marked, edited).text!;
    expect(
      annotationLinksIn(rewritten).single.passage,
      'has [a] star and some more words',
    );
  });

  test('a passage that is gone keeps its quote and its link', () {
    final note = companion(_annotation(before, words));
    final result = _rewrite(note, before, _md([_a, _c]));
    expect(result.text, isNull);
    expect(result.changes.single.move.kind, MoveKind.gone);
  });

  group('a bookmark (#1573)', () {
    const first = 'Second, a long sentence';
    Annotation bookmark() {
      final place = _annotation(before, first).place;
      return Annotation(
        path: 'Books/Dune.epub',
        place: place,
        label: 'Quokkas [one]',
        quote: first,
        bookmark: true,
      );
    }

    for (final type in LinkType.values) {
      test('is moved, its name and its key kept (${type.name})', () {
        final note = companion(bookmark(), type: type);
        final moved = _rewrite(note, before, after).text!;
        final was = annotationLinksIn(note).single;
        final now = annotationLinksIn(moved).single;
        expect(now.bookmark, isTrue);
        expect(now.label, was.label);
        expect(now.quote, first);
        expect((now.place as EpubLocation).line, 4);
      });

      test('of a paragraph taken out quotes what is there (${type.name})', () {
        final note = companion(bookmark(), type: type);
        final gone = _md([_a, _c]);
        final moved = _rewrite(note, before, gone).text!;
        final now = annotationLinksIn(moved).single;
        expect(now.bookmark, isTrue);
        expect(now.label, 'Quokkas (one)');
        final chars = (now.place as EpubLocation).chars!;
        expect(_c.substring(chars.start, chars.end), now.quote);
        // Followed again, nothing moves twice.
        expect(_rewrite(moved, before, gone).text, isNull);
      });
    }

    test('words replaced in it are replaced in its quote', () {
      final edited = _md([
        for (final p in [_a, _b, _c]) p.replaceAll('sentence', 'story'),
      ]);
      final moved = _rewrite(companion(bookmark()), before, edited).text!;
      final now = annotationLinksIn(moved).single;
      expect(now.quote, 'Second, a long story');
    });

    test('out of a companion its link follows as a link', () {
      final note = companion(bookmark());
      final result = _rewrite(note, before, _md([_a, _c]), quotes: false);
      expect(result.text, isNull);
    });
  });

  test('a link to another file or another chapter is left alone', () {
    final other = companion(
      _annotation(before, words, file: 'Books/Other.epub'),
    );
    expect(_rewrite(other, before, after).text, isNull);
    final moves = ChapterMoves.between(before, after);
    final note = companion(_annotation(before, words));
    final result = rewriteEpubPlaces(
      note,
      isBook: (_) => true,
      movesOf: (chapter) => chapter == 'OEBPS/ch2.xhtml' ? moves : null,
      quotes: true,
    );
    expect(result.text, isNull);
  });

  test('a link out of a companion moves, and has no quote to rewrite', () {
    const link =
        '[[Books/Dune.epub#chapter=OEBPS%2Fch1.xhtml&line=2&chars=3-9|Dune]]';
    final rewritten = _rewrite('See $link, and the rest.\n', before, after);
    expect(rewritten.text, contains('line=4&chars=3-9'));
    expect(rewritten.text, startsWith('See '));
    expect(rewritten.text, endsWith(', and the rest.\n'));
  });

  test('a link with no characters follows its line', () {
    const note =
        'Go to [[Books/Dune.epub#chapter=OEBPS%2Fch1.xhtml&line=2|there]].\n';
    expect(_rewrite(note, before, after).text, contains('&line=4|'));
  });

  test('a highlight keeps its colour; the gathered section follows too', () {
    final highlight = _annotation(before, words, highlight: true);
    final said = _annotation(
      before,
      words,
      comment: 'Said.',
    ).toMarkdown(linkType: LinkType.wikilink).split('\n').skip(2).join('\n');
    final note =
        '${companion(highlight)}\n'
        '<!-- niman:gathered -->\n\n## Marks\n\n### One\n\n$said\n'
        '<!-- /niman:gathered -->\n';
    final rewritten = _rewrite(note, before, after).text!;
    expect('line=4'.allMatches(rewritten), hasLength(2));
    expect(rewritten, contains('highlight='));
    expect(rewritten, contains('## Marks'));
    expect(rewritten, contains('Said.'));
  });

  test('a page of the quote is not a place: another key is left alone', () {
    const note =
        'See [[Books/Dune.pdf#page=3&chars=1-4|p. 3]] and '
        '[[Books/Dune.epub#chapter=OEBPS%2Fch1.xhtml&line=2|there]].\n';
    final result = _rewrite(note, before, after);
    expect(result.text, contains('Books/Dune.pdf#page=3&chars=1-4'));
    expect(result.text, contains('line=4|there'));
  });

  test('moved again, nothing moves twice: found by its quote', () {
    final note = companion(_annotation(before, words));
    final once = _rewrite(note, before, after).text!;
    final again = _rewrite(once, before, after);
    expect(again.text, isNull);
    expect(again.changes.single.move.kind, MoveKind.kept);
  });

  const link =
      '[[Books/Dune.epub#chapter=OEBPS/ch1.xhtml&line=2&chars=10-37|Dune]]';

  test('a note that opens with the link follows it', () {
    final result = _rewrite('$link and more.\n', before, after);
    expect(
      result.text,
      startsWith('[[Books/Dune.epub#chapter=OEBPS/ch1.xhtml'),
    );
    expect(result.text, contains('line=4&chars=10-37|Dune]] and more.'));
  });

  group('a Markdown link', () {
    const href = 'Books/Dune.epub#chapter=OEBPS/ch1.xhtml&line=2';

    test('whose label says its destination has its destination moved', () {
      final result = _rewrite('[$href]($href)\n', before, after).text!;
      expect(result, '[$href](${href.replaceAll('line=2', 'line=4')})\n');
    });

    test('with an angled destination and a title keeps both', () {
      final result = _rewrite('[x](<$href> "A title")\n', before, after).text!;
      expect(
        result,
        '[x](<${href.replaceAll('line=2', 'line=4')}> "A title")\n',
      );
    });

    test('to a file with a space in its name, written either way', () {
      for (final written in ['My Books/Dune.epub', 'My%20Books/Dune.epub']) {
        final note = written.contains('%')
            ? '[x]($written#chapter=OEBPS/ch1.xhtml&line=2)\n'
            : '[x](<$written#chapter=OEBPS/ch1.xhtml&line=2>)\n';
        final result = _rewrite(
          note,
          before,
          after,
          book: 'My Books/Dune.epub',
        );
        expect(result.text, contains('&line=4'), reason: written);
        expect(result.text, startsWith('[x]('), reason: written);
      }
    });
  });

  group('a quote the user touched', () {
    const rest = '> — $link\n';
    final variants = {
      'a callout above it': '> [!quote] Title\n> long sentence about quokkas\n',
      'a comment under it':
          '> long sentence about quokkas\n> my comment on it\n',
      'emphasis': '> long *sentence* about quokkas\n',
      'other punctuation': '> long, sentence, about quokkas\n',
      'words left out': '> long sentence [...] quokkas\n',
      'a remark of theirs after it': '> long sentence about quokkas (my own)\n',
      'another case': '> LONG sentence about quokkas\n',
    };
    final edited = _md([
      _a,
      _b.replaceFirst('sentence about', 'sentence almost entirely about'),
      _c,
    ]);

    for (final MapEntry(:key, :value) in variants.entries) {
      test('with $key: the link follows, the quote is left', () {
        final note = '## Dune\n\n$value$rest';
        final moved = _rewrite(note, before, after);
        expect(moved.changes.single.move.kind, MoveKind.moved, reason: key);
        expect(moved.text, note.replaceAll('line=2', 'line=4'), reason: key);
        final changed = _rewrite(note, before, edited);
        final move = changed.changes.single.move;
        expect(move.kind, MoveKind.edited, reason: key);
        expect(move.quote, isNull, reason: key);
        expect(move.quoteKept, isTrue, reason: key);
        expect(changed.text, contains('chars=10-'), reason: key);
        expect(changed.text, contains(value), reason: key);
      });

      test('with $key: moved again, nothing moves twice', () {
        final note = '## Dune\n\n$value$rest';
        final once = _rewrite(note, before, after).text!;
        expect(_rewrite(once, before, after).text, isNull, reason: key);
        final twice = _rewrite(note, before, edited).text!;
        expect(_rewrite(twice, before, edited).text, isNull, reason: key);
      });
    }

    test('a line after the link is theirs too', () {
      const note = '> long sentence about quokkas\n$rest\nTheir remark.\n';
      final result = _rewrite(note, before, after).text!;
      expect(result, note.replaceAll('line=2', 'line=4'));
    });
  });

  test('a quote in a list item keeps its indent and its marks', () {
    final edited = _md([
      _a,
      _b.replaceFirst('sentence about', 'sentence almost entirely about'),
      _c,
    ]);
    const note = '- an item\n\n  > long sentence about quokkas\n  > — $link\n';
    final result = _rewrite(note, before, edited).text!;
    expect(
      result,
      startsWith(
        '- an item\n\n  > long sentence almost entirely about quokkas\n  > — ',
      ),
    );
    const folded = '- an item\n\n  > long sentence about quokkas — $link\n';
    expect(
      _rewrite(folded, before, edited).text,
      startsWith(
        '- an item\n\n  > long sentence almost entirely about quokkas — ',
      ),
    );
    const nested = '> > long sentence about quokkas\n> > — $link\n';
    expect(
      _rewrite(nested, before, edited).text,
      startsWith('> > long sentence almost entirely about quokkas\n> > — '),
    );
  });
}
