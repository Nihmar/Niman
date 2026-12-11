// Finding words in a book (#1498): the paragraphs of its text as the read
// view lays them out, and the note's own find engine run over them.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/book_find.dart';
import 'package:niman/src/epub/book_text.dart';

void main() {
  const markdown = '''
# The **Wolf** and the Fox

A *wolf* met a [fox](epub-link:3) on the road.

- the wolf ran
- the fox walked

> "Wolf!" said the fox.

```
wolf in code
```

Last paragraph, no animals.
''';

  final book = buildBookText(markdown);

  group('the book text', () {
    test('holds the text of headings, paragraphs, items and quotes', () {
      final paragraphs = [
        for (var i = 0; i < book.count; i++) book.paragraph(i),
      ];
      expect(paragraphs, [
        'The Wolf and the Fox',
        'A wolf met a fox on the road.',
        'the wolf ran',
        'the fox walked',
        '"Wolf!" said the fox.',
        'Last paragraph, no animals.',
      ]);
    });

    test('knows the line each block opens on, each list item its own', () {
      expect(book.lines.toList(), [0, 2, 4, 5, 7, 13]);
    });

    test('says which paragraphs are their whole block', () {
      // A heading and a paragraph are; a list item and a quote are not.
      expect(book.alone.toList(), [1, 1, 0, 0, 0, 1]);
    });
  });

  group('the search', () {
    test('finds every hit, in reading order, whatever the case', () {
      final found = findInBook(book, 'wolf');
      expect(found.truncated, isFalse);
      expect(
        [
          for (final hit in found.hits)
            (
              hit.paragraph,
              book.paragraph(hit.paragraph).substring(hit.start, hit.end),
            ),
        ],
        [(0, 'Wolf'), (1, 'wolf'), (2, 'wolf'), (4, 'Wolf')],
      );
    });

    test('a hit is where the view draws the words, not in the markup', () {
      final hit = findInBook(book, 'fox').hits[1];
      expect(hit.paragraph, 1);
      expect(book.paragraph(1).substring(hit.start, hit.end), 'fox');
      expect(hit.start, 'A wolf met a '.length);
    });

    test('code is not searched', () {
      expect(findInBook(book, 'in code').hits, isEmpty);
    });

    test('finds nothing for an empty query', () {
      expect(findInBook(book, '').hits, isEmpty);
    });

    test('stops at its limit and says so', () {
      final found = findInBook(book, 'the', limit: 3);
      expect(found.hits, hasLength(3));
      expect(found.truncated, isTrue);
    });

    test('a search on an isolate finds what the one here does', () async {
      final here = findInBook(book, 'fox');
      final there = await searchBook(book, 'fox');
      expect(there.hits, here.hits);
    });
  });
}
