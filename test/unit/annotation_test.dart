// An annotation of a PDF or a book (#284) as its companion note holds it:
// a heading naming the place, the passage quoted with the link back to
// it, the comment. A highlight (#626): the quote and its link alone.
//
// A link is written in pieces, which run on without spaces.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/annotations/annotation_picture.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';

void main() {
  const passage = PdfLocation(page: 34, chars: (start: 120, end: 180));

  test('a passage: its heading, its quote and link, the comment', () {
    const annotation = Annotation(
      path: 'Books/Dune.pdf',
      place: passage,
      label: 'Dune, p. 34',
      quote: 'The spice\n  must flow.',
      comment: 'Remember this.',
    );
    expect(
      annotation.toMarkdown(linkType: LinkType.wikilink),
      '## Dune, p. 34\n'
      '\n'
      '> The spice must flow.\n'
      '> — [[Books/Dune.pdf#page=34&chars=120-180|Dune, p. 34]]\n'
      '\n'
      'Remember this.\n',
    );
  });

  test('the quote is the words it is, never syntax', () {
    const annotation = Annotation(
      path: 'a.pdf',
      place: PdfLocation(page: 1),
      label: '# One',
      quote: r'A #tag, a [[link]], $5 and $6.',
    );
    final text = annotation.toMarkdown(linkType: LinkType.wikilink);
    expect(text, startsWith(r'## \# One'));
    expect(text, contains(r'> A \#tag, a \[\[link\]\], \$5 and \$6.'));
  });

  test('a place with nothing to quote has its link alone, no comment', () {
    const annotation = Annotation(
      path: 'Scan.pdf',
      place: PdfLocation(page: 2),
      label: 'Scan, p. 2',
    );
    expect(
      annotation.toMarkdown(linkType: LinkType.markdown),
      '## Scan, p. 2\n\n[Scan, p. 2](Scan.pdf#page=2)\n',
    );
  });

  test("a passage's characters ride on the link and read back", () {
    expect(passage.toFragment(), 'page=34&chars=120-180');
    expect(BookLocation.fromFragment(passage.toFragment()), passage);
    expect(
      BookLocation.fromFragment('page=3&chars=9-2'),
      const PdfLocation(page: 3),
    );
  });

  group('a highlight (#626)', () {
    const highlight = Annotation(
      path: 'Books/Dune.pdf',
      place: passage,
      label: 'Dune, p. 34',
      quote: 'The spice #must flow.',
      highlight: HighlightColour.green,
    );

    test('is its quote and link alone, the colour in the link', () {
      expect(
        highlight.toMarkdown(linkType: LinkType.wikilink),
        r'> The spice \#must flow.'
        '\n'
        '> — [[Books/Dune.pdf#page=34&chars=120-180&highlight=green'
        '|Dune, p. 34]]\n',
      );
      expect(
        highlight.toMarkdown(linkType: LinkType.markdown),
        endsWith(
          '> — [Dune, p. 34]'
          '(Books/Dune.pdf#page=34&chars=120-180&highlight=green)\n',
        ),
      );
    });

    test('the colour is a key a place passes over', () {
      expect(
        BookLocation.fromFragment('page=34&chars=120-180&highlight=green'),
        passage,
      );
    });

    test('annotated, it is an annotation with its heading', () {
      final annotated = highlight.withComment('Remember.');
      expect(annotated.highlight, isNull);
      expect(
        annotated.toMarkdown(linkType: LinkType.wikilink),
        startsWith('## Dune, p. 34\n'),
      );
      expect(
        highlight.withComment('').highlighted(HighlightColour.pink).highlight,
        HighlightColour.pink,
      );
    });
  });

  group('a bookmark (#1573)', () {
    const bookmark = Annotation(
      path: 'Books/Dune.pdf',
      place: passage,
      label: 'The spice',
      quote: 'The spice #must',
      bookmark: true,
    );

    test('is its quote and link alone, its name the label', () {
      expect(
        bookmark.toMarkdown(linkType: LinkType.wikilink),
        r'> The spice \#must'
        '\n'
        '> — [[Books/Dune.pdf#page=34&chars=120-180&bookmark=1'
        '|The spice]]\n',
      );
      expect(
        bookmark.toMarkdown(linkType: LinkType.markdown),
        endsWith(
          '> — [The spice](Books/Dune.pdf#page=34&chars=120-180&bookmark=1)\n',
        ),
      );
    });

    test('with nothing to quote, it is its link', () {
      const bare = Annotation(
        path: 'Books/Dune.pdf',
        place: PdfLocation(page: 3),
        label: 'Page 3',
        bookmark: true,
      );
      expect(
        bare.toMarkdown(linkType: LinkType.wikilink),
        '> — [[Books/Dune.pdf#page=3&bookmark=1|Page 3]]\n',
      );
    });
  });

  group('a comic page or area (#1420)', () {
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);
    const area = (left: 52.0, top: 27.0, right: 96.0, bottom: 50.0);
    Annotation of({AnnotationPicture? picture, PdfLocation? place}) =>
        Annotation(
          path: 'Comics/Saga.cbz',
          place: place ?? const PdfLocation(page: 12, area: area),
          label: 'Page 12',
          comment: 'Look at this.',
          picture: picture,
        );
    final stored = AnnotationPicture(
      bytes: jpeg,
      name: 'Saga - p12',
    ).storedAt('Attachments/Saga - p12 - 4f3a.jpg');

    test('the picture is embedded above the link back, as a wikilink', () {
      expect(
        of(picture: stored).toMarkdown(linkType: LinkType.wikilink),
        '## Page 12\n'
        '\n'
        '![[Attachments/Saga - p12 - 4f3a.jpg]]\n'
        '\n'
        '[[Comics/Saga.cbz#page=12&area=52,27,96,50|Page 12]]\n'
        '\n'
        'Look at this.\n',
      );
    });

    test("and as the path of a Markdown link from the note's folder, its "
        'spaces escaped', () {
      expect(
        of(picture: stored).toMarkdown(
          linkType: LinkType.markdown,
          note: 'Annotations/Saga - Annotation.md',
        ),
        '## Page 12\n'
        '\n'
        '![](../Attachments/Saga%20-%20p12%20-%204f3a.jpg)\n'
        '\n'
        '[Page 12](Comics/Saga.cbz#page=12&area=52,27,96,50)\n'
        '\n'
        'Look at this.\n',
      );
    });

    test('a Markdown embed with no note is written from the root', () {
      expect(
        of(picture: stored).toMarkdown(linkType: LinkType.markdown),
        contains('\n![](Attachments/Saga%20-%20p12%20-%204f3a.jpg)\n'),
      );
      expect(
        of(
          picture: stored,
        ).toMarkdown(linkType: LinkType.markdown, note: 'Saga - Annotation.md'),
        contains('\n![](Attachments/Saga%20-%20p12%20-%204f3a.jpg)\n'),
      );
    });

    test('with no picture, the note is a place and a comment as before', () {
      final text = of().toMarkdown(linkType: LinkType.wikilink);
      expect(text, isNot(contains('![')));
      expect(
        text,
        '## Page 12\n'
        '\n'
        '[[Comics/Saga.cbz#page=12&area=52,27,96,50|Page 12]]\n'
        '\n'
        'Look at this.\n',
      );
    });

    test('a picture not stored yet, or not storable, is not embedded', () {
      final waiting = AnnotationPicture(bytes: jpeg, name: 'Saga - p12');
      expect(waiting.embed(LinkType.wikilink, note: 'n.md'), isNull);
      expect(
        of(picture: waiting).toMarkdown(linkType: LinkType.wikilink),
        isNot(contains('![')),
      );
    });

    test('a whole page has its link without an area', () {
      expect(
        of(
          picture: stored,
          place: const PdfLocation(page: 12),
        ).toMarkdown(linkType: LinkType.wikilink),
        contains('\n[[Comics/Saga.cbz#page=12|Page 12]]\n'),
      );
    });

    test('the comment given later keeps the picture', () {
      final said = of(picture: stored).withComment('Else.');
      expect(said.picture?.path, 'Attachments/Saga - p12 - 4f3a.jpg');
      expect(said.comment, 'Else.');
      expect(said.withPicture(null).picture, isNull);
    });
  });
}
