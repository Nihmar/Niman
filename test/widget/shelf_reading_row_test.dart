// The Shelf's Reading row (#1523): a card for each book begun, with its
// cover, title, author and how far the reader is, in a place of the same
// size whether the cover has come or not.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/shelf_reading_row.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/cover_pictures.dart';
import '../fakes/fake_shelf_grid_source.dart';

final class _Source {
  final Map<String, Completer<Uint8List?>> answers = {};
  int cancelled = 0;

  CoverRequest call(ShelfBook book) {
    final answer = answers[book.path] = Completer<Uint8List?>();
    return CoverRequest(answer.future, () => cancelled++);
  }
}

Widget _app(Widget child, {double textScale = 1, ThemeData? theme}) =>
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(body: child),
        ),
      ),
    );

Finder _card(String path) => find.byKey(Key('shelf-reading-$path'));

ShelfItem _reading(int i, double? progress, {String? title}) => fakeShelfItem(
  i,
  title: title,
  state: ShelfReadState.reading,
  progress: progress,
);

void main() {
  final items = [_reading(0, 0.3), _reading(1, 0.6)];

  testWidgets('a card has the title, the author and the progress', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(ShelfReadingRow(items: items, onOpen: (_) {}, onBook: (_) {})),
    );
    expect(find.text('Book 000'), findsWidgets);
    expect(find.text('Author 0'), findsWidgets);
    expect(find.text('30%'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text(AppStrings.shelfReading), findsOneWidget);
  });

  testWidgets('says so when nothing is begun, and nothing while loading', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const ShelfReadingRow(items: [], onOpen: _none, onBook: _noBook)),
    );
    expect(find.byKey(const Key('shelf-reading-empty')), findsOneWidget);
    await tester.pumpWidget(
      _app(
        const ShelfReadingRow(
          items: [],
          onOpen: _none,
          onBook: _noBook,
          loading: true,
        ),
      ),
    );
    expect(find.byKey(const Key('shelf-reading-empty')), findsNothing);
  });

  testWidgets('the cover is bigger on a pointer than under a thumb', (
    tester,
  ) async {
    Future<double> coverHeight(TargetPlatform platform) async {
      await tester.pumpWidget(
        _app(
          ShelfReadingRow(items: items, onOpen: (_) {}, onBook: (_) {}),
          theme: ThemeData(
            platform: platform,
            visualDensity: platform == TargetPlatform.windows
                ? VisualDensity.compact
                : VisualDensity.standard,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byKey(const Key('book-cover')).first).height;
    }

    expect(await coverHeight(TargetPlatform.windows), 106);
    expect(await coverHeight(TargetPlatform.android), 84);
  });

  testWidgets('a card keeps its size and place as the cover comes', (
    tester,
  ) async {
    final source = _Source();
    await tester.pumpWidget(
      _app(
        ShelfReadingRow(
          items: items,
          onOpen: (_) {},
          onBook: (_) {},
          covers: source.call,
        ),
      ),
    );
    final path = items.first.book.path;
    final before = tester.getRect(_card(path));
    final coverBefore = tester.getRect(
      find.byKey(const Key('book-cover')).first,
    );
    source.answers[path]!.complete(solidJpeg(60, 90));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.byKey(const Key('book-cover-image')), findsOneWidget);
    expect(tester.getRect(_card(path)), before);
    expect(
      tester.getRect(find.byKey(const Key('book-cover')).first),
      coverBefore,
    );
  });

  testWidgets('a card is as tall with or without a progress or an author', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ShelfReadingRow(
          items: [
            _reading(0, 0.3),
            fakeShelfItem(1, authors: const [], state: ShelfReadState.reading),
          ],
          onOpen: (_) {},
          onBook: (_) {},
        ),
      ),
    );
    expect(
      tester.getSize(_card(items[0].book.path)).height,
      tester.getSize(_card(items[1].book.path)).height,
    );
  });

  testWidgets('a card of a downloaded book says where it came from', (
    tester,
  ) async {
    final home = fakeShelfItem(
      1,
      state: ShelfReadState.reading,
      progress: 0.5,
      catalogId: 'home',
    );
    await tester.pumpWidget(
      _app(
        ShelfReadingRow(
          items: [_reading(0, 0.3), home],
          onOpen: (_) {},
          onBook: (_) {},
          origin: (id) => 'from $id',
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('from home'), findsOneWidget);
    expect(find.byKey(const Key('shelf-origin-line')), findsOneWidget);
    expect(
      tester.getSize(_card(items[0].book.path)).height,
      tester.getSize(_card(home.book.path)).height,
    );
  });

  testWidgets('the order is the order of the items, a tap opens the file', (
    tester,
  ) async {
    final opened = <String>[];
    final pages = <String>[];
    await tester.pumpWidget(
      _app(
        ShelfReadingRow(
          items: items,
          onOpen: opened.add,
          onBook: (book) => pages.add(book.path),
        ),
      ),
    );
    expect(
      tester.getTopLeft(_card(items[0].book.path)).dx,
      lessThan(tester.getTopLeft(_card(items[1].book.path)).dx),
    );
    await tester.tap(_card(items[1].book.path));
    expect(opened, [items[1].book.path]);
    expect(pages, isEmpty);
    await tester.tap(
      find.byKey(Key('shelf-reading-about-${items[0].book.path}')),
    );
    expect(pages, [items[0].book.path]);
    expect(opened, hasLength(1));
  });

  testWidgets('large text does not overflow a card', (tester) async {
    await tester.pumpWidget(
      _app(
        ShelfReadingRow(
          items: [
            _reading(
              0,
              0.5,
              title: 'A title that is long enough to take two lines and more',
            ),
          ],
          onOpen: (_) {},
          onBook: (_) {},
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
          items: [items.first],
          onOpen: (_) {},
          onBook: (_) {},
          covers: source.call,
        ),
      ),
    );
    await tester.pumpWidget(_app(const SizedBox()));
    expect(source.cancelled, 1);
  });
}

void _none(String path) {}

void _noBook(ShelfBook book) {}
