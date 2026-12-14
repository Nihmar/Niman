// #1521: a book's picture — asked for when first drawn, given up when it
// leaves, asked again when the book or the catalog changes, decoded at the
// size it is drawn, and a place that never moves.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_request.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';

/// A one-pixel PNG.
final Uint8List _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1f, 0x15, 0xc4, 0x89, 0x00, 0x00, 0x00,
  0x0d, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9c, 0x63, 0xf8, 0xff, 0xff, 0x3f,
  0x00, 0x05, 0xfe, 0x02, 0xfe, 0xa7, 0x35, 0x81, 0x84, 0x00, 0x00, 0x00,
  0x00, 0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82,
]);

const _a = Catalog(id: 'a', name: 'A', url: 'https://a.test/opds');
const _b = Catalog(id: 'b', name: 'B', url: 'https://b.test/opds');

OpdsLink _link(String path) =>
    OpdsLink(href: path, url: Uri.parse('https://a.test$path'));

OpdsEntry _entry(String id, {String? thumb, String? cover}) => OpdsEntry(
  id: id,
  title: id,
  kind: OpdsEntryKind.acquisition,
  thumbnail: thumb == null ? null : _link(thumb),
  cover: cover == null ? null : _link(cover),
);

/// What the widget asked, and the answers it waits for.
final class _Source {
  final List<({Catalog catalog, String path})> asked = [];
  final List<Completer<Uint8List?>> answers = [];
  final List<bool> cancelled = [];

  ThumbnailRequest call(Catalog catalog, OpdsLink link) {
    final index = asked.length;
    asked.add((catalog: catalog, path: link.url.path));
    final completer = Completer<Uint8List?>();
    answers.add(completer);
    cancelled.add(false);
    return ThumbnailRequest(completer.future, () => cancelled[index] = true);
  }
}

void main() {
  late _Source source;

  setUp(() => source = _Source());

  Widget app(Widget child, {double ratio = 1}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(devicePixelRatio: ratio),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  Widget thumb(Catalog catalog, OpdsEntry entry, {double size = 64}) =>
      CatalogThumbnail(
        source: source.call,
        catalog: catalog,
        entry: entry,
        size: size,
      );

  testWidgets('asks on its first build, and draws what comes', (tester) async {
    await tester.pumpWidget(app(thumb(_a, _entry('x', thumb: '/x.jpg'))));
    expect(source.asked, [(catalog: _a, path: '/x.jpg')]);
    expect(find.byKey(const Key('catalog-thumbnail-image')), findsNothing);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);

    source.answers.single.complete(_png);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('catalog-thumbnail-image')), findsOneWidget);
  });

  testWidgets('the place is the same before, while and after', (tester) async {
    await tester.pumpWidget(app(thumb(_a, _entry('x', thumb: '/x.jpg'))));
    final before = tester.getSize(find.byKey(const Key('catalog-thumbnail')));
    source.answers.single.complete(_png);
    await tester.pump();
    await tester.pump();
    expect(tester.getSize(find.byKey(const Key('catalog-thumbnail'))), before);
    expect(before, const Size(64 * 0.7, 64));
  });

  testWidgets('is decoded at the size it is drawn, by the pixel ratio', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(thumb(_a, _entry('x', thumb: '/x.jpg')), ratio: 2.5),
    );
    source.answers.single.complete(_png);
    await tester.pump();
    await tester.pump();
    final image = tester.widget<Image>(
      find.byKey(const Key('catalog-thumbnail-image')),
    );
    final provider = image.image as ResizeImage;
    expect(provider.height, 160);
    expect(provider.width, isNull);
  });

  testWidgets('a book with no picture asks nothing, and a bad one keeps the '
      'placeholder', (tester) async {
    await tester.pumpWidget(app(thumb(_a, _entry('none'))));
    expect(source.asked, isEmpty);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);

    await tester.pumpWidget(app(thumb(_a, _entry('bad', thumb: '/bad.jpg'))));
    source.answers.single.complete(Uint8List.fromList([1, 2, 3]));
    await tester.pump();
    await tester.pump();
    // The picture does not decode: the engine says so on its own time, and
    // the placeholder is what is left on screen when it has.
    final image = tester.widget<Image>(
      find.byKey(const Key('catalog-thumbnail-image')),
    );
    final failed = Completer<void>();
    image.image
        .resolve(ImageConfiguration.empty)
        .addListener(
          ImageStreamListener((_, _) {}, onError: (_, _) => failed.complete()),
        );
    await tester.runAsync(
      () => failed.future.timeout(const Duration(minutes: 2)),
    );
    await tester.pump();
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing coming is the placeholder too', (tester) async {
    await tester.pumpWidget(app(thumb(_a, _entry('x', thumb: '/x.jpg'))));
    source.answers.single.complete(null);
    await tester.pump();
    expect(find.byKey(const Key('catalog-thumbnail-image')), findsNothing);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
  });

  testWidgets('is given up when it leaves the screen', (tester) async {
    await tester.pumpWidget(app(thumb(_a, _entry('x', thumb: '/x.jpg'))));
    expect(source.cancelled, [false]);
    await tester.pumpWidget(app(const SizedBox()));
    expect(source.cancelled, [true]);
    // An answer that comes after is not drawn, and does no harm.
    source.answers.single.complete(_png);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('asks again when the book or the catalog changes', (
    tester,
  ) async {
    await tester.pumpWidget(app(thumb(_a, _entry('x', thumb: '/x.jpg'))));
    source.answers[0].complete(_png);
    await tester.pump();
    await tester.pump();

    await tester.pumpWidget(app(thumb(_a, _entry('y', thumb: '/y.jpg'))));
    expect(source.cancelled[0], isTrue);
    expect(source.asked.last, (catalog: _a, path: '/y.jpg'));
    expect(
      find.byKey(const Key('catalog-thumbnail-image')),
      findsNothing,
      reason: "the last book's picture is not shown for this one",
    );

    // The same book of another catalog is another picture.
    await tester.pumpWidget(app(thumb(_b, _entry('y', thumb: '/y.jpg'))));
    expect(source.asked.last, (catalog: _b, path: '/y.jpg'));
    expect(source.asked, hasLength(3));

    // The old answer, arriving late, does not draw over the new.
    source.answers[1].complete(_png);
    await tester.pump();
    expect(find.byKey(const Key('catalog-thumbnail-image')), findsNothing);
  });

  testWidgets('a row takes the thumbnail, a page the larger cover', (
    tester,
  ) async {
    final entry = _entry('x', thumb: '/small.jpg', cover: '/large.jpg');
    await tester.pumpWidget(app(thumb(_a, entry)));
    expect(source.asked.last.path, '/small.jpg');
    await tester.pumpWidget(app(thumb(_a, entry, size: 140)));
    expect(source.asked.last.path, '/large.jpg');

    // Each falls back on the other.
    expect(
      CatalogThumbnail.linkOf(_entry('o', cover: '/c.jpg'), 64)?.url.path,
      '/c.jpg',
    );
    expect(
      CatalogThumbnail.linkOf(_entry('o', thumb: '/t.jpg'), 140)?.url.path,
      '/t.jpg',
    );
  });
}
