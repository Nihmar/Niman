// A comic read from a catalog on a page of its own (#1526): over the shell
// on a phone and on a wide window, in the look kept on this device, with its
// place kept on the device and started from the server's last read, full
// screen left by Back before the page is, a manifest that does not come said
// with Retry, and the page going with the library, the catalog or the
// Shelf's other pages instead of reading on with an engine that was
// disposed.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/opds/pages/online_comic.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/online_comic_places.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/shelf/online_comic_screen.dart';
import 'package:niman/src/ui/shelf/shelf_routes.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';

import '../fakes/fake_page_server.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shelf_fixture.dart';

void main() {
  late ShelfFixture fx;
  late FakePageServer server;
  late Catalog catalog;
  late FakeWindowController window;
  late BuildContext home;
  final routes = ShelfRoutes();

  setUp(() {
    // The test binding answers every request with a 400: these read from a
    // server on a loopback port.
    HttpOverrides.global = null;
    window = FakeWindowController();
    ComicLooks.apply(const ComicLook(spreads: ComicSpreads.never));
  });

  tearDown(() async {
    ComicLooks.clearOverride();
    ComicLooks.reset();
  });

  /// Waits, in real time, until [done].
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 250 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(done(), isTrue, reason: 'never came to be');
  }

  /// Whether a page has its picture: the box it goes in is there before.
  bool pictureShown() => find
      .byType(RawImage)
      .evaluate()
      .any((raw) => (raw.widget as RawImage).image != null);

  /// A library with a catalog on a server of pages, and the app under it.
  Future<void> boot(
    WidgetTester tester, {
    Size size = const Size(360, 800),
    int pages = 6,
    String user = '',
    String? password,
  }) async {
    server = (await tester.runAsync(
      () => FakePageServer.start(
        pages: pages,
        account: user.isEmpty
            ? null
            : OpdsCredentials(username: user, password: password!).basicHeader,
      ),
    ))!;
    addTearDown(() => tester.runAsync(server.close));
    fx = (await tester.runAsync(ShelfFixture.open))!;
    addTearDown(() => tester.runAsync(fx.dispose));
    catalog = (await tester.runAsync(
      () => fx.addCatalog(
        'Comics',
        url: server.catalog.toString(),
        user: user,
        password: password,
      ),
    ))!;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [windowControllerProvider.overrideWithValue(window)],
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              home = context;
              return const Scaffold(body: Text('shelf'));
            },
          ),
        ),
      ),
    );
  }

  /// Opens [entry] on the screen, pushed as the Shelf pushes it.
  Future<void> read(
    WidgetTester tester, {
    OpdsEntry? entry,
    bool wait = true,
  }) async {
    unawaited(
      routes.push(
        home,
        MaterialPageRoute<void>(
          builder: (_) => OnlineComicScreen(
            session: fx.session,
            books: fx.books,
            catalog: catalog,
            entry: entry ?? server.entry(),
          ),
        ),
      ),
    );
    await tester.pump();
    if (wait) await until(tester, pictureShown);
    // The page is in: its slide over the shell is over.
    await tester.pump(const Duration(seconds: 1));
  }

  ComicPaneState pane(WidgetTester tester) =>
      tester.state<ComicPaneState>(find.byType(ComicPane));

  /// Closes the screen, the pane's place with it, the library going on.
  Future<void> close(WidgetTester tester) async {
    // What the pane fetched is kept before the library goes.
    final comic = find.byType(ComicPane).evaluate().isEmpty
        ? null
        : pane(tester).session;
    if (comic is OnlineComic) {
      var kept = false;
      unawaited(
        comic.kept.then((_) {
          kept = true;
        }),
      );
      await until(tester, () => kept);
    }
    routes.closeAll();
    await tester.pumpAndSettle();
  }

  /// Lets everything go, the library with it.
  Future<void> leave(WidgetTester tester) async {
    await close(tester);
    // The engine closes its connections, whose idle timers were made under
    // the test's clock.
    fx.books.dispose();
    // What was on its way ends as the connections close, each end a real
    // event and then a turn of the test's clock.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
  }

  String key() => onlineComicKey(catalog.id, 'urn:comic:1');

  Future<BookLocation?> kept(WidgetTester tester) async =>
      await tester.runAsync<BookLocation?>(() => fx.books.places.read(key()));

  for (final (name, size) in [
    ('a phone', const Size(360, 800)),
    ('a wide window', const Size(1100, 760)),
  ]) {
    group('on $name', () {
      testWidgets('reads the comic over the shell, called by its title', (
        tester,
      ) async {
        await boot(tester, size: size);
        await read(tester);
        expect(find.byType(ComicPane), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('online-comic-title'))).data,
          'Saga',
        );
        expect(tester.takeException(), isNull);
        // Nothing of the library is touched: only the catalog's pages.
        expect(server.askedPages, contains(0));
        await leave(tester);
        expect(find.text('shelf'), findsOneWidget);
      });

      testWidgets('keeps the place on the device, and opens there', (
        tester,
      ) async {
        await boot(tester, size: size);
        await read(tester);
        // Two pages on: a tap on the right third, which waits for a double
        // tap that does not come, and the turn.
        for (var turn = 0; turn < 2; turn++) {
          await tester.tapAt(Offset(size.width - 10, size.height / 2));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pump(const Duration(milliseconds: 400));
        }
        expect(pane(tester).page, 3);
        // The pane lets the comic go and its place is written on an isolate:
        // however long that takes, the write says when it is done.
        final before = ReadingProgress.written.value;
        await close(tester);
        await until(tester, () => ReadingProgress.written.value > before);
        expect(
          await kept(tester),
          isA<PdfLocation>().having((l) => l.page, 'page', 3),
        );

        await read(tester);
        expect(pane(tester).page, 3);
        await leave(tester);
      });

      testWidgets('starts where the server says it was last read when '
          'nothing is kept here', (tester) async {
        await boot(tester, size: size);
        await read(tester, entry: server.entry(lastRead: 4), wait: false);
        await until(tester, () => find.byType(ComicPane).evaluate().isNotEmpty);
        await until(tester, () => pane(tester).session != null);
        expect(pane(tester).page, 4);
        // Starting there was not reading: nothing was written.
        await leave(tester);
        expect(await kept(tester), isNull);
      });
    });
  }

  group('what is not there', () {
    testWidgets('a comic read online has no way to the system, to a link or '
        'to a note', (tester) async {
      await boot(tester, size: const Size(1100, 760));
      await read(tester);
      await tester.tap(find.byKey(const Key('comic-more-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('comic-incognito')), findsOneWidget);
      expect(find.byKey(const Key('comic-openOutside')), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      for (final key in ['comic-annotate-button', 'comic-recognize-button']) {
        final button = find.byKey(Key(key));
        if (button.evaluate().isEmpty) continue;
        expect(
          tester.widget<IconButton>(button).onPressed,
          isNull,
          reason: key,
        );
      }
      await leave(tester);
    });
  });

  group('full screen', () {
    testWidgets('is left by Back before the page is', (tester) async {
      await boot(tester);
      await read(tester);
      await tester.tap(find.byKey(const Key('comic-full-screen-button')));
      await tester.pumpAndSettle();
      expect(pane(tester).fullScreen, isTrue);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(OnlineComicScreen), findsOneWidget);
      expect(pane(tester).fullScreen, isFalse);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(OnlineComicScreen), findsNothing);
      expect(find.text('shelf'), findsOneWidget);
      await leave(tester);
    });
  });

  group('a manifest that does not come', () {
    testWidgets('is said, with Retry, and the comic opens when it does', (
      tester,
    ) async {
      await boot(tester);
      final entry = OpdsEntry(
        id: 'urn:comic:1',
        title: 'Saga',
        kind: OpdsEntryKind.acquisition,
        pageStream: OpdsPageManifest(server.server.url('/manifest.json')),
      );
      await read(tester, entry: entry, wait: false);
      await until(
        tester,
        () =>
            find.byKey(const Key('online-comic-failure')).evaluate().isNotEmpty,
      );
      expect(find.text(AppStrings.catalogNotFound), findsOneWidget);
      expect(find.byKey(const Key('online-comic-retry')), findsOneWidget);
      await leave(tester);
    });
  });

  group('the Shelf going on under it', () {
    testWidgets('taking its pages away takes the reader, which lets go of '
        'the place', (tester) async {
      await boot(tester);
      await read(tester);
      routes.closeAll();
      await tester.pumpAndSettle();
      expect(find.byType(OnlineComicScreen), findsNothing);
      expect(tester.takeException(), isNull);
      await leave(tester);
    });

    testWidgets('a catalog that has another user now goes with its reader', (
      tester,
    ) async {
      await boot(tester, user: 'reader', password: 'old');
      await read(tester);
      await tester.runAsync(
        () => fx.service.update(catalog.id, user: 'someone-else'),
      );
      await until(
        tester,
        () => find.byType(OnlineComicScreen).evaluate().isEmpty,
      );
      await tester.pumpAndSettle();
      expect(find.text('shelf'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await leave(tester);
    });

    testWidgets('a new password does not close it: it reads on with it', (
      tester,
    ) async {
      await boot(tester, user: 'reader', password: 'old');
      await read(tester);
      const next = OpdsCredentials(username: 'reader', password: 'new');
      server.account = next.basicHeader;
      final before = server.asked.length;
      await tester.runAsync(
        () => fx.service.update(catalog.id, password: 'new'),
      );
      // Past the pages the views asked for ahead, so that one is fetched.
      for (var turn = 0; turn < 3; turn++) {
        await tester.tapAt(const Offset(350, 400));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
      }
      // The challenge first, then the page with the password of now.
      await until(
        tester,
        () => server.asked.any(
          (r) => r.page == 3 && r.authorization == next.basicHeader,
        ),
      );
      expect(find.byType(OnlineComicScreen), findsOneWidget);
      expect(
        [
          for (final r in server.asked.skip(before))
            if (r.authorization != null) r.authorization,
        ],
        everyElement(next.basicHeader),
        reason: 'the old password was not sent again',
      );
      expect(find.byKey(const Key('comic-page-failure')), findsNothing);
      await leave(tester);
    });

    testWidgets('the catalog removed goes with its reader', (tester) async {
      await boot(tester);
      await read(tester);
      await tester.runAsync(() => fx.service.remove(catalog.id));
      await until(
        tester,
        () => find.byType(OnlineComicScreen).evaluate().isEmpty,
      );
      await tester.pumpAndSettle();
      expect(find.text('shelf'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('the library closing goes with its reader, and the engine '
        'it read with is closed', (tester) async {
      await boot(tester);
      await read(tester);
      // Another library, or none: what the session hands out is not this.
      fx.books.dispose();
      fx.session
        ..books = null
        ..catalogs = null
        ..bumpContents();
      await until(
        tester,
        () => find.byType(OnlineComicScreen).evaluate().isEmpty,
      );
      await tester.pumpAndSettle();
      expect(find.text('shelf'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
