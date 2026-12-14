// A comic a catalog serves page by page (#1526): fetched with the catalog's
// own account and no other, a few at a time, kept on the device for the
// account it was fetched with, listed by a manifest when the feed says so.
//
// Every wait is for the event itself, never for a time.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart'
    show CatalogNotOpds;
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_json_feed_parser.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/opds/pages/online_comic.dart';
import 'package:niman/src/opds/pages/online_comics.dart';
import 'package:niman/src/opds/pages/online_page_cache.dart';
import 'package:niman/src/ui/comic_page_failure.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_opds_server.dart';
import '../fakes/fake_page_server.dart';

const Duration _ceiling = Duration(seconds: 120);

void main() {
  late Directory dir;
  late Directory pages;
  late FakePageServer server;
  late OnlineComics engine;
  late CatalogAccess access;
  final opened = <OnlineComic>[];

  OnlineComics freshEngine({Duration? timeout}) => OnlineComics(
    cache: OnlinePageCache(BoundedFolderCache(pages)),
    accessOf: (_) async => access,
    timeout: timeout ?? const Duration(seconds: 20),
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_online_comic_');
    pages = Directory(p.join(dir.path, 'pages'));
    server = await FakePageServer.start();
    access = const CatalogAccess();
    engine = freshEngine();
  });

  tearDown(() async {
    engine.close();
    // What was being kept is on disk before the folder goes.
    for (final comic in opened) {
      await comic.kept;
    }
    opened.clear();
    await server.close();
    await dir.delete(recursive: true);
  });

  Catalog catalog({String id = 'c1', String user = ''}) => Catalog(
    id: id,
    name: 'comics',
    url: server.catalog.toString(),
    user: user,
  );

  Future<OnlineComic> open({
    Catalog? from,
    OpdsEntry? entry,
    OnlineComics? using,
  }) async {
    final comic = await (using ?? engine).open(
      from ?? catalog(),
      entry ?? server.entry(),
    );
    opened.add(comic);
    return comic;
  }

  List<String> cachedFiles() => pages.existsSync()
      ? [for (final f in pages.listSync()) p.basename(f.path)]
      : [];

  group('a page', () {
    test(
      'is fetched at the number the template says, counted from 0',
      () async {
        final comic = await open();
        await comic.page(0, width: 300).timeout(_ceiling);
        await comic.page(3, width: 300).timeout(_ceiling);
        expect(server.askedPages, [0, 3]);
      },
    );

    test('is asked for no wider than the decode will keep, in the steps '
        'the decode bounds come in', () async {
      final comic = await open();
      await comic.page(0, width: 300).timeout(_ceiling);
      await comic.page(1, width: 512).timeout(_ceiling);
      await comic.page(2, width: 513).timeout(_ceiling);
      await comic.page(3).timeout(_ceiling);
      expect(server.asked.map((r) => r.width), [512, 512, 768, 16384]);
    });

    test('is a picture, whose size is learnt as it arrives', () async {
      final comic = await open();
      final bytes = await comic.page(2, width: 1024).timeout(_ceiling);
      expect(bytes.take(4), [0x89, 0x50, 0x4E, 0x47]);
      expect(comic.sizes.value[2], (width: 400, height: 600));
      expect(comic.sizes.value[4], isNull);
    });

    test('asked twice at once is fetched once', () async {
      final gate = server.gates[1] = Completer<void>();
      final comic = await open();
      final first = comic.page(1, width: 256);
      final second = comic.page(1, width: 256);
      await pumpEventQueue();
      gate.complete();
      expect(await first.timeout(_ceiling), await second.timeout(_ceiling));
      expect(server.askedPages, [1]);
    });

    test('is not asked for past the comic', () async {
      final comic = await open();
      await expectLater(comic.page(-1), throwsRangeError);
      await expectLater(comic.page(6), throwsRangeError);
      expect(server.asked, isEmpty);
    });

    test('is a failure that says why: no account, a refused one, no page, '
        'a server down', () async {
      final comic = await open();
      server
        ..statuses[1] = 404
        ..statuses[2] = 500
        ..statuses[3] = 403;
      await expectLater(
        comic.page(1, width: 256),
        throwsA(isA<OpdsNotFound>()),
      );
      await expectLater(
        comic.page(2, width: 256),
        throwsA(
          isA<OpdsNetworkFailure>().having((f) => f.status, 'status', 500),
        ),
      );
      await expectLater(
        comic.page(3, width: 256),
        throwsA(isA<OpdsAuthFailure>()),
      );
    });

    test('is no picture when the catalog answers with a page of its own, and '
        'that is not kept', () async {
      server.bodies[2] = '<html><body>Sign in</body></html>';
      final comic = await open();
      await expectLater(
        comic.page(2, width: 256),
        throwsA(isA<OpdsProtocolFailure>()),
      );
      await comic.kept;
      expect(cachedFiles(), isEmpty);
      server.bodies.remove(2);
      await comic.page(2, width: 256).timeout(_ceiling);
      expect(server.askedPages, [2, 2]);
    });
  });

  group('the account', () {
    test("answers the challenge, with the catalog's own account", () async {
      await server.close();
      server = await FakePageServer.start(
        account: const OpdsCredentials(
          username: 'reader',
          password: 'secret',
        ).basicHeader,
      );
      access = const CatalogAccess(
        credentials: OpdsCredentials(username: 'reader', password: 'secret'),
      );
      final comic = await open(from: catalog(user: 'reader'));
      await comic.page(0, width: 256).timeout(_ceiling);
      await comic.page(1, width: 256).timeout(_ceiling);
      // The challenge once, then the account with every request.
      expect(server.asked.map((r) => r.authorization != null), [
        false,
        true,
        true,
      ]);
    });

    test('is refused when the catalog says so', () async {
      await server.close();
      server = await FakePageServer.start(account: 'Basic nobody');
      access = const CatalogAccess(
        credentials: OpdsCredentials(username: 'reader', password: 'wrong'),
      );
      final comic = await open(from: catalog(user: 'reader'));
      await expectLater(
        comic.page(0, width: 256),
        throwsA(
          isA<OpdsAuthFailure>().having(
            (f) => f.credentialsSent,
            'credentials sent',
            isTrue,
          ),
        ),
      );
    });

    test("is never sent to another origin than the catalog's", () async {
      final other = await FakePageServer.start();
      addTearDown(other.close);
      access = const CatalogAccess(
        credentials: OpdsCredentials(username: 'reader', password: 'secret'),
      );
      // The pages are on a host that is not the catalog's.
      final entry = server.entry(
        template: '${other.server.origin}/pages/{pageNumber}',
      );
      final comic = await open(
        from: catalog(user: 'reader'),
        entry: entry,
      );
      await comic.page(0, width: 256).timeout(_ceiling);
      expect(other.asked, hasLength(1));
      expect(other.asked.single.authorization, isNull);
    });

    test(
      'with no password on this device asks the catalog for nothing',
      () async {
        access = const CatalogAccess(needsPassword: true);
        final comic = await open(from: catalog(user: 'reader'));
        await expectLater(
          comic.page(0, width: 256),
          throwsA(
            isA<OpdsAuthFailure>().having(
              (f) => f.credentialsSent,
              'credentials sent',
              isFalse,
            ),
          ),
        );
        expect(server.asked, isEmpty);
      },
    );
  });

  group('what the device keeps', () {
    test('serves a page again with no network, and after a restart', () async {
      final from = catalog();
      final entry = server.entry();
      var comic = await open();
      final first = await comic.page(1, width: 512).timeout(_ceiling);
      await comic.kept;
      engine.close();
      await server.close();
      // Another engine over the same folder: the app was started again.
      engine = freshEngine();
      comic = await open(from: from, entry: entry);
      expect(await comic.page(1, width: 512).timeout(_ceiling), first);
      // A page it never kept cannot come, and says why.
      await expectLater(
        comic.page(2, width: 512),
        throwsA(isA<OpdsNetworkFailure>()),
      );
      server = await FakePageServer.start();
    });

    test('serves a page for a narrower ask than it was kept at, and fetches '
        'one it was not', () async {
      final comic = await open();
      await comic.page(0, width: 1024).timeout(_ceiling);
      await comic.kept;
      await comic.page(0, width: 256).timeout(_ceiling);
      await comic.page(0, width: 768).timeout(_ceiling);
      expect(server.asked, hasLength(1));
      await comic.page(0, width: 1280).timeout(_ceiling);
      expect(server.asked.map((r) => r.width), [1024, 1280]);
    });

    test('keeps one file for a server that cannot scale', () async {
      final comic = await open(
        entry: server.entry(template: '/pages/{pageNumber}'),
      );
      await comic.page(0, width: 256).timeout(_ceiling);
      await comic.kept;
      await comic.page(0, width: 2048).timeout(_ceiling);
      expect(server.asked, hasLength(1));
      expect(server.asked.single.width, isNull);
    });

    test('never serves the pages of one catalog to another, nor those of '
        'one account to another', () async {
      final comic = await open();
      await comic.page(0, width: 256).timeout(_ceiling);
      await comic.kept;
      // The same entry of another catalog on the same server.
      final other = await open(from: catalog(id: 'c2'));
      await other.page(0, width: 256).timeout(_ceiling);
      // The same catalog, now with another user.
      final changed = await open(from: catalog(user: 'someone-else'));
      await changed.page(0, width: 256).timeout(_ceiling);
      expect(server.asked, hasLength(3));
      // The same entry under another id is another comic, too.
      final entry = server.entry(id: 'urn:comic:2');
      final again = await open(entry: entry);
      await again.page(0, width: 256).timeout(_ceiling);
      expect(server.asked, hasLength(4));
    });

    test("is emptied of a catalog's pages when its account changes, and of "
        'no other', () async {
      final mine = await open();
      await mine.page(0, width: 256).timeout(_ceiling);
      await mine.kept;
      final other = await open(from: catalog(id: 'c2'));
      await other.page(0, width: 256).timeout(_ceiling);
      await other.kept;
      expect(cachedFiles(), hasLength(2));
      engine.forget('c1');
      await OnlinePageCache(BoundedFolderCache(pages)).files.size();
      await _until(() => cachedFiles().length == 1);
      // The other catalog's page is still there.
      server.asked.clear();
      await other.page(0, width: 256).timeout(_ceiling);
      expect(server.asked, isEmpty);
      // And this one's is fetched again, with the account of now.
      await mine.page(0, width: 256).timeout(_ceiling);
      expect(server.asked, hasLength(1));
    });

    test('is bounded: the least recently used pages go', () async {
      engine.close();
      engine = OnlineComics(
        cache: OnlinePageCache(BoundedFolderCache(pages, maxBytes: 700)),
        accessOf: (_) async => access,
      );
      final comic = await open();
      for (var page = 0; page < 5; page++) {
        await comic.page(page, width: 256).timeout(_ceiling);
        await comic.kept;
      }
      final held = [for (final f in pages.listSync()) (f as File).lengthSync()];
      expect(held.fold<int>(0, (a, b) => a + b), lessThanOrEqualTo(700));
      expect(held, isNotEmpty);
    });
  });

  group('the fetching', () {
    test('is a few at a time', () async {
      for (var page = 0; page < 6; page++) {
        server.gates[page] = Completer<void>();
      }
      final comic = await open();
      final all = [for (var i = 0; i < 6; i++) comic.page(i, width: 256)];
      await _until(() => server.inFlight == 3);
      expect(server.asked, hasLength(3));
      for (final gate in server.gates.values) {
        gate.complete();
      }
      await Future.wait(all).timeout(_ceiling);
      expect(server.mostInFlight, 3);
    });

    test('goes first to the page being read, and leaves behind what the '
        'reader has left', () async {
      await server.close();
      server = await FakePageServer.start(pages: 400)
        ..gates.addAll({
          for (var page = 0; page < 6; page++) page: Completer<void>(),
        });
      final comic = await open(entry: server.entry(count: 400));
      final all = [for (var i = 0; i < 6; i++) comic.page(i, width: 256)];
      await _until(() => server.inFlight == 3);
      final begun = server.askedPages.toSet();
      // The reader jumps to page 300: what waited around page 0 is parked.
      comic.focus(300, 300);
      final there = comic.page(300, width: 256);
      for (final gate in server.gates.values) {
        gate.complete();
      }
      await there.timeout(_ceiling);
      // The three that had begun finished, and the next to go was the page
      // the reader is on: none of the three that waited went before it.
      expect(server.askedPages.take(3).toSet(), begun);
      expect(server.askedPages[3], 300);
      expect(server.askedPages, hasLength(4));
      // The parked pages are not given up: back near them, they come.
      comic.focus(3, 3);
      await Future.wait(all).timeout(_ceiling);
      expect(server.askedPages.toSet(), {0, 1, 2, 3, 4, 5, 300});
    });
  });

  group('closing', () {
    test('fails what is asked after, and what waits', () async {
      for (var page = 0; page < 6; page++) {
        server.gates[page] = Completer<void>();
      }
      final comic = await open();
      final all = [
        for (var i = 0; i < 5; i++) _outcome(comic.page(i, width: 256)),
      ];
      await _until(() => server.inFlight == 3);
      final begun = server.askedPages.toSet();
      final waiting = [
        for (var i = 0; i < 5; i++)
          if (!begun.contains(i)) all[i],
      ];
      await comic.close();
      for (final outcome in waiting) {
        expect(await outcome.timeout(_ceiling), isA<StateError>());
      }
      expect(comic.isClosed, isTrue);
      await expectLater(comic.page(0), throwsA(isA<StateError>()));
      for (final gate in server.gates.values) {
        gate.complete();
      }
      // What was on its way ends as closed too: the reader is gone.
      for (final outcome in all) {
        expect(await outcome.timeout(_ceiling), isA<StateError>());
      }
    });

    test('is done to every comic by the engine closing', () async {
      final comic = await open();
      expect(engine.openCount, 1);
      engine.close();
      expect(comic.isClosed, isTrue);
      expect(engine.openCount, 0);
      await expectLater(open(), throwsA(isA<StateError>()));
    });
  });

  group('a manifest of pictures', () {
    OpdsEntry manifestEntry(Uri url) => OpdsEntry(
      id: 'urn:comic:m',
      title: 'Manifest',
      kind: OpdsEntryKind.acquisition,
      pageStream: OpdsPageManifest(url),
    );

    Future<FakeOpdsServer> serve(
      Object? Function(HttpRequest request) manifest, {
      String type = 'application/divina+json',
    }) async {
      late FakeOpdsServer served;
      served = await FakeOpdsServer.start((request) async {
        if (request.uri.path == '/books/1/manifest') {
          final body = manifest(request);
          request.response.headers.contentType = ContentType.parse(type);
          request.response.write(body is String ? body : jsonEncode(body));
          return;
        }
        // The pages are the fake page server's, relayed by address.
        request.response.statusCode = HttpStatus.notFound;
      });
      addTearDown(served.close);
      return served;
    }

    test('lists the pages, with their sizes, relative to where it came '
        'from', () async {
      final catalogServer = await serve(
        (_) => {
          'metadata': {'title': 'Manifest'},
          'readingOrder': [
            {
              'href': 'pages/1.jpg',
              'type': 'image/jpeg',
              'width': 800,
              'height': 1200,
            },
            {'href': '/abs/2.png', 'type': 'image/png'},
            {'href': 'notes.html', 'type': 'text/html'},
            {'title': 'no address'},
            {'href': 'pages/3.jpg', 'width': -4, 'height': 100},
          ],
        },
      );
      final comic = await engine.open(
        catalog(),
        manifestEntry(catalogServer.url('/books/1/manifest')),
      );
      expect(comic.pageCount, 3);
      expect(comic.sizes.value, [(width: 800, height: 1200), null, null]);
      expect(comic.pages.urlOf(0), catalogServer.url('/books/1/pages/1.jpg'));
      expect(comic.pages.urlOf(1), catalogServer.url('/abs/2.png'));
      expect(comic.pages.takesWidth, isFalse);
    });

    test('fails with a reason when it is none, or lists no page', () async {
      for (final body in ['not json', '[]', '{"readingOrder": []}']) {
        final catalogServer = await serve((_) => body);
        await expectLater(
          engine.open(
            catalog(),
            manifestEntry(catalogServer.url('/books/1/manifest')),
          ),
          throwsA(isA<OpdsParseFailure>()),
          reason: body,
        );
      }
      final page = await serve(
        (_) => '<html>sign in</html>',
        type: 'text/html',
      );
      await expectLater(
        engine.open(catalog(), manifestEntry(page.url('/books/1/manifest'))),
        throwsA(isA<OpdsParseFailure>()),
      );
    });

    test("fails with the catalog's own words when it does not come", () async {
      final missing = await FakeOpdsServer.start(
        (request) => request.response.statusCode = HttpStatus.notFound,
      );
      addTearDown(missing.close);
      await expectLater(
        engine.open(catalog(), manifestEntry(missing.url('/m'))),
        throwsA(isA<OpdsNotFound>()),
      );
    });
  });

  group('from an OPDS 2.0 feed', () {
    OpdsEntry parsed() {
      final feed = OpdsJsonFeedParser.parse(
        server.jsonFeed,
        server.server.url('/opds2'),
      );
      return feed.entries.single;
    }

    test('the manifest is the pages, and not a file to download', () {
      final entry = parsed();
      expect(entry.pageStream, isA<OpdsPageManifest>());
      expect(entry.acquisitions, isEmpty);
      expect(entry.isAcquisition, isTrue);
    });

    test('a page is had through the parsed manifest', () async {
      final comic = await open(entry: parsed());
      expect(comic.pageCount, 6);
      // The sizes the manifest gives are known before a page is fetched.
      expect(comic.sizes.value, everyElement((width: 400, height: 600)));
      final bytes = await comic.page(3, width: 512).timeout(_ceiling);
      expect(bytes.take(4), [0x89, 0x50, 0x4E, 0x47]);
      expect(server.askedPages, [3]);
      // A manifest serves its pages as it lists them: no width to ask for.
      expect(server.asked.single.width, isNull);
    });
  });

  group('the account, as the catalog now words it', () {
    test('an empty password is a password: it is sent, and the pages are '
        "kept for the user's account all the same", () async {
      await server.close();
      server = await FakePageServer.start(
        account: const OpdsCredentials(
          username: 'reader',
          password: '',
        ).basicHeader,
      );
      access = const CatalogAccess(
        credentials: OpdsCredentials(username: 'reader', password: ''),
      );
      final comic = await open(from: catalog(user: 'reader'));
      await comic.page(0, width: 256).timeout(_ceiling);
      await comic.kept;
      expect(server.asked.last.authorization, isNotNull);
      // The account of another user is another cache: its page is fetched.
      final other = await open(from: catalog(user: 'someone'));
      await other.page(0, width: 256).timeout(_ceiling);
      expect(server.asked.where((r) => r.authorization != null), hasLength(2));
    });

    test('a sign-in that is not a user and a password is said with its '
        'own detail', () {
      const failure = OpdsAuthFailure('x', unsupportedSignIn: true);
      expect(comicPageFailureText(failure), isNotEmpty);
      expect(comicPageFailureDetail(failure), CatalogNotOpds.unsupportedSignIn);
    });
  });

  group('where to start', () {
    test('is the page the server last saw read, held to the comic', () async {
      expect((await open(entry: server.entry(lastRead: 4))).resumePage, 4);
      expect((await open(entry: server.entry(lastRead: 99))).resumePage, 6);
      expect((await open(entry: server.entry(lastRead: 0))).resumePage, isNull);
      expect((await open(entry: server.entry())).resumePage, isNull);
    });
  });

  test('an entry that serves no pages is not opened', () async {
    await expectLater(
      engine.open(
        catalog(),
        const OpdsEntry(id: 'x', title: 'x', kind: OpdsEntryKind.acquisition),
      ),
      throwsArgumentError,
    );
  });

  test('knows no size before it has one', () async {
    final comic = await engine.open(catalog(), server.entry());
    expect(comic.sizes.value, everyElement(isNull));
    const size = (width: 10, height: 20);
    comic.learnSize(2, size);
    expect(comic.sizes.value[2], size);
  });
}

/// What [future] ends with, as a value: a test that closes a comic with
/// pages on their way has nobody else to listen to them.
Future<Object?> _outcome(Future<Object?> future) =>
    future.then<Object?>((value) => value, onError: (Object error) => error);

/// Waits, a turn of the event loop at a time, until [done].
Future<void> _until(bool Function() done) async {
  final until = DateTime.now().add(_ceiling);
  while (!done()) {
    if (DateTime.now().isAfter(until)) fail('never came to be');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
