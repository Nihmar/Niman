// The cover of a book on the Shelf (#1522): asked for when first drawn,
// given up when it leaves, in a place that does not change size, with the
// book's title on a plain tile until there is a picture or when there is
// none, and readable in the light and the dark theme.
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/book_cover.dart';
import 'package:niman/src/ui/shelf/book_cover_tile.dart';

import '../fakes/cover_pictures.dart';

/// A source the test answers: what was asked, what was given up.
final class _Source {
  final List<ShelfBook> asked = [];
  final List<Completer<Uint8List?>> answers = [];
  int cancelled = 0;

  CoverRequest call(ShelfBook book) {
    asked.add(book);
    final answer = Completer<Uint8List?>();
    answers.add(answer);
    return CoverRequest(answer.future, () => cancelled++);
  }
}

ShelfBook _book({
  int id = 1,
  String? title = 'The Name of the Rose',
  List<String> authors = const ['Umberto Eco'],
  String path = 'Eco/rose.epub',
  String? fingerprint = 'abc',
  BookKind kind = BookKind.epub,
}) => ShelfBook(
  id: id,
  path: path,
  kind: kind,
  title: title,
  authors: authors,
  fingerprint: fingerprint,
);

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) => MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: brightness,
    ),
  ),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

Size _boxOf(WidgetTester tester) =>
    tester.getSize(find.byKey(const Key('book-cover')));

void main() {
  group('the tile', () {
    for (final brightness in Brightness.values) {
      testWidgets('shows the title and the author, ${brightness.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(BookCover(book: _book(), height: 160), brightness: brightness),
        );
        expect(find.text('The Name of the Rose'), findsOneWidget);
        expect(find.text('Umberto Eco'), findsOneWidget);
      });

      testWidgets('its text reads on every tint, ${brightness.name}', (
        tester,
      ) async {
        final scheme = ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: brightness,
        );
        double contrast(Color a, Color b) {
          final light = math.max(a.computeLuminance(), b.computeLuminance());
          final dark = math.min(a.computeLuminance(), b.computeLuminance());
          return (light + 0.05) / (dark + 0.05);
        }

        for (var i = 0; i < 60; i++) {
          final tint = BookCoverTile.tintOf(scheme, 'Title number $i');
          expect(contrast(tint, scheme.onSurface), greaterThan(4.5));
        }
      });
    }

    testWidgets("a small cover has the kind's icon, not a title", (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(BookCover(book: _book(kind: BookKind.pdf), height: 40)),
      );
      expect(find.text('The Name of the Rose'), findsNothing);
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
    });

    testWidgets('the author is left out when there is no room', (tester) async {
      await tester.pumpWidget(_app(BookCover(book: _book(), height: 56)));
      expect(find.text('The Name of the Rose'), findsOneWidget);
      expect(find.text('Umberto Eco'), findsNothing);
    });

    testWidgets('a book with no title is shown by its file name', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          BookCover(book: _book(title: null, authors: const []), height: 160),
        ),
      );
      expect(find.text('rose'), findsOneWidget);
    });

    for (final height in [40.0, 64.0, 100.0, 160.0, 240.0]) {
      testWidgets('text scaled to 2.0 does not overflow at $height', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            BookCover(
              book: _book(
                title: 'A very long title that goes on over many lines of text',
                authors: const ['An Author With A Rather Long Name Indeed'],
              ),
              height: height,
            ),
            textScale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(_boxOf(tester), Size(height * 0.7, height));
      });
    }
  });

  group('the cover', () {
    testWidgets('is asked for when first drawn, and nothing before', (
      tester,
    ) async {
      final source = _Source();
      expect(source.asked, isEmpty);
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      expect(source.asked.single.path, 'Eco/rose.epub');
      await tester.pump();
      expect(source.asked, hasLength(1));
    });

    testWidgets('asks for nothing without a source', (tester) async {
      await tester.pumpWidget(_app(BookCover(book: _book(), height: 160)));
      expect(find.byKey(const Key('book-cover-image')), findsNothing);
    });

    testWidgets('keeps its place when the picture comes', (tester) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      final before = _boxOf(tester);
      expect(find.byKey(const Key('book-cover-image')), findsNothing);

      source.answers.single.complete(solidJpeg(60, 90));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.byKey(const Key('book-cover-image')), findsOneWidget);
      expect(_boxOf(tester), before);
      expect(before, const Size(112, 160));
    });

    testWidgets('is decoded at the size it is drawn', (tester) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(800, 1200);
      addTearDown(tester.view.reset);
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      source.answers.single.complete(solidJpeg(60, 90));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      final image = tester.widget<Image>(
        find.byKey(const Key('book-cover-image')),
      );
      final provider = image.image as ResizeImage;
      expect(provider.height, 320);
      expect(provider.width, isNull);
    });

    testWidgets('a picture that does not decode keeps the tile', (
      tester,
    ) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      source.answers.single.complete(Uint8List.fromList([1, 2, 3, 4]));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      final image = tester.widget<Image>(
        find.byKey(const Key('book-cover-image')),
      );
      await tester.runAsync(() async {
        final context = tester.element(find.byType(Image));
        await precacheImage(image.image, context, onError: (_, _) {});
      });
      await tester.pump();
      expect(find.text('The Name of the Rose'), findsOneWidget);
    });

    testWidgets('a book with no cover keeps the tile', (tester) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      source.answers.single.complete(null);
      await tester.pump();
      expect(find.byKey(const Key('book-cover-image')), findsNothing);
      expect(find.text('The Name of the Rose'), findsOneWidget);
    });

    testWidgets('is given up when it leaves the screen', (tester) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      expect(source.cancelled, 0);
      await tester.pumpWidget(_app(const SizedBox()));
      expect(source.cancelled, 1);
    });

    testWidgets('a picture that comes after it left does nothing', (
      tester,
    ) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      await tester.pumpWidget(_app(const SizedBox()));
      source.answers.single.complete(solidJpeg(60, 90));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    Future<_Source> showing(WidgetTester tester, ShelfBook book) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: book, height: 160, source: source.call)),
      );
      source.answers.first.complete(solidJpeg(60, 90));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.byKey(const Key('book-cover-image')), findsOneWidget);
      return source;
    }

    Future<void> show(WidgetTester tester, _Source source, ShelfBook book) =>
        tester.pumpWidget(
          _app(BookCover(book: book, height: 160, source: source.call)),
        );

    testWidgets('another file is asked for, and the old picture goes', (
      tester,
    ) async {
      final source = await showing(tester, _book());
      await show(tester, source, _book(path: 'Eco/other.epub', title: 'Other'));
      expect(source.asked, hasLength(2));
      expect(source.cancelled, 1);
      expect(find.byKey(const Key('book-cover-image')), findsNothing);
      expect(find.text('Other'), findsOneWidget);
    });

    testWidgets('a file that gets its fingerprint keeps its picture', (
      tester,
    ) async {
      final source = await showing(tester, _book(fingerprint: null));
      await show(tester, source, _book());
      expect(source.asked, hasLength(2));
      expect(source.cancelled, 1);
      // The new request has not answered: the picture does not blink.
      expect(find.byKey(const Key('book-cover-image')), findsOneWidget);
      expect(find.text('The Name of the Rose'), findsNothing);

      source.answers.last.complete(solidJpeg(30, 45));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.byKey(const Key('book-cover-image')), findsOneWidget);
    });

    testWidgets('a file whose new answer is none goes to the tile', (
      tester,
    ) async {
      final source = await showing(tester, _book(fingerprint: null));
      await show(tester, source, _book());
      source.answers.last.complete(null);
      // The answer is taken, then the frame it asks for is drawn.
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('book-cover-image')), findsNothing);
      expect(find.text('The Name of the Rose'), findsOneWidget);
    });

    testWidgets('an answer for the old request is not taken for the new', (
      tester,
    ) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      await show(tester, source, _book(fingerprint: 'edited'));
      // Given up, it answers none: the new one's answer is still awaited.
      source.answers.first.complete(solidJpeg(10, 10));
      await tester.pump();
      expect(find.byKey(const Key('book-cover-image')), findsNothing);
      source.answers.last.complete(solidJpeg(10, 10));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.byKey(const Key('book-cover-image')), findsOneWidget);
    });

    testWidgets('the same book again is not asked for again', (tester) async {
      final source = _Source();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, source: source.call)),
      );
      await tester.pumpWidget(
        _app(
          BookCover(
            book: _book(title: 'Retitled'),
            height: 160,
            source: source.call,
          ),
        ),
      );
      expect(source.asked, hasLength(1));
      expect(source.cancelled, 0);
      expect(find.text('Retitled'), findsOneWidget);
    });
  });

  group('semantics', () {
    testWidgets('a cover beside a title is decorative', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(BookCover(book: _book(), height: 160)));
      expect(find.bySemanticsLabel('The Name of the Rose'), findsNothing);
      handle.dispose();
    });

    testWidgets('a cover alone is labelled with the title', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(BookCover(book: _book(), height: 160, standalone: true)),
      );
      expect(find.bySemanticsLabel('The Name of the Rose'), findsOneWidget);
      handle.dispose();
    });
  });
}
