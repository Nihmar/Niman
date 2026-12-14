// What a catalog's rows read of the library's books (#1521): a book on its
// way, a book that is a file of the library, and what each button does —
// from the library's own engine, nothing read until the first row asks.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/opds/opds_drm.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/library_catalog_downloads.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_feeds.dart';
import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_opds_server.dart';
import '../fakes/opds_samples.dart';

const Duration _ceiling = Duration(seconds: 120);

void main() {
  late Directory lib;
  late FakeLibrarySession session;
  late LibraryBooks books;
  late ShelfCatalogs catalogs;
  late LibraryCatalogDownloads downloads;
  late List<String> opened;
  FakeOpdsServer? server;
  late Completer<void> release;

  LibraryBooks makeBooks(Directory dir) {
    final repo = LibraryConfigRepo(dir.path);
    final service = CatalogService(
      libraryPath: dir.path,
      config: repo,
      secrets: FakeCatalogSecretStore(),
    );
    session.catalogs = service;
    return LibraryBooks(
      root: dir.path,
      config: repo,
      catalogs: service,
      wrote: (root, files) async {},
      cacheDirectory: () async => Directory(p.join(dir.path, '.cache')),
    );
  }

  setUp(() async {
    release = Completer<void>();
    lib = await Directory.systemTemp.createTemp('niman_rows_');
    session = FakeLibrarySession();
    await session.open(lib.path, create: true);
    books = makeBooks(lib);
    session.books = books;
    catalogs = ShelfCatalogs(session);
    opened = [];
    downloads = LibraryCatalogDownloads(
      catalogs: catalogs,
      open: opened.add,
      readOnline: (catalog, entry) => opened.add('online:${entry.id}'),
      defaultFolder: () => 'Libri',
      unknownAuthor: () => 'Autore sconosciuto',
    );
  });

  tearDown(() async {
    if (!release.isCompleted) release.complete();
    downloads.dispose();
    catalogs.dispose();
    books.dispose();
    await server?.close();
    server = null;
    await session.close();
    await session.dispose();
    await lib.delete(recursive: true);
  });

  Catalog catalog() =>
      Catalog(id: 'c1', name: 'calibre', url: server!.url('/opds').toString());

  final entry = catalogBook('urn:book:1', 'Senilità');

  /// Completes when [done] holds, told by the rows' own notifications.
  Future<void> until(bool Function() done) {
    final completer = Completer<void>();
    void check() {
      if (done() && !completer.isCompleted) completer.complete();
    }

    downloads.addListener(check);
    check();
    return completer.future
        .timeout(_ceiling)
        .whenComplete(() => downloads.removeListener(check));
  }

  group('nothing is read before a row asks', () {
    test('the index of origins is not loaded by the Shelf being there', () {
      expect(books.origins.isLoaded, isFalse);
      expect(Directory(p.join(lib.path, '.niman')).existsSync(), isFalse);
    });

    test('and the first row loads it, once', () async {
      server = await FakeOpdsServer.start((r) {});
      downloads
        ..stateOf(catalog(), entry)
        ..stateOf(catalog(), entry);
      await books.origins.refresh().timeout(_ceiling);
      expect(books.origins.isLoaded, isTrue);
    });
  });

  group('a book', () {
    test('that is not here, is as its entry says', () async {
      server = await FakeOpdsServer.start((r) {});
      expect(downloads.stateOf(catalog(), entry), isA<CatalogDownloadable>());
      expect(downloads.readOf(catalog(), entry), isNull);
      expect(downloads.cancelOf(catalog(), entry), isNull);
      final drm = catalogBook(
        'drm',
        'Racconti',
        formats: [
          catalogFormat(OpdsFormat.epub, indirect: [OpdsDrm.adept]),
        ],
      );
      expect(downloads.stateOf(catalog(), drm), isA<CatalogProtected>());
      expect(
        downloads.downloadOf(catalog(), drm, drm.acquisitions.single),
        isNull,
        reason: 'DRM is shown, not downloaded',
      );
    });

    test(
      'goes from downloading to in the library, and is read from there',
      () async {
        final body = List.filled(30000, 5);
        server = await FakeOpdsServer.start((r) async {
          r.response.headers.contentType = ContentType.parse(
            'application/epub+zip',
          );
          r.response.contentLength = body.length;
          r.response.add(body.sublist(0, 20000));
          await r.response.flush();
          await release.future;
          r.response.add(body.sublist(20000));
        });
        final acquisition = sampleAcquisition(server!.url('/get/1.epub'));
        final book = sampleEntry(acquisitions: [acquisition]);

        final start = downloads.downloadOf(catalog(), book, acquisition)!;
        start();
        final running = downloads.stateOf(catalog(), book);
        expect(running, isA<CatalogDownloading>());

        await until(
          () =>
              downloads.stateOf(catalog(), book) is CatalogDownloading &&
              (downloads.stateOf(
                    catalog(),
                    book,
                  ) as CatalogDownloading).progress !=
                  null,
        );
        final partial = (downloads.stateOf(
          catalog(),
          book,
        ) as CatalogDownloading).progress!;
        expect(partial, greaterThan(0));
        expect(partial, lessThan(1));
        expect(downloads.cancelOf(catalog(), book), isNotNull);
        expect(downloads.readOf(catalog(), book), isNull);

        release.complete();
        await until(
          () => downloads.stateOf(catalog(), book) is CatalogInLibrary,
        );
        final here = downloads.stateOf(catalog(), book) as CatalogInLibrary;
        expect(here.path, 'Libri/Italo Svevo/Senilità.epub');
        expect(File(p.join(lib.path, here.path)).lengthSync(), 30000);

        downloads.readOf(catalog(), book)!();
        expect(opened, [here.path]);
        expect(downloads.cancelOf(catalog(), book), isNull);
      },
    );

    test(
      'is cancelled from its row, and is a book to download again',
      () async {
        server = await FakeOpdsServer.start((r) async {
          r.response.headers.chunkedTransferEncoding = true;
          r.response.add(List.filled(20000, 1));
          await r.response.flush();
          await release.future;
        });
        final acquisition = sampleAcquisition(server!.url('/get/1.epub'));
        final book = sampleEntry(acquisitions: [acquisition]);
        downloads.downloadOf(catalog(), book, acquisition)!();
        // Some of it is in: the connection is up, and the rest is held.
        final running = books.downloads.activeFor('c1', book.id)!;
        final some = Completer<void>();
        void check() {
          if (running.progress.value.received >= 20000 && !some.isCompleted) {
            some.complete();
          }
        }

        running.progress.addListener(check);
        check();
        await some.future.timeout(_ceiling);
        running.progress.removeListener(check);

        downloads.cancelOf(catalog(), book)!();
        await until(
          () => downloads.stateOf(catalog(), book) is! CatalogDownloading,
        );
        expect(downloads.stateOf(catalog(), book), isA<CatalogDownloadable>());
      },
    );
  });

  group('a comic the catalog serves page by page', () {
    OpdsPageStream pages() => OpdsPageTemplate(
      template: '/p/{pageNumber}',
      base: Uri.parse('https://books.test/opds'),
      count: 4,
    );

    test('is read online by the library, whatever else it is', () async {
      server = await FakeOpdsServer.start((r) {});
      final both = catalogBook('both', 'Both', pageStream: pages());
      downloads.readOnlineOf(catalog(), both)!();
      expect(opened, ['online:both']);
      // A comic that has pages and no file is readable, not "no format".
      final only = catalogBook(
        'only',
        'Only pages',
        formats: const [],
        pageStream: pages(),
      );
      expect(downloads.stateOf(catalog(), only), isA<CatalogOnlineOnly>());
      expect(downloads.stateOf(catalog(), both), isA<CatalogDownloadable>());
    });

    test('and a book with no pages has nothing to read online', () async {
      server = await FakeOpdsServer.start((r) {});
      expect(downloads.readOnlineOf(catalog(), catalogBook('b', 'B')), isNull);
    });

    test('is left alone while no library is open', () async {
      server = await FakeOpdsServer.start((r) {});
      session
        ..books = null
        ..catalogs = null
        ..notify();
      await Future<void>.delayed(Duration.zero);
      final both = catalogBook('both', 'Both', pageStream: pages());
      expect(downloads.readOnlineOf(catalog(), both), isNull);
    });
  });

  group('without a library', () {
    test(
      'rows are as their entries say, and no button has anything to do',
      () async {
        server = await FakeOpdsServer.start((r) {});
        session
          ..books = null
          ..catalogs = null
          ..notify();
        await Future<void>.delayed(Duration.zero);
        expect(downloads.stateOf(catalog(), entry), isA<CatalogDownloadable>());
        expect(
          downloads.downloadOf(catalog(), entry, entry.acquisitions.single),
          isNull,
        );
      },
    );
  });

  group('another library', () {
    test("has its own books, and the old one's are not answered", () async {
      server = await FakeOpdsServer.start((r) {
        r.response.headers.contentType = ContentType.parse(
          'application/epub+zip',
        );
        r.response.add(List.filled(100, 1));
      });
      final acquisition = sampleAcquisition(server!.url('/get/1.epub'));
      final book = sampleEntry(acquisitions: [acquisition]);
      downloads.downloadOf(catalog(), book, acquisition)!();
      await until(() => downloads.stateOf(catalog(), book) is CatalogInLibrary);

      final other = await Directory.systemTemp.createTemp('niman_rows2_');
      addTearDown(() => other.delete(recursive: true));
      final otherBooks = makeBooks(other);
      addTearDown(otherBooks.dispose);
      session
        ..books = otherBooks
        ..notify();
      await until(
        () => downloads.stateOf(catalog(), book) is! CatalogInLibrary,
      );
      expect(downloads.stateOf(catalog(), book), isA<CatalogDownloadable>());
    });
  });
}
