// The Shelf's Reading row with covers (#1522): each card shows the book's
// cover and title in a place that does not move or change size when they
// arrive, in the order the files were read, and the page that feeds it.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/shelf/shelf_reading_row.dart';

import '../fakes/cover_pictures.dart';

ReadingEntry _read(String path, [double? progress]) =>
    (path: path, at: DateTime.utc(2026), progress: progress);

ShelfBook _book(String path, String title, {int id = 1}) => ShelfBook(
  id: id,
  path: path,
  kind: BookKind.of(path)!,
  title: title,
  authors: const ['Someone'],
  fingerprint: 'f$id',
);

final class _Source {
  final Map<String, Completer<Uint8List?>> answers = {};
  int cancelled = 0;

  CoverRequest call(ShelfBook book) {
    final answer = answers[book.path] = Completer<Uint8List?>();
    return CoverRequest(answer.future, () => cancelled++);
  }
}

Widget _app(Widget child, {double textScale = 1}) => MaterialApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: child),
    ),
  ),
);

Finder _card(String path) => find.byKey(Key('shelf-reading-$path'));

void main() {
  final entries = [_read('b/Dune.pdf', 0.3), _read('Zeno.epub', 0.6)];

  group('the row', () {
    testWidgets('without books has the icons and the file names', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(ShelfReadingRow(entries: entries, onOpen: (_) {})),
      );
      expect(find.text('Dune'), findsOneWidget);
      expect(find.text('Zeno'), findsOneWidget);
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
      expect(find.byKey(const Key('book-cover')), findsNothing);
    });

    testWidgets('with books shows their titles, and asks for their covers', (
      tester,
    ) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(
          ShelfReadingRow(
            entries: entries,
            onOpen: (_) {},
            books: {'b/Dune.pdf': _book('b/Dune.pdf', 'Dune Messiah')},
            covers: source.call,
          ),
        ),
      );
      expect(find.text('Dune Messiah'), findsWidgets);
      // The title is on the card; the cover's tile says it too, but is not a
      // second label for a reader of the screen.
      expect(source.answers.keys, ['b/Dune.pdf']);
      // A file the index does not know keeps its name and its kind's icon.
      expect(find.text('Zeno'), findsOneWidget);
      expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
    });

    testWidgets('a card keeps its size and place as the book and cover come', (
      tester,
    ) async {
      final source = _Source();
      Widget row(Map<String, ShelfBook> books) => _app(
        ShelfReadingRow(
          entries: entries,
          onOpen: (_) {},
          books: books,
          covers: source.call,
        ),
      );
      await tester.pumpWidget(row(const {}));
      Rect box(String path) => tester.getRect(_card(path));
      final before = [box('b/Dune.pdf'), box('Zeno.epub')];
      final coverBefore = tester.getRect(
        find.byKey(const Key('book-cover')).first,
      );

      await tester.pumpWidget(
        row({
          'b/Dune.pdf': _book(
            'b/Dune.pdf',
            'Dune: the longest title of them all',
          ),
          'Zeno.epub': _book('Zeno.epub', 'La coscienza di Zeno', id: 2),
        }),
      );
      expect([box('b/Dune.pdf'), box('Zeno.epub')], before);
      expect(
        tester.getRect(find.byKey(const Key('book-cover')).first),
        coverBefore,
      );

      source.answers['b/Dune.pdf']!.complete(solidJpeg(60, 90));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect([box('b/Dune.pdf'), box('Zeno.epub')], before);
      expect(
        tester.getRect(find.byKey(const Key('book-cover')).first),
        coverBefore,
      );
      expect(find.byKey(const Key('book-cover-image')), findsOneWidget);
    });

    testWidgets('the order is the order of the entries', (tester) async {
      await tester.pumpWidget(
        _app(
          ShelfReadingRow(
            entries: entries,
            onOpen: (_) {},
            books: {
              'b/Dune.pdf': _book('b/Dune.pdf', 'Zzz last by title'),
              'Zeno.epub': _book('Zeno.epub', 'Aaa first by title', id: 2),
            },
          ),
        ),
      );
      expect(
        tester.getTopLeft(_card('b/Dune.pdf')).dx,
        lessThan(tester.getTopLeft(_card('Zeno.epub')).dx),
      );
    });

    testWidgets('a tap opens the file', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(
        _app(
          ShelfReadingRow(
            entries: entries,
            onOpen: opened.add,
            books: const {},
          ),
        ),
      );
      await tester.tap(_card('Zeno.epub'));
      expect(opened, ['Zeno.epub']);
    });

    testWidgets('large text does not overflow a card', (tester) async {
      await tester.pumpWidget(
        _app(
          ShelfReadingRow(
            entries: entries,
            onOpen: (_) {},
            books: {
              'b/Dune.pdf': _book(
                'b/Dune.pdf',
                'A title that is long enough to take two lines and more',
              ),
            },
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a card leaving the row gives its cover up', (tester) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(
          ShelfReadingRow(
            entries: entries,
            onOpen: (_) {},
            books: {'b/Dune.pdf': _book('b/Dune.pdf', 'Dune')},
            covers: source.call,
          ),
        ),
      );
      await tester.pumpWidget(_app(const SizedBox()));
      expect(source.cancelled, 1);
    });
  });

  group('the page', () {
    testWidgets('without a book loader is the row of the file names', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          ShelfLibraryPage(
            root: '/lib',
            onOpen: (_) {},
            loader: (_) async => entries,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Zeno'), findsOneWidget);
      expect(find.byKey(const Key('book-cover')), findsNothing);
    });

    testWidgets('reads the books of the row and again when they change', (
      tester,
    ) async {
      final changed = ValueNotifier(0);
      addTearDown(changed.dispose);
      var title = 'Zeno';
      final asked = <List<String>>[];
      await tester.pumpWidget(
        _app(
          ShelfLibraryPage(
            root: '/lib',
            onOpen: (_) {},
            loader: (_) async => entries,
            bookLoader: (paths) async {
              asked.add(paths.toList());
              return {'Zeno.epub': _book('Zeno.epub', title)};
            },
            booksChanged: changed,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(asked, [
        ['b/Dune.pdf', 'Zeno.epub'],
      ]);
      expect(find.text('Zeno'), findsWidgets);

      title = 'La coscienza di Zeno';
      changed.value++;
      await tester.pump();
      await tester.pump();
      expect(asked, hasLength(2));
      expect(find.text('La coscienza di Zeno'), findsWidgets);
    });

    testWidgets('a loader that fails leaves the file names', (tester) async {
      await tester.pumpWidget(
        _app(
          ShelfLibraryPage(
            root: '/lib',
            onOpen: (_) {},
            loader: (_) async => entries,
            bookLoader: (_) async => throw StateError('index closed'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Zeno'), findsOneWidget);
    });

    testWidgets('lets go of what it listens to', (tester) async {
      final changed = ValueNotifier(0);
      await tester.pumpWidget(
        _app(
          ShelfLibraryPage(
            root: '/lib',
            onOpen: (_) {},
            loader: (_) async => entries,
            bookLoader: (_) async => const {},
            booksChanged: changed,
          ),
        ),
      );
      await tester.pumpWidget(_app(const SizedBox()));
      changed.value++;
      changed.dispose();
      expect(tester.takeException(), isNull);
    });
  });
}
