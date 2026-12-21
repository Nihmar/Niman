// The In books group of the search results (#1510): after the notes, a row a
// book with its best passage and where it is, the other places on a tap on the
// count, a tap that opens the book at its place at once, and no group for a
// query that is not a words query or while the books are not searched.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/books/book_search.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_screen.dart';

import '../fakes/fake_book_search.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_search_source.dart';
import '../fakes/shell_harness.dart';

BookHit _book(
  String path, {
  int places = 3,
  String place = 'page=34',
  String label = '34',
}) => BookHit(
  id: path.hashCode,
  path: path,
  title: path.split('/').last.replaceAll('.pdf', ''),
  places: places,
  place: place,
  label: label,
);

void main() {
  late FakeLibrarySession session;
  late FakeSearchSource notes;
  late FakeBookSearch books;
  late List<(String, List<String>, String?)> opened;

  Future<void> type(WidgetTester tester, String text) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(
            controller: session,
            onOpenNote: (path) => opened.add((path, const [], null)),
            onOpenHit: (path, terms, [anchor]) =>
                opened.add((path, terms, anchor)),
            source: notes,
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('search-query')), text);
    await settle(tester);
  }

  setUp(() {
    session = FakeLibrarySession();
    notes = FakeSearchSource(
      hits: [const SearchHit(noteId: 1, path: 'n.md', title: 'N', snippet: '')],
    );
    books = FakeBookSearch(hits: [_book('Docs/Dune.pdf')]);
    session.bookReading.searchOverride = books;
    opened = [];
  });

  testWidgets('the group follows the notes, with the book, its place and its '
      'passage', (tester) async {
    books.placesOf['Docs/Dune.pdf'] = const [
      BookPlace(
        place: 'page=34',
        label: '34',
        passage: 'the <mark>spice</mark> must flow',
      ),
      BookPlace(
        place: 'page=90',
        label: '90',
        passage: 'more <mark>spice</mark> here',
      ),
    ];
    await type(tester, 'spice');
    final notesRow = find.byKey(const Key('search-hit-n.md'));
    final header = find.byKey(const Key('search-group-books'));
    final book = find.byKey(const Key('search-book-Docs/Dune.pdf'));
    expect(header, findsOne);
    expect(find.text('IN BOOKS · 1'), findsOne);
    expect(book, findsOne);
    // After the notes.
    expect(
      tester.getTopLeft(header).dy,
      greaterThan(tester.getTopLeft(notesRow).dy),
    );
    expect(find.text('Docs/Dune.pdf'), findsOne);
    expect(find.text('3 matches'), findsOne);
    expect(
      find.textContaining('Page 34 · the spice must flow', findRichText: true),
      findsOne,
    );
    // The other places wait for a tap on the count.
    expect(find.textContaining('Page 90', findRichText: true), findsNothing);
    await tester.tap(find.byKey(const Key('search-book-toggle')));
    await tester.pump();
    expect(find.textContaining('Page 90', findRichText: true), findsOne);
  });

  testWidgets("a book's places hang under its title, set off by a rule that "
      'is coloured while they are open', (tester) async {
    books.placesOf['Docs/Dune.pdf'] = const [
      BookPlace(place: 'page=34', label: '34', passage: '<mark>spice</mark>'),
      BookPlace(place: 'page=90', label: '90', passage: '<mark>spice</mark>'),
    ];
    await type(tester, 'spice');
    final group = find.byKey(const Key('search-book-passages'));
    Color rule() =>
        ((tester
                            .widget<DecoratedBox>(
                              find
                                  .descendant(
                                    of: group,
                                    matching: find.byType(DecoratedBox),
                                  )
                                  .first,
                            )
                            .decoration
                        as BoxDecoration)
                    .border!
                as Border)
            .left
            .color;
    final scheme = Theme.of(tester.element(group)).colorScheme;
    expect(rule(), scheme.outlineVariant);
    final title = find.text('Dune');
    expect(
      tester.getTopLeft(group).dx,
      greaterThanOrEqualTo(tester.getTopLeft(title).dx),
      reason: 'under the title, not out at the edge',
    );

    await tester.tap(find.byKey(const Key('search-book-toggle')));
    await tester.pump();
    expect(
      find.descendant(
        of: group,
        matching: find.byKey(const Key('search-book-place-page=90')),
      ),
      findsOne,
      reason: 'the other places are in the group of their book',
    );
    expect(rule(), isNot(scheme.outlineVariant));
  });

  testWidgets('a tap opens the book at its place, the find on the word found '
      'there', (tester) async {
    books.placesOf['Docs/Dune.pdf'] = const [
      BookPlace(
        place: 'page=34',
        label: '34',
        passage: 'the <mark>Spices</mark> must flow',
      ),
      BookPlace(
        place: 'page=90',
        label: '90',
        passage: 'more <mark>spiced</mark> here',
      ),
    ];
    await type(tester, 'spice');
    await tester.tap(find.byKey(const Key('search-book-Docs/Dune.pdf')));
    await tester.pump();
    expect(opened.single.$1, 'Docs/Dune.pdf');
    expect(opened.single.$2, ['Spices']);
    expect(opened.single.$3, 'page=34');
    opened.clear();
    // Another place of the book, with the word as it is written there.
    await tester.tap(find.byKey(const Key('search-book-toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-book-place-page=90')));
    await tester.pump();
    expect(opened.single.$2, ['spiced']);
    expect(opened.single.$3, 'page=90');
  });

  testWidgets('a tap does not wait for the passages to be read', (
    tester,
  ) async {
    books.placesNever = true;
    await type(tester, 'spice');
    await tester.tap(find.byKey(const Key('search-book-Docs/Dune.pdf')));
    await tester.pump();
    // Opened at once, at the word typed.
    expect(opened.single.$2, ['spice']);
    expect(opened.single.$3, 'page=34');
  });

  testWidgets('a chapter is shown by its title, not as a page', (tester) async {
    books
      ..hits = [
        _book(
          'Dune.epub',
          place: 'chapter=OEBPS/ch1.xhtml&line=0',
          label: 'Arrakis',
        ),
      ]
      ..placesOf['Dune.epub'] = const [
        BookPlace(
          place: 'chapter=OEBPS/ch1.xhtml&line=0',
          label: 'Arrakis',
          passage: 'the <mark>spice</mark>',
        ),
      ];
    await type(tester, 'spice');
    expect(
      find.textContaining('Arrakis · the spice', findRichText: true),
      findsOne,
    );
    await tester.tap(find.byKey(const Key('search-book-Dune.epub')));
    await tester.pump();
    expect(opened.single.$3, 'chapter=OEBPS/ch1.xhtml&line=0');
  });

  testWidgets('the sort is the one asked for, inside the group', (
    tester,
  ) async {
    await type(tester, 'spice');
    expect(books.asked.last, ('spice', SearchOrder.relevance));
    await tester.tap(find.byKey(const Key('search-order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('search-order-modified')));
    await settle(tester);
    expect(books.asked.last.$2, SearchOrder.modified);
  });

  testWidgets('Contains and a query of filters have no group', (tester) async {
    await type(tester, 'in:Docs');
    expect(books.asked, isEmpty);
    expect(find.byKey(const Key('search-group-books')), findsNothing);
    await tester.enterText(find.byKey(const Key('search-query')), 'spice');
    await settle(tester);
    expect(find.byKey(const Key('search-group-books')), findsOne);
    await tester.tap(find.text('Contains'));
    await settle(tester);
    expect(find.byKey(const Key('search-group-books')), findsNothing);
  });

  testWidgets('while the books are not searched there is no group and the '
      'notes are as they were', (tester) async {
    session.bookReading.searchOverride = null;
    await type(tester, 'spice');
    expect(find.byKey(const Key('search-hit-n.md')), findsOne);
    expect(find.byKey(const Key('search-group-books')), findsNothing);
  });

  testWidgets('books alone are a result: no "No matches"', (tester) async {
    notes.hits = [];
    await type(tester, 'spice');
    expect(find.text('No matches'), findsNothing);
    expect(find.byKey(const Key('search-group-books')), findsOne);
  });

  testWidgets('the books of a query that was typed over are not shown', (
    tester,
  ) async {
    final gate = books.searchGate = Completer<void>();
    await type(tester, 'spice');
    // The second query lands first; the first one's books come after.
    books
      ..searchGate = null
      ..hits = [_book('Other.pdf')];
    await tester.enterText(find.byKey(const Key('search-query')), 'melange');
    await settle(tester);
    gate.complete();
    await settle(tester);
    expect(find.byKey(const Key('search-book-Other.pdf')), findsOne);
    expect(find.byKey(const Key('search-book-Docs/Dune.pdf')), findsNothing);
  });

  testWidgets('what was read of the books is read again when their index '
      'changed', (tester) async {
    await type(tester, 'spice');
    expect(books.placeReads, 1);
    await tester.pump();
    expect(books.placeReads, 1, reason: 'a redraw reads nothing');
    books.change('Docs/Dune.pdf');
    await tester.pump();
    // The next draw of the row asks again.
    await tester.tap(find.byKey(const Key('search-book-toggle')));
    await tester.pump();
    expect(books.placeReads, 2);
  });

  testWidgets('a book read again is read again for its row, and no other '
      'is', (tester) async {
    books.hits = [_book('Docs/Dune.pdf'), _book('Docs/Emma.pdf')];
    await type(tester, 'spice');
    expect(books.placeReads, 2);
    books.change('Docs/Emma.pdf');
    await tester.pump();
    // Drawn again: the row of Emma asks, the row of Dune has its places.
    await tester.tap(find.byKey(const Key('search-book-toggle')).first);
    await tester.pump();
    expect(books.placeReads, 3);
    expect(books.placesAsked.last, 'Docs/Emma.pdf');
  });

  testWidgets('the passages of a query that was typed over are asked as not '
      'wanted', (tester) async {
    await type(tester, 'spice');
    final first = books.currents.single;
    expect(first(), isTrue);
    await tester.enterText(find.byKey(const Key('search-query')), 'melange');
    await settle(tester);
    expect(first(), isFalse, reason: 'the first query is gone');
    expect(books.currents.last(), isTrue);
  });
}
