// The library's own downloads, origins and thumbnails (#1521): made with its
// settings and gone with them, told to the index when a book is in, saying a
// failure and not a cancel, reading and creating nothing on disk until used,
// and letting go of what an account changed.
//
// Every wait is for the event itself; the ceiling is for a hung run.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_cache_names.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/download/book_download.dart';
import 'package:niman/src/opds/download/book_download_failure.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/opds/download/download_cancelled.dart';
import 'package:niman/src/opds/download/download_progress.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_opds_server.dart';
import '../fakes/fake_page_server.dart';
import '../fakes/opds_samples.dart';

const Duration _ceiling = Duration(seconds: 120);

void main() {
  late Directory root;
  late Directory lib;
  late Directory cache;
  late Directory pages;
  late LibraryConfigRepo repo;
  late CatalogService catalogs;
  late LibraryBooks books;
  late List<({String root, List<String> files})> wrote;
  late List<BookDownloadFailure> failures;
  late int cacheAsked;
  late int pagesAsked;
  FakeOpdsServer? server;

  setUp(() async {
    // Each test's own folders, beside each other: what the device keeps is
    // outside the library, and no test sees another's.
    root = await Directory.systemTemp.createTemp('niman_books_');
    lib = await Directory(p.join(root.path, 'library')).create();
    cache = Directory(p.join(root.path, 'cache'));
    repo = LibraryConfigRepo(lib.path);
    catalogs = CatalogService(
      libraryPath: lib.path,
      config: repo,
      secrets: FakeCatalogSecretStore(),
    );
    wrote = [];
    failures = [];
    cacheAsked = 0;
    pagesAsked = 0;
    pages = Directory(p.join(root.path, 'pages'));
    books = LibraryBooks(
      root: lib.path,
      config: repo,
      catalogs: catalogs,
      wrote: (root, files) async => wrote.add((root: root, files: files)),
      cacheDirectory: () async {
        cacheAsked++;
        return cache;
      },
      pagesDirectory: () async {
        pagesAsked++;
        return pages;
      },
    );
    books.failures.listen(failures.add);
  });

  tearDown(() async {
    books.dispose();
    catalogs.close();
    await server?.close();
    server = null;
    await root.delete(recursive: true);
  });

  Catalog catalog({String user = ''}) => Catalog(
    id: 'c1',
    name: 'calibre',
    url: server!.url('/opds').toString(),
    user: user,
  );

  Future<void> serveBook([List<int>? body]) async {
    final bytes = body ?? List.filled(2000, 7);
    server = await FakeOpdsServer.start((r) {
      r.response.headers.contentType = ContentType.parse(
        'application/epub+zip',
      );
      r.response.contentLength = bytes.length;
      r.response.add(bytes);
    });
  }

  BookDownload start({String id = 'urn:book:1', String title = 'Senilità'}) =>
      books.download(
        catalog: catalog(),
        entry: sampleEntry(id: id, title: title),
        acquisition: sampleAcquisition(server!.url('/get/$id.epub')),
        defaultFolder: 'Libri',
        unknownAuthor: 'Autore sconosciuto',
      );

  group('a library with no use yet', () {
    test('has read and made nothing on disk', () async {
      expect(cacheAsked, 0);
      expect(cache.existsSync(), isFalse);
      expect(Directory(p.join(lib.path, '.niman')).existsSync(), isFalse);
      expect(Directory(lib.path).listSync(), isEmpty);
    });

    test('a thumbnail asked for finds the cache folder then, once', () async {
      await serveBook([1, 2, 3]);
      final link = OpdsLink(href: '/t', url: server!.url('/t.jpg'));
      final first = books.thumbnail(catalog(), link);
      final second = books.thumbnail(catalog(), link);
      // Not an image type: the server's answer is kept as it stands.
      await first.bytes.timeout(_ceiling);
      await second.bytes.timeout(_ceiling);
      expect(cacheAsked, 1);
    });

    test(
      'a thumbnail cancelled before the cache is found is never asked',
      () async {
        await serveBook();
        final request = books.thumbnail(
          catalog(),
          OpdsLink(href: '/t', url: server!.url('/t.jpg')),
        )..cancel();
        expect(await request.bytes.timeout(_ceiling), isNull);
        expect(server!.requests, isEmpty);
      },
    );
  });

  group('a book that comes', () {
    test(
      'is told to the index, by its absolute path, and then said no more',
      () async {
        await serveBook();
        final told = Completer<void>();
        books.dispose();
        books = LibraryBooks(
          root: lib.path,
          config: repo,
          catalogs: catalogs,
          wrote: (root, files) async {
            wrote.add((root: root, files: files));
            told.complete();
          },
          cacheDirectory: () async => cache,
        );
        books.failures.listen(failures.add);
        final book = await start().result.timeout(_ceiling);
        await told.future.timeout(_ceiling);

        expect(wrote, hasLength(1));
        expect(wrote.single.root, lib.path);
        expect(wrote.single.files, [
          p.join(lib.path, 'Libri', 'Italo Svevo', 'Senilità.epub'),
        ]);
        expect(book.path, 'Libri/Italo Svevo/Senilità.epub');
        expect(failures, isEmpty, reason: "success is the row's to say");
      },
    );

    test('asked for twice, it is one download and one telling', () async {
      await serveBook();
      final a = start();
      final b = start();
      expect(identical(a, b), isTrue);
      await a.result.timeout(_ceiling);
      await Future<void>.delayed(Duration.zero);
      expect(wrote, hasLength(1));
    });
  });

  group('a book that does not', () {
    test(
      'a missing one is said, with no retry, and is not told to the index',
      () async {
        server = await FakeOpdsServer.start((r) {
          r.response.statusCode = 404;
        });
        final said = books.failures.first;
        final download = start();
        await expectLater(download.result, throwsA(isA<OpdsNotFound>()));
        final failure = await said.timeout(_ceiling);
        expect(failure.title, 'Senilità');
        expect(failure.failure, isA<OpdsNotFound>());
        expect(failure.retry, isNull);
        expect(wrote, isEmpty);
      },
    );

    test(
      'a server that failed offers a retry, which starts it again',
      () async {
        var served = 0;
        server = await FakeOpdsServer.start((r) {
          served++;
          if (served == 1) {
            r.response.statusCode = 503;
            return;
          }
          r.response.headers.contentType = ContentType.parse(
            'application/epub+zip',
          );
          r.response.add(List.filled(500, 1));
        });
        final said = books.failures.first;
        final first = start();
        await expectLater(first.result, throwsA(isA<OpdsNetworkFailure>()));
        final failure = await said.timeout(_ceiling);
        expect(failure.retry, isNotNull);

        failure.retry!();
        final again = books.downloads.activeFor('c1', 'urn:book:1');
        expect(again, isNotNull);
        expect(identical(again, first), isFalse);
        final book = await again!.result.timeout(_ceiling);
        expect(File(p.join(lib.path, book.path)).lengthSync(), 500);
      },
    );

    test(
      'a full disk or an unwritable folder is a storage failure, no retry',
      () async {
        await serveBook();
        // The books folder is a file: nothing can be made in it.
        File(p.join(lib.path, 'Libri')).writeAsStringSync('in the way');
        final said = books.failures.first;
        await expectLater(start().result, throwsA(isA<OpdsStorageFailure>()));
        final failure = await said.timeout(_ceiling);
        expect(failure.failure, isA<OpdsStorageFailure>());
        expect(failure.retry, isNull);
      },
    );

    test('a cancel says nothing', () async {
      final release = Completer<void>();
      server = await FakeOpdsServer.start((r) async {
        r.response.headers.chunkedTransferEncoding = true;
        r.response.add(List.filled(20000, 1));
        await r.response.flush();
        await release.future;
      });
      final download = start();
      await _received(download.progress, 20000);
      download.cancel();
      await expectLater(download.result, throwsA(isA<DownloadCancelled>()));
      release.complete();
      await Future<void>.delayed(Duration.zero);
      expect(failures, isEmpty);
      expect(wrote, isEmpty);
    });
  });

  test(
    'the sync handed over after the origins were asked for is heard',
    () async {
      // The Shelf on screen while the library opens: its rows ask before the
      // library's sync is made.
      await books.origins.refresh();
      final sync = StreamController<Set<String>>.broadcast();
      addTearDown(sync.close);
      books.followSync(sync.stream);

      File(p.join(lib.path, 'a.epub')).writeAsStringSync('x');
      Directory(p.join(lib.path, '.niman')).createSync();
      File(p.join(lib.path, BookOrigins.filePath)).writeAsStringSync(
        '{"a.epub":{"catalog":"c1","entry":"a","url":"u",'
        '"at":"2026-12-11T10:00:00Z"}}',
      );
      final changed = Completer<void>();
      books.origins.addListener(changed.complete);
      sync.add({BookOrigins.filePath});
      await changed.future.timeout(_ceiling);
      expect(books.origins.pathOf('c1', 'a'), 'a.epub');
    },
  );

  group('the library closing', () {
    test('leaves a retry offered before it with nothing to do', () async {
      server = await FakeOpdsServer.start((r) => r.response.statusCode = 503);
      final said = books.failures.first;
      await expectLater(start().result, throwsA(isA<OpdsNetworkFailure>()));
      final failure = await said.timeout(_ceiling);
      books.dispose();
      failure.retry!();
      expect(books.downloads.active, isEmpty);
    });

    test('cancels what is downloading, and says and tells nothing', () async {
      final release = Completer<void>();
      server = await FakeOpdsServer.start((r) async {
        r.response.headers.chunkedTransferEncoding = true;
        r.response.add(List.filled(20000, 1));
        await r.response.flush();
        await release.future;
      });
      final download = start();
      await _received(download.progress, 20000);
      books.dispose();
      await expectLater(download.result, throwsA(isA<DownloadCancelled>()));
      release.complete();
      await Future<void>.delayed(Duration.zero);
      expect(failures, isEmpty);
      expect(wrote, isEmpty);
      expect(
        [
          for (final e in Directory(lib.path).listSync(recursive: true))
            if (e is File && !p.isWithin(p.join(lib.path, '.niman'), e.path))
              p.basename(e.path),
        ],
        isEmpty,
        reason: 'no partial file is left',
      );
    });
  });

  group('an account that changed', () {
    CatalogFound found(String user) => CatalogFound(
      address: CatalogAddress.parse(server!.url('/opds').toString()),
      title: 'calibre',
      credentialsNeeded: true,
      searchable: false,
      user: user,
    );

    test('reaches the thumbnails: the next one is asked for with it', () async {
      // The server takes whatever password the test says it does now.
      var password = 'old';
      final seen = <String?>[];
      server = await FakeOpdsServer.start((r) {
        final header = r.headers.value(HttpHeaders.authorizationHeader);
        seen.add(header);
        final expected = 'Basic ${base64Credentials('reader', password)}';
        if (header != expected) {
          r.response
            ..statusCode = 401
            ..headers.set(HttpHeaders.wwwAuthenticateHeader, 'Basic realm="x"');
          return;
        }
        r.response.headers.contentType = ContentType.parse('image/jpeg');
        r.response.add(Uint8List.fromList(List.filled(50, 3)));
      });
      final added = await catalogs.add(
        found('reader'),
        name: 'calibre',
        password: 'old',
      );
      final one = await books
          .thumbnail(added, OpdsLink(href: '/1', url: server!.url('/1.jpg')))
          .bytes
          .timeout(_ceiling);
      expect(one, isNotNull);

      password = 'new';
      await catalogs.update(added.id, password: 'new');
      final two = await books
          .thumbnail(added, OpdsLink(href: '/2', url: server!.url('/2.jpg')))
          .bytes
          .timeout(_ceiling);
      expect(two, isNotNull, reason: 'the old password is not sent again');
    });

    List<String> pictures() => cache.existsSync()
        ? [for (final f in cache.listSync()) p.basename(f.path)]
        : [];

    test('drops the pictures of the catalog from the device, those of an '
        'account fetched in this run', () async {
      server = await FakeOpdsServer.start((r) {
        r.response.headers.contentType = ContentType.parse('image/jpeg');
        r.response.add(Uint8List.fromList(List.filled(50, 3)));
      });
      final added = await catalogs.add(found(''), name: 'calibre');
      await books
          .thumbnail(added, OpdsLink(href: '/1', url: server!.url('/1.jpg')))
          .bytes
          .timeout(_ceiling);
      expect(pictures(), hasLength(1));
      await catalogs.update(added.id, password: 'new', name: 'renamed');
      await catalogs.update(added.id, trustedFingerprint: 'AB:CD');
      await _until(() => pictures().isEmpty);
    });

    test('drops the pictures an earlier run kept, thumbnails not made yet '
        'in this one, when the catalog is removed', () async {
      server = await FakeOpdsServer.start((r) {});
      final added = await catalogs.add(found(''), name: 'calibre');
      await cache.create(recursive: true);
      final mine = '${CatalogCacheNames.catalogPrefix(added.id)}a.b';
      final others = '${CatalogCacheNames.catalogPrefix('other')}a.b';
      File(p.join(cache.path, mine)).writeAsBytesSync([1]);
      File(p.join(cache.path, others)).writeAsBytesSync([1]);
      await catalogs.remove(added.id);
      await _until(() => !File(p.join(cache.path, mine)).existsSync());
      expect(File(p.join(cache.path, others)).existsSync(), isTrue);
    });
  });

  group('the comics read online', () {
    late FakePageServer pageServer;

    setUp(() async {
      pageServer = await FakePageServer.start();
    });

    tearDown(() => pageServer.close());

    Catalog onPages({String user = '', String id = 'c1'}) => Catalog(
      id: id,
      name: 'comics',
      url: pageServer.catalog.toString(),
      user: user,
    );

    List<String> kept() => pages.existsSync()
        ? [for (final f in pages.listSync()) p.basename(f.path)]
        : [];

    test('are made on first use, and the folder is looked for then', () async {
      expect(pagesAsked, 0);
      // A catalog of the library: what is read from is the one it has now.
      final catalog = await catalogs.add(
        CatalogFound(
          address: CatalogAddress.parse(pageServer.catalog.toString()),
          title: 'comics',
          credentialsNeeded: false,
          searchable: false,
        ),
      );
      final comic = await books.readOnline(catalog, pageServer.entry());
      expect(pagesAsked, 1);
      await comic.page(0, width: 256).timeout(_ceiling);
      await comic.kept;
      expect(kept(), hasLength(1));
      final other = await books.readOnline(catalog, pageServer.entry());
      expect(pagesAsked, 1);
      expect(other.id, isNot(comic.id));
    });

    test('go with the library: what is open is closed', () async {
      final comic = await books.readOnline(onPages(), pageServer.entry());
      books.dispose();
      expect(comic.isClosed, isTrue);
      await expectLater(
        books.readOnline(onPages(), pageServer.entry()),
        throwsA(isA<StateError>()),
      );
    });

    test('lose their pages with an account that changed, and are asked for '
        'with the new one', () async {
      var password = 'old';
      await pageServer.close();
      pageServer = await FakePageServer.start(
        account: 'Basic ${base64Credentials('reader', 'old')}',
      );
      final added = await catalogs.add(
        CatalogFound(
          address: CatalogAddress.parse(pageServer.catalog.toString()),
          title: 'comics',
          credentialsNeeded: true,
          searchable: false,
          user: 'reader',
        ),
        name: 'comics',
        password: password,
      );
      final comic = await books.readOnline(added, pageServer.entry());
      await comic.page(0, width: 256).timeout(_ceiling);
      await comic.kept;
      expect(kept(), hasLength(1));

      password = 'new';
      await pageServer.close();
      pageServer = await FakePageServer.start(
        account: 'Basic ${base64Credentials('reader', password)}',
      );
      // The same catalog, at the new server's address and password.
      await catalogs.update(
        added.id,
        url: pageServer.catalog.toString(),
        password: password,
      );
      await _until(() => kept().isEmpty);
      final moved = (await catalogs.byId(added.id))!;
      final again = await books.readOnline(moved, pageServer.entry());
      await again.page(0, width: 256).timeout(_ceiling);
      await again.kept;
      expect(
        pageServer.asked.last.authorization,
        'Basic ${base64Credentials('reader', password)}',
      );
    });

    test('lose their pages with a catalog that was removed, though they were '
        'kept by an earlier run', () async {
      final catalog = await catalogs.add(
        CatalogFound(
          address: CatalogAddress.parse(pageServer.catalog.toString()),
          title: 'comics',
          credentialsNeeded: false,
          searchable: false,
        ),
      );
      // What an earlier run kept: the prefix is the catalog's.
      await pages.create(recursive: true);
      final mine = '${CatalogCacheNames.catalogPrefix(catalog.id)}a.b.0.256';
      final others = '${CatalogCacheNames.catalogPrefix('other')}a.b.0.256';
      File(p.join(pages.path, mine)).writeAsBytesSync([1]);
      File(p.join(pages.path, others)).writeAsBytesSync([1]);
      await catalogs.remove(catalog.id);
      await _until(() => !File(p.join(pages.path, mine)).existsSync());
      expect(File(p.join(pages.path, others)).existsSync(), isTrue);
    });
  });
}

String base64Credentials(String user, String password) =>
    base64.encode(utf8.encode('$user:$password'));

Future<void> _received(ValueListenable<DownloadProgress> progress, int bytes) {
  final done = Completer<void>();
  void check() {
    if (progress.value.received >= bytes && !done.isCompleted) {
      done.complete();
    }
  }

  progress.addListener(check);
  check();
  return done.future
      .timeout(_ceiling)
      .whenComplete(() => progress.removeListener(check));
}

/// Waits, a little at a time, until [done].
Future<void> _until(bool Function() done) async {
  final until = DateTime.now().add(_ceiling);
  while (!done()) {
    if (DateTime.now().isAfter(until)) fail('never came to be');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
