// A comic read page by page from a catalog (#1526), in the pane the archives
// are read in: the pages come from the catalog as the reader asks for them
// and their neighbours with them, a page that does not arrive says why in
// its place and asks again when told to, a page kept is shown with no
// network, and what needs a file or a library is greyed as it is for a comic
// outside any library.
//
// The catalog is a server on a loopback port, so the pane is pumped in real
// time while the pages come and decode.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_json_feed_parser.dart';
import 'package:niman/src/opds/pages/online_comic.dart';
import 'package:niman/src/opds/pages/online_comics.dart';
import 'package:niman/src/opds/pages/online_page_cache.dart';
import 'package:niman/src/preview/decode_bound.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/comic_picture.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_page_server.dart';

void main() {
  late Directory dir;
  late FakePageServer server;
  late OnlineComics engine;
  late CatalogAccess access;
  final opened = <OnlineComic>[];

  OnlineComics freshEngine() => OnlineComics(
    cache: OnlinePageCache(
      BoundedFolderCache(Directory(p.join(dir.path, 'p'))),
    ),
    accessOf: (_) async => access,
    catalogOf: (_) async =>
        Catalog(id: 'c1', name: 'comics', url: server.catalog.toString()),
  );

  setUp(() async {
    // The test binding answers every request with a 400: these read from a
    // server on a loopback port.
    HttpOverrides.global = null;
    dir = Directory.systemTemp.createTempSync('niman_comic_online_');
    server = await FakePageServer.start();
    access = const CatalogAccess();
    engine = freshEngine();
    // One page to a view, whatever the screen.
    ComicLooks.apply(const ComicLook(spreads: ComicSpreads.never));
  });

  tearDown(() async {
    ComicLooks.reset();
    engine.close();
    opened.clear();
    await server.close();
    for (var i = 0; i < 60; i++) {
      try {
        dir.deleteSync(recursive: true);
        return;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  });

  Catalog catalog() =>
      Catalog(id: 'c1', name: 'comics', url: server.catalog.toString());

  Widget pane({OnlineComics? using, double? width}) {
    final from = catalog();
    final entry = server.entry();
    return MaterialApp(
      home: Scaffold(
        body: ComicPane(
          name: 'Saga',
          opener: () async {
            final comic = await (using ?? engine).open(from, entry);
            opened.add(comic);
            return comic;
          },
        ),
      ),
    );
  }

  /// Whether a page has its picture: the box it goes in is there before.
  bool pictureShown(WidgetTester tester) => tester
      .widgetList<RawImage>(find.byType(RawImage))
      .any((raw) => raw.image != null);

  /// Waits, in real time, until [done]: a page comes over a socket and is
  /// decoded by the engine, which fake time never lets happen.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 250 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(done(), isTrue, reason: 'never came to be');
  }

  Future<void> show(
    WidgetTester tester, {
    Size size = const Size(360, 800),
    OnlineComics? using,
    bool waitPicture = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(pane(using: using));
    if (waitPicture) {
      await until(tester, () => pictureShown(tester));
    }
  }

  /// Lets the pane go, and the comic with it, once what it fetched is kept.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    var kept = false;
    unawaited(
      Future.wait([for (final comic in opened) comic.kept]).then((_) {
        kept = true;
      }),
    );
    await until(tester, () => kept);
    // The connections close: their idle timers were made under the test's
    // clock.
    engine.close();
  }

  group('on a phone', () {
    testWidgets('shows the first page and asks for its neighbours with it', (
      tester,
    ) async {
      await show(tester);
      expect(find.text('Saga'), findsNothing);
      // The page and the views the reader turns to next: two ahead.
      await until(tester, () => server.askedPages.toSet().containsAll({0, 1}));
      expect(server.askedPages.toSet(), isNot(contains(5)));
      await leave(tester);
    });

    testWidgets('asks for a page no wider than the box it is decoded in', (
      tester,
    ) async {
      await show(tester);
      final box = tester.getSize(find.byType(ComicPicture).first);
      expect(
        server.asked.firstWhere((r) => r.page == 0).width,
        decodeBound(box.width, 1),
      );
      await leave(tester);
    });

    testWidgets('has nothing that acts on a file: the system, a link, a note', (
      tester,
    ) async {
      await show(tester);
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-sheet')), findsOneWidget);
      expect(find.byKey(const Key('comic-openOutside')), findsNothing);
      // Greyed, as for a comic outside any library: the verbs keep their place.
      for (final key in ['comic-annotate', 'comic-copyLink']) {
        expect(
          tester.widget<ListTile>(find.byKey(Key(key))).enabled,
          isFalse,
          reason: key,
        );
      }
      expect(find.byKey(const Key('comic-recognize')), findsNothing);
      await leave(tester);
    });
  });

  group('on a wide window', () {
    testWidgets('names the comic, and offers no hand-over to the system', (
      tester,
    ) async {
      await show(tester, size: const Size(1000, 700));
      expect(find.text('Saga'), findsWidgets);
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-incognito')), findsOneWidget);
      expect(find.byKey(const Key('comic-openOutside')), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('comic-annotate-button')))
            .onPressed,
        isNull,
      );
      await leave(tester);
    });

    testWidgets('reads as a stream, asking for the pages the column holds', (
      tester,
    ) async {
      ComicLooks.apply(const ComicLook(mode: ComicMode.stream));
      await show(tester, size: const Size(1000, 700));
      // The page on screen and the next, which a screen and a half beyond the
      // view builds; not the whole comic.
      await until(tester, () => server.askedPages.toSet().containsAll({0, 1}));
      expect(server.askedPages.toSet(), isNot(contains(5)));
      await leave(tester);
    });
  });

  group('a page that does not come', () {
    testWidgets('says why in its place, and the rest is readable', (
      tester,
    ) async {
      server.statuses[0] = 500;
      await show(tester, waitPicture: false);
      await until(
        tester,
        () => find.byKey(const Key('comic-page-failure')).evaluate().isNotEmpty,
      );
      expect(find.text(AppStrings.catalogUnreachable), findsOneWidget);
      expect(find.byKey(const Key('comic-page-retry')), findsOneWidget);
      // The pane is up, and turns to the next page, which is fine.
      await tester.tapAt(const Offset(340, 400));
      // The tap waits for a double tap that does not come, then turns.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await until(tester, () => pictureShown(tester));
      await leave(tester);
    });

    testWidgets('asks again for that page alone when told to', (tester) async {
      server.statuses[0] = 500;
      await show(tester, waitPicture: false);
      await until(
        tester,
        () => find.byKey(const Key('comic-page-retry')).evaluate().isNotEmpty,
      );
      final before = server.askedPages.where((n) => n == 0).length;
      server.statuses.remove(0);
      await tester.tap(find.byKey(const Key('comic-page-retry')));
      // The tap waits for a double tap that does not come.
      await tester.pump(const Duration(milliseconds: 400));
      await until(tester, () => pictureShown(tester));
      expect(server.askedPages.where((n) => n == 0).length, before + 1);
      expect(find.byKey(const Key('comic-page-failure')), findsNothing);
      await leave(tester);
    });

    testWidgets('says the account was refused, with the words the catalog '
        'uses', (tester) async {
      await tester.runAsync(server.close);
      server = (await tester.runAsync(
        () => FakePageServer.start(account: 'Basic nobody'),
      ))!;
      access = const CatalogAccess(
        credentials: OpdsCredentials(username: 'reader', password: 'wrong'),
      );
      await show(tester, waitPicture: false);
      await until(
        tester,
        () => find.byKey(const Key('comic-page-failure')).evaluate().isNotEmpty,
      );
      expect(find.text(AppStrings.catalogCredentialsRefused), findsOneWidget);
      await leave(tester);
    });

    testWidgets('says an answer that is no picture is none', (tester) async {
      server.bodies[0] = '<html>Sign in</html>';
      await show(tester, waitPicture: false);
      await until(
        tester,
        () => find.byKey(const Key('comic-page-failure')).evaluate().isNotEmpty,
      );
      expect(find.text(AppStrings.catalogPageNotPicture), findsOneWidget);
      await leave(tester);
    });

    testWidgets('has text that fits half of a pair on a phone', (tester) async {
      ComicLooks.apply(
        const ComicLook(spreads: ComicSpreads.always, coverAlone: false),
      );
      server.statuses[0] = 500;
      server.statuses[1] = 500;
      await show(tester, size: const Size(360, 640), waitPicture: false);
      await until(
        tester,
        () =>
            find.byKey(const Key('comic-page-failure')).evaluate().length == 2,
      );
      expect(tester.takeException(), isNull);
      // As drawn — the box shrinks its text to the half it has — not as laid
      // out.
      for (var i = 0; i < 2; i++) {
        final drawn = tester.getRect(
          find.byKey(const Key('comic-page-failure')).at(i),
        );
        expect(drawn.width, lessThanOrEqualTo(180));
      }
      await leave(tester);
    });
  });

  group('from an OPDS 2.0 feed', () {
    testWidgets('the manifest of the parsed publication is read, and a page '
        'is shown', (tester) async {
      final entry = OpdsJsonFeedParser.parse(
        server.jsonFeed,
        server.server.url('/opds2'),
      ).entries.single;
      final from = catalog();
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ComicPane(
              name: entry.title,
              opener: () async {
                final comic = await engine.open(from, entry);
                opened.add(comic);
                return comic;
              },
            ),
          ),
        ),
      );
      await until(tester, () => pictureShown(tester));
      expect(server.askedPages, contains(0));
      expect(find.byKey(const Key('comic-page-failure')), findsNothing);
      await leave(tester);
    });
  });

  group('a page kept', () {
    testWidgets('is shown again with the network down', (tester) async {
      await show(tester);
      await until(tester, () => server.askedPages.contains(2));
      await leave(tester);
      // Another reader later: the same comic of the same catalog, the server
      // gone.
      final from = catalog();
      final entry = server.entry();
      engine.close();
      await tester.runAsync(server.close);
      engine = freshEngine();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ComicPane(
              name: 'Saga',
              opener: () async {
                final comic = await engine.open(from, entry);
                opened.add(comic);
                return comic;
              },
            ),
          ),
        ),
      );
      await until(tester, () => pictureShown(tester));
      expect(find.byKey(const Key('comic-page-failure')), findsNothing);
      await leave(tester);
      server = (await tester.runAsync(FakePageServer.start))!;
    });
  });
}
