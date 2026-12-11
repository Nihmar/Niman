// The search of the book on screen (#1498): the first hit from where the
// reader is, next and previous wrapping, the marks the view paints, and a
// query that is changed or closed before its answer is dropped.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/book_find.dart';
import 'package:niman/src/epub/book_text.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_progress.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/render/scroll_anchor.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/epub_find_results.dart';

const String _markdown = '''
# One

The wolf came.

- a wolf in a list

# Two

Another wolf. And a wolf more.
''';

EpubDocument _document() => EpubDocument(
  title: 'T',
  markdown: _markdown,
  lineCount: 9,
  contents: const [],
  pictures: const {},
  links: const [],
  chapters: const [(file: 'one.xhtml', line: 0), (file: 'two.xhtml', line: 6)],
  counts: EpubCounts.of(_markdown),
);

void main() {
  late List<ScrollAnchor> shown;
  late int? top;

  EpubFind make({BookSearcher? search}) => EpubFind(
    document: _document(),
    topLine: () => top,
    show: shown.add,
    delay: Duration.zero,
    index: (markdown) async => buildBookText(markdown),
    search: search ?? (book, query) async => findInBook(book, query),
  );

  Future<void> found(EpubFind find, String query) async {
    find.find(query);
    while (find.searching) {
      await pumpEventQueue();
    }
  }

  setUp(() {
    shown = [];
    top = 0;
  });

  test('goes to the first hit and counts them', () async {
    final find = make();
    addTearDown(find.dispose);
    await found(find, 'wolf');
    expect(find.count, 4);
    expect(find.current, 1);
    expect(find.truncated, isFalse);
    expect(shown.last.line, 2);
  });

  test('begins at the first hit at or below the top of the view', () async {
    top = 6;
    final find = make();
    addTearDown(find.dispose);
    await found(find, 'wolf');
    expect(find.current, 3);
    expect(shown.last.line, 8);
  });

  test('begins at the first hit when none is below the view', () async {
    top = 9;
    final find = make();
    addTearDown(find.dispose);
    await found(find, 'wolf');
    expect(find.current, 1);
  });

  test('next and previous wrap round the book', () async {
    final find = make();
    addTearDown(find.dispose);
    await found(find, 'wolf');
    find.previous();
    expect(find.current, 4);
    find.next();
    expect(find.current, 1);
    find.next();
    expect(find.current, 2);
    expect(shown.last.line, 4);
  });

  test('marks each hit, the one shown in another colour', () async {
    final find = make();
    addTearDown(find.dispose);
    await found(find, 'wolf');
    final marks = find.marks;
    expect(marks, hasLength(4));
    expect(marks.map((m) => m.line), [2, 4, 8, 8]);
    expect(marks.first.highlight, HighlightColour.pink);
    expect(marks.last.highlight, HighlightColour.yellow);
    // A paragraph is marked at its words; a list item as its block.
    expect(marks[0].chars, (start: 4, end: 8));
    expect(marks[1].chars, isNull);
    find.next();
    expect(find.marks[1].highlight, HighlightColour.pink);
    expect(find.marks[0].highlight, HighlightColour.yellow);
  });

  test('an answer to a query that was changed meanwhile is dropped', () async {
    final slow = Completer<BookFound>();
    final find = make(
      search: (book, query) =>
          query == 'wolf' ? slow.future : Future.value(findInBook(book, query)),
    );
    addTearDown(find.dispose);
    find.find('wolf');
    await pumpEventQueue();
    await found(find, 'Another');
    expect(find.count, 1);
    slow.complete(findInBook(buildBookText(_markdown), 'wolf'));
    await pumpEventQueue();
    expect(find.count, 1);
  });

  test('an empty query, or the bar closed, has no hits and no marks', () async {
    final find = make();
    addTearDown(find.dispose);
    await found(find, 'wolf');
    find.find('');
    expect(find.count, 0);
    expect(find.marks, isEmpty);
    expect(find.hasQuery, isFalse);
    await found(find, 'wolf');
    find.clear();
    expect(find.count, 0);
    expect(find.marks, isEmpty);
  });

  test('goTo shows the hit picked from the list', () async {
    final find = make();
    addTearDown(find.dispose);
    await found(find, 'wolf');
    find.goTo(2);
    expect(find.index, 2);
    expect(shown.last.line, 8);
  });

  group('the snippet of a hit', () {
    BookText one(String text) => BookText(
      text: text,
      starts: Int32List.fromList([0]),
      lines: Int32List.fromList([0]),
      alone: Uint8List.fromList([1]),
    );

    test('is the paragraph whole when it is short', () {
      final text = one('The wolf came.');
      final snippet = epubFindSnippet(text, (paragraph: 0, start: 4, end: 8));
      expect(snippet, (before: 'The ', match: 'wolf', after: ' came.'));
    });

    test('is cut at a word either side of a long paragraph', () {
      final words = List.generate(40, (i) => 'word$i').join(' ');
      final text = one('$words NEEDLE $words');
      final at = words.length + 1;
      final snippet = epubFindSnippet(text, (
        paragraph: 0,
        start: at,
        end: at + 6,
      ));
      expect(snippet.match, 'NEEDLE');
      expect(snippet.before, startsWith('\u2026word'));
      expect(snippet.after, endsWith('\u2026'));
      // A word is not cut through: every piece is one the text has.
      for (final piece in [
        ...snippet.before.substring(1).trim().split(' '),
        ...snippet.after.replaceAll('\u2026', '').trim().split(' '),
      ]) {
        expect(piece, startsWith('word'));
      }
    });
  });
}
