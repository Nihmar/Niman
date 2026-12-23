// Where a file was annotated (#285): the links of a note to a place of a
// file, each with the annotation — the section — it belongs to.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';

void main() {
  const note =
      '---\n'
      'annotates: "[[Books/Dune.pdf]]"\n'
      '---\n'
      '\n'
      '## Dune, p. 3\n'
      '\n'
      '> A passage.\n'
      '> — [[Books/Dune.pdf#page=3&chars=4-9|Dune, p. 3]]\n'
      '\n'
      'A comment linking [[Other note]] and [[Other.pdf#page=1]].\n'
      '\n'
      '## Dune, p. 8\n'
      '\n'
      '[Dune, p. 8](<Books/Dune.pdf#page=8>)\n';

  test('each link to a place, at the section it belongs to', () {
    final links = annotationLinksIn(note);
    expect(
      [for (final l in links) l.target],
      ['Books/Dune.pdf', 'Other.pdf', 'Books/Dune.pdf'],
    );
    final first = links.first;
    expect(first.place, const PdfLocation(page: 3, chars: (start: 4, end: 9)));
    expect(first.markdown, isFalse);
    expect(first.title, 'Dune, p. 3');
    expect(note.substring(first.offset), startsWith('## Dune, p. 3'));
    // A link in the same section opens at the same heading.
    expect(links[1].offset, first.offset);
    final last = links.last;
    expect(last.markdown, isTrue);
    expect(last.place, const PdfLocation(page: 8));
    expect(note.substring(last.offset), startsWith('## Dune, p. 8'));
  });

  test(
    'an annotation carries its quote and what was said under it (#1485)',
    () {
      final links = annotationLinksIn(note);
      final first = links.first;
      expect(first.quote, 'A passage.');
      expect(
        first.comment,
        'A comment linking [[Other note]] and [[Other.pdf#page=1]].',
      );
      // The next section is its own: a place with nothing quoted says nothing.
      expect(links.last.quote, isEmpty);
      expect(links.last.comment, isEmpty);
      // A link in a comment is no quote's.
      expect(links[1].quote, isEmpty);
    },
  );

  test('a link above every heading opens at its own line', () {
    final links = annotationLinksIn('Intro.\nSee [[a.pdf#page=2]].\n');
    expect(links.single.title, isNull);
    expect(links.single.offset, 'Intro.\n'.length);
  });

  test('a `#` line inside a fence is not a heading (#374)', () {
    const note =
        '## Dune, p. 3\n'
        '\n'
        '> A passage.\n'
        '> — [[Books/Dune.pdf#page=3|Dune, p. 3]]\n'
        '\n'
        '```\n'
        '# not a heading\n'
        '```\n'
        '\n'
        '[Dune, p. 8](<Books/Dune.pdf#page=8>)\n';
    final last = annotationLinksIn(note).last;
    expect(last.place, const PdfLocation(page: 8));
    expect(last.title, 'Dune, p. 3');
    expect(note.substring(last.offset), startsWith('## Dune, p. 3'));
  });

  test('a link to a heading, or to no place, is no mark', () {
    expect(annotationLinksIn('[[Note#Heading]] [x](a.md) [[a.pdf]]'), isEmpty);
  });

  group('a highlight (#626)', () {
    const highlights =
        '## Dune, p. 3\n'
        '\n'
        '> A passage.\n'
        '> — [[Books/Dune.pdf#page=3&chars=4-9|Dune, p. 3]]\n'
        '\n'
        'A comment.\n'
        '\n'
        r'> The spice \#must'
        '\n'
        '> flow.\n'
        '> — [[Books/Dune.pdf#page=4&chars=0-20&highlight=blue|Dune, p. 4]]\n'
        '\n'
        '[Dune, p. 5](Books/Dune.pdf#page=5&highlight=pink)\n';

    test('is its own quote, under whatever heading it falls', () {
      final links = annotationLinksIn(highlights);
      expect(
        [for (final l in links) l.highlight],
        [null, HighlightColour.blue, HighlightColour.pink],
      );
      final blue = links[1];
      expect(blue.title, isNull);
      expect(
        blue.place,
        const PdfLocation(page: 4, chars: (start: 0, end: 20)),
      );
      expect(blue.quote, 'The spice #must flow.');
      expect(
        highlights.substring(blue.offset, blue.end),
        r'> The spice \#must'
        '\n'
        '> flow.\n'
        '> — [[Books/Dune.pdf#page=4&chars=0-20&highlight=blue|Dune, p. 4]]\n',
      );
    });

    test('a link on a line of its own is its own quote', () {
      final pink = annotationLinksIn(highlights).last;
      expect(highlights.substring(pink.offset, pink.end), endsWith('pink)\n'));
      expect(pink.quote, isEmpty);
    });

    test('a tidied link folded into its quote keeps the quote (#1183)', () {
      const merged =
          '> The spice must flow. — '
          '[[Books/Dune.pdf#page=34&chars=0-20&highlight=green|Dune, p. 34]]\n';
      final green = annotationLinksIn(merged).single;
      expect(green.quote, 'The spice must flow.');
      expect(green.highlight, HighlightColour.green);
      expect(green.offset, 0);
      expect(green.end, merged.length);
      // The whole line is the quote: what removing it takes away.
      expect(merged.substring(green.offset, green.end), merged);
    });

    test('a folded link under a wrapped quote keeps all of it (#1183)', () {
      const merged =
          '> The spice must flow.\n'
          '> And keep flowing. — '
          '[[Books/Dune.pdf#page=34&chars=20-40&highlight=green|Dune, p. 34]]\n';
      final green = annotationLinksIn(merged).single;
      expect(green.quote, 'The spice must flow. And keep flowing.');
      expect(green.offset, 0);
      expect(green.end, merged.length);
    });

    test('an annotation has no colour and no end, and keeps its quote', () {
      final first = annotationLinksIn(highlights).first;
      expect(first.end, isNull);
      expect(first.highlight, isNull);
      // What it quotes is read for the cards made of it (#1485).
      expect(first.quote, isNotEmpty);
      expect(first.title, 'Dune, p. 3');
    });

    test('a colour the app does not know is an annotation', () {
      final link = annotationLinksIn(
        '[[Books/Dune.pdf#page=4&highlight=mauve]]\n',
      ).single;
      expect(link.highlight, isNull);
    });
  });

  group('a bookmark (#1573)', () {
    const bookmarks =
        '## Dune, p. 3\n'
        '\n'
        '> A passage.\n'
        '> — [[Books/Dune.pdf#page=3&chars=4-9|Dune, p. 3]]\n'
        '\n'
        'A comment.\n'
        '\n'
        '> The spice must\n'
        '> — [[Books/Dune.pdf#page=4&chars=0-14&bookmark=1|Spice]]\n'
        '\n'
        '> — [Page 5](Books/Dune.pdf#page=5&bookmark=1)\n';

    test('is its own quote, named by its label, and no comment', () {
      final links = annotationLinksIn(bookmarks);
      expect([for (final l in links) l.bookmark], [false, true, true]);
      expect(links.first.comment, 'A comment.');
      final spice = links[1];
      expect(spice.title, isNull);
      expect(spice.label, 'Spice');
      expect(spice.quote, 'The spice must');
      expect(
        spice.place,
        const PdfLocation(page: 4, chars: (start: 0, end: 14)),
      );
      expect(
        bookmarks.substring(spice.offset, spice.end),
        '> The spice must\n'
        '> — [[Books/Dune.pdf#page=4&chars=0-14&bookmark=1|Spice]]\n',
      );
      expect(links.last.label, 'Page 5');
      expect(links.last.quote, isEmpty);
    });

    test('is no highlight, whatever else its link says', () {
      final link = annotationLinksIn(
        '> — [[a.pdf#page=4&highlight=green&bookmark=1|x]]\n',
      ).single;
      expect(link.bookmark, isTrue);
      expect(link.highlight, isNull);
    });

    test('a key that says otherwise makes none', () {
      for (final key in ['bookmark=0', 'bookmark=10', 'xbookmark=1']) {
        expect(
          annotationLinksIn('[[a.pdf#page=4&$key|x]]\n').single.bookmark,
          isFalse,
          reason: key,
        );
      }
    });
  });

  test('a comic annotation with its picture: the link and area, at its '
      'heading (#1420)', () {
    const comic =
        '## Page 12\n'
        '\n'
        '![[Saga - p12 - 4f3a.jpg]]\n'
        '\n'
        '[[Comics/Saga.cbz#page=12&area=52,27,96,50|Page 12]]\n'
        '\n'
        'Look.\n';
    final links = annotationLinksIn(comic);
    expect(links, hasLength(1));
    expect(links.single.target, 'Comics/Saga.cbz');
    expect(links.single.title, 'Page 12');
    expect(links.single.offset, 0);
    expect(
      links.single.place,
      const PdfLocation(
        page: 12,
        area: (left: 52.0, top: 27.0, right: 96.0, bottom: 50.0),
      ),
    );
  });
}
