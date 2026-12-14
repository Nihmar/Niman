// A book taken from a catalog into the library (#1521): streamed to a hidden
// file and renamed in, cancellable, with a failure that says why and leaves
// nothing behind. Every wait is for the event itself, never for a time.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_secret.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/download/book_download.dart';
import 'package:niman/src/opds/download/book_downloads.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/opds/download/disk_full.dart';
import 'package:niman/src/opds/download/download_cancelled.dart';
import 'package:niman/src/opds/opds_client.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_opds_server.dart';
import '../fakes/opds_samples.dart';

/// The most a test waits for an event that is certain to come: a ceiling for
/// a hung run, not a pause.
const Duration _ceiling = Duration(seconds: 120);

void main() {
  late Directory lib;
  late LibraryConfigRepo repo;
  late FakeCatalogSecretStore secrets;
  late BookDownloads downloads;
  FakeOpdsServer? server;
  FakeOpdsServer? other;

  setUp(() async {
    lib = await Directory.systemTemp.createTemp('niman_downloads_');
    repo = LibraryConfigRepo(lib.path);
    secrets = FakeCatalogSecretStore();
    downloads = BookDownloads(
      libraryRoot: lib.path,
      config: repo,
      catalogs: CatalogService(
        libraryPath: lib.path,
        config: repo,
        secrets: secrets,
      ),
      timeout: const Duration(seconds: 20),
    );
  });

  tearDown(() async {
    downloads.dispose();
    await server?.close();
    await other?.close();
    server = null;
    other = null;
    await lib.delete(recursive: true);
  });

  Catalog catalog({String user = ''}) => Catalog(
    id: 'c1',
    name: 'calibre',
    url: server!.url('/opds').toString(),
    user: user,
  );

  BookDownload start({
    Catalog? from,
    String path = '/get/1.epub',
    String title = 'Senilità',
    List<String> authors = const ['Italo Svevo'],
    OpdsFormat format = OpdsFormat.epub,
    Uri? at,
  }) {
    final c = from ?? catalog();
    return downloads.start(
      catalog: c,
      entry: sampleEntry(title: title, authors: authors),
      acquisition: sampleAcquisition(at ?? server!.url(path), format: format),
      defaultFolder: 'Libri',
      unknownAuthor: 'Autore sconosciuto',
    );
  }

  /// Every file of the library but its own `.niman`, library-relative.
  List<String> files() => [
    for (final e in lib.listSync(recursive: true))
      p.posix.joinAll(p.split(p.relative(e.path, from: lib.path))),
  ].where((path) => !path.startsWith('.niman')).toList()..sort();

  /// Completes once the download has received [bytes].
  Future<void> received(BookDownload download, int bytes) {
    final done = Completer<void>();
    void check() {
      if (download.progress.value.received >= bytes && !done.isCompleted) {
        done.complete();
      }
    }

    download.progress.addListener(check);
    check();
    return done.future
        .timeout(_ceiling)
        .whenComplete(() => download.progress.removeListener(check));
  }

  List<int> bytes(int n, [int fill = 7]) => List.filled(n, fill);

  Future<void> serveBook(
    List<int> body, {
    String type = 'application/epub+zip',
  }) async {
    server = await FakeOpdsServer.start((r) {
      r.response.headers.contentType = ContentType.parse(type);
      r.response.contentLength = body.length;
      r.response.add(body);
    });
  }

  group('a book that arrives', () {
    test('is in the author’s folder, whole, with where it came from', () async {
      await serveBook(bytes(5000));
      final download = start();
      final book = await download.result.timeout(_ceiling);
      expect(book.path, 'Libri/Italo Svevo/Senilità.epub');
      expect(book.reused, isFalse);
      expect(files(), ['Libri', 'Libri/Italo Svevo', book.path]);
      expect(File(p.join(lib.path, book.path)).lengthSync(), 5000);
      final origin = await BookOrigins(lib.path).originOf(book.path);
      expect(origin, book.origin);
      expect(origin!.catalogId, 'c1');
      expect(origin.entryId, 'urn:book:1');
      expect(origin.url, server!.url('/get/1.epub').toString());
      expect(download.progress.value.received, 5000);
      expect(download.progress.value.fraction, 1);
      expect(await downloads.folder.current(), 'Libri');
    });

    test('is a pdf or a comic under its own extension', () async {
      await serveBook(bytes(10), type: 'application/pdf');
      final book = await start(
        format: OpdsFormat.pdf,
        title: 'Dune',
        authors: const [],
      ).result.timeout(_ceiling);
      expect(book.path, 'Libri/Autore sconosciuto/Dune.pdf');
    });

    test('says how far it is, and the size when the server did', () async {
      final release = Completer<void>();
      // A body of a known length is held back until a buffer's worth is
      // written, so the first part is a good deal more than a few bytes.
      server = await FakeOpdsServer.start((r) async {
        r.response.contentLength = 60000;
        r.response.add(bytes(20000));
        await r.response.flush();
        await release.future;
        r.response.add(bytes(40000));
      });
      final download = start();
      await received(download, 20000);
      expect(download.progress.value.total, 60000);
      expect(download.progress.value.fraction, closeTo(1 / 3, 0.001));
      expect(download.isFinished, isFalse);
      expect(downloads.activeFor('c1', 'urn:book:1'), same(download));
      release.complete();
      await download.result.timeout(_ceiling);
      expect(download.progress.value.received, 60000);
      expect(downloads.activeFor('c1', 'urn:book:1'), isNull);
    });

    test('has no fraction when the server gave no size', () async {
      server = await FakeOpdsServer.start((r) async {
        r.response.headers.chunkedTransferEncoding = true;
        r.response.add(bytes(64));
      });
      final download = start();
      await download.result.timeout(_ceiling);
      expect(download.progress.value.received, 64);
      expect(download.progress.value.total, isNull);
      expect(download.progress.value.fraction, isNull);
    });

    test('is not written twice when the library holds the same book', () async {
      await serveBook(bytes(100));
      final first = await start().result.timeout(_ceiling);
      final second = await start().result.timeout(_ceiling);
      expect(second.path, first.path);
      expect(second.reused, isTrue);
      expect(files(), ['Libri', 'Libri/Italo Svevo', first.path]);
    });

    test('takes a free name when another book has its name', () async {
      await serveBook(bytes(100, 1));
      final first = await start().result.timeout(_ceiling);
      await server!.close();
      await serveBook(bytes(100, 2));
      final second = await start().result.timeout(_ceiling);
      expect(first.path, 'Libri/Italo Svevo/Senilità.epub');
      expect(second.path, 'Libri/Italo Svevo/Senilità_1.epub');
      expect(second.reused, isFalse);
    });

    test('is one download however many times it is asked for', () async {
      final release = Completer<void>();
      server = await FakeOpdsServer.start((r) async {
        await release.future;
        r.response.add(bytes(10));
      });
      final first = start();
      expect(start(), same(first));
      expect(downloads.active, [first]);
      release.complete();
      await first.result.timeout(_ceiling);
    });

    test('tells its listeners when one starts, advances and ends', () async {
      await serveBook(bytes(10));
      final seen = <List<String>>[];
      downloads.addListener(
        () => seen.add([for (final d in downloads.active) d.title]),
      );
      final download = start();
      expect(seen, [
        ['Senilità'],
      ]);
      await download.result.timeout(_ceiling);
      // The registry hears of the end on the same turn the result does.
      await Future<void>.delayed(Duration.zero);
      expect(seen.last, isEmpty);
      expect(downloads.active, isEmpty);
    });
  });

  group('a book that does not arrive leaves nothing', () {
    Future<Object> failureOf(BookDownload download) async {
      try {
        await download.result.timeout(_ceiling);
      } on Object catch (error) {
        return error;
      }
      fail('the download succeeded');
    }

    test('a catalog that wants an account says so', () async {
      server = await FakeOpdsServer.start((r) {
        r.response.statusCode = HttpStatus.unauthorized;
        r.response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Basic realm="x"',
        );
      });
      final error = await failureOf(start());
      expect(error, isA<OpdsAuthFailure>());
      expect((error as OpdsAuthFailure).credentialsSent, isFalse);
      expect(files(), isEmpty);
    });

    test('an account the catalog refuses says so', () async {
      server = await FakeOpdsServer.start((r) {
        r.response.statusCode = HttpStatus.unauthorized;
        r.response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Basic realm="x"',
        );
      });
      final c = catalog(user: 'reader');
      await secrets.write(
        lib.path,
        c.id,
        CatalogSecret(origin: c.origin, password: 'wrong'),
      );
      final error = await failureOf(start(from: c));
      expect(error, isA<OpdsAuthFailure>());
      expect((error as OpdsAuthFailure).credentialsSent, isTrue);
      expect(files(), isEmpty);
    });

    test(
      'a catalog whose password this device lacks is not even asked',
      () async {
        await serveBook(bytes(10));
        final error = await failureOf(start(from: catalog(user: 'reader')));
        expect(error, isA<OpdsAuthFailure>());
        expect(server!.requests, isEmpty);
        expect(files(), isEmpty);
      },
    );

    test(
      'a server error is a network failure that carries its status',
      () async {
        server = await FakeOpdsServer.start((r) => r.response.statusCode = 503);
        final error = await failureOf(start());
        expect(error, isA<OpdsNetworkFailure>());
        expect((error as OpdsNetworkFailure).status, 503);
        expect(files(), isEmpty);
      },
    );

    test('a book that is not there is not found', () async {
      server = await FakeOpdsServer.start((r) => r.response.statusCode = 404);
      expect(await failureOf(start()), isA<OpdsNotFound>());
      expect(files(), isEmpty);
    });

    test('a connection cut short is a network failure', () async {
      server = await FakeOpdsServer.start((r) async {
        r.response.contentLength = 1000;
        r.response.add(bytes(100));
        await r.response.flush();
        (await r.response.detachSocket(writeHeaders: false)).destroy();
      });
      expect(await failureOf(start()), isA<OpdsNetworkFailure>());
      expect(files(), isEmpty);
    });

    test('a book over the cap is refused, announced or not', () async {
      downloads.dispose();
      downloads = BookDownloads(
        libraryRoot: lib.path,
        config: repo,
        catalogs: CatalogService(
          libraryPath: lib.path,
          config: repo,
          secrets: secrets,
        ),
        maxBytes: 500,
      );
      server = await FakeOpdsServer.start((r) async {
        if (r.uri.path == '/get/chunked.epub') {
          r.response.headers.chunkedTransferEncoding = true;
          r.response.add(bytes(400));
          await r.response.flush();
          r.response.add(bytes(400));
          return;
        }
        r.response.contentLength = 1000;
        r.response.add(bytes(1000));
      });
      expect(await failureOf(start()), isA<OpdsProtocolFailure>());
      expect(
        await failureOf(start(path: '/get/chunked.epub')),
        isA<OpdsProtocolFailure>(),
      );
      expect(files(), isEmpty);
    });

    test('a web page is not a book', () async {
      await serveBook(utf8.encode('<html>login</html>'), type: 'text/html');
      expect(await failureOf(start()), isA<OpdsProtocolFailure>());
      expect(files(), isEmpty);
    });

    test('an unreachable catalog is a network failure', () async {
      await serveBook(bytes(1));
      final c = catalog();
      final url = server!.url('/get/1.epub');
      await server!.close();
      expect(
        await failureOf(start(from: c, at: url)),
        isA<OpdsNetworkFailure>(),
      );
      expect(files(), isEmpty);
    });

    test('a folder that cannot be made is a storage failure', () async {
      await serveBook(bytes(10));
      // A file where the download folder should be.
      File(p.join(lib.path, 'Libri')).writeAsStringSync('in the way');
      final error = await failureOf(start());
      expect(error, isA<OpdsStorageFailure>());
      expect((error as OpdsStorageFailure).diskFull, isFalse);
      expect(files(), ['Libri']);
    });

    test(
      'a cancelled download leaves no partial file, nor its folders',
      () async {
        final hold = Completer<void>();
        server = await FakeOpdsServer.start((r) async {
          r.response.headers.chunkedTransferEncoding = true;
          r.response.add(bytes(20000));
          await r.response.flush();
          await hold.future;
        });
        final download = start();
        await received(download, 20000);
        // The hidden file is there while it downloads.
        expect(files().where((f) => p.basename(f).startsWith('.')), isNotEmpty);
        download.cancel();
        expect(await failureOf(download), isA<DownloadCancelled>());
        expect(files(), isEmpty);
        expect(downloads.active, isEmpty);
        hold.complete();
      },
    );

    test('cancelling before it has begun stops it', () async {
      await serveBook(bytes(10));
      final download = start()..cancel();
      expect(await failureOf(download), isA<DownloadCancelled>());
      expect(files(), isEmpty);
    });

    test('a cancel that comes while the catalog is still answering', () async {
      final asked = Completer<void>();
      final hold = Completer<void>();
      server = await FakeOpdsServer.start((r) async {
        asked.complete();
        await hold.future;
      });
      final download = start();
      await asked.future.timeout(_ceiling);
      download.cancel();
      expect(await failureOf(download), isA<DownloadCancelled>());
      expect(files(), isEmpty);
      hold.complete();
    });
  });

  group('the account', () {
    test('answers the challenge of the catalog', () async {
      server = await FakeOpdsServer.start((r) {
        final auth = r.headers.value(HttpHeaders.authorizationHeader);
        if (auth != 'Basic ${base64.encode(utf8.encode('reader:p4ss'))}') {
          r.response.statusCode = HttpStatus.unauthorized;
          r.response.headers.set(
            HttpHeaders.wwwAuthenticateHeader,
            'Basic realm="x"',
          );
          return;
        }
        r.response.add(bytes(10));
      });
      final c = catalog(user: 'reader');
      await secrets.write(
        lib.path,
        c.id,
        CatalogSecret(origin: c.origin, password: 'p4ss'),
      );
      final book = await start(from: c).result.timeout(_ceiling);
      expect(book.reused, isFalse);
    });

    test('an entry of an OPDS 2.0 feed is taken under its identifier, '
        'the account answering the authentication document', () async {
      server = await FakeOpdsServer.start((r) {
        if (r.uri.path == '/opds/v2') {
          r.response.headers.contentType = ContentType.parse(
            'application/opds+json',
          );
          r.response.write(
            jsonEncode({
              'metadata': {'title': 'v2'},
              'publications': [
                {
                  'metadata': {
                    'title': 'Senilita',
                    'identifier': 'urn:isbn:9780000000002',
                    'author': 'Italo Svevo',
                  },
                  'links': [
                    {
                      'rel': 'http://opds-spec.org/acquisition/open-access',
                      'href': '/get/1.epub',
                      'type': 'application/epub+zip',
                    },
                  ],
                },
              ],
            }),
          );
          return;
        }
        final auth = r.headers.value(HttpHeaders.authorizationHeader);
        if (auth != 'Basic ${base64.encode(utf8.encode('reader:p4ss'))}') {
          r.response.statusCode = HttpStatus.unauthorized;
          r.response.headers.contentType = ContentType.parse(
            'application/opds-authentication+json',
          );
          r.response.write(
            '{"title":"x","authentication":'
            '[{"type":"http://opds-spec.org/auth/basic"}]}',
          );
          return;
        }
        r.response.add(bytes(10));
      });
      final c = catalog(user: 'reader');
      await secrets.write(
        lib.path,
        c.id,
        CatalogSecret(origin: c.origin, password: 'p4ss'),
      );
      final reader = OpdsClient(catalog: server!.url('/opds/v2'));
      final entry = (await reader.root()).entries.single;
      reader.close();
      final book = await downloads
          .start(
            catalog: c,
            entry: entry,
            acquisition: entry.openable.single,
            defaultFolder: 'Libri',
            unknownAuthor: 'Autore sconosciuto',
          )
          .result
          .timeout(_ceiling);
      expect(book.path, 'Libri/Italo Svevo/Senilita.epub');
      expect(book.origin.entryId, 'urn:isbn:9780000000002');
    });

    test(
      'never goes to another origin: not on a redirect, not on a link',
      () async {
        other = await FakeOpdsServer.start((r) {
          // The other server asks for an account, as a mirror might.
          r.response.statusCode = HttpStatus.unauthorized;
          r.response.headers.set(
            HttpHeaders.wwwAuthenticateHeader,
            'Basic realm="y"',
          );
        });
        server = await FakeOpdsServer.start((r) {
          if (r.uri.path == '/get/redirect.epub') {
            r.response.statusCode = HttpStatus.found;
            r.response.headers.set(
              HttpHeaders.locationHeader,
              other!.url('/mirror.epub').toString(),
            );
            return;
          }
          r.response.statusCode = HttpStatus.unauthorized;
          r.response.headers.set(
            HttpHeaders.wwwAuthenticateHeader,
            'Basic realm="x"',
          );
        });
        final c = catalog(user: 'reader');
        await secrets.write(
          lib.path,
          c.id,
          CatalogSecret(origin: c.origin, password: 'p4ss'),
        );
        for (final download in [
          start(from: c, path: '/get/redirect.epub'),
          start(from: c, at: other!.url('/direct.epub')),
        ]) {
          await expectLater(download.result, throwsA(isA<OpdsAuthFailure>()));
        }
        expect(other!.requests, isNotEmpty);
        expect(
          other!.requests.map((r) => r.authorization),
          everyElement(isNull),
          reason: 'the other server never saw the account',
        );
        expect(files(), isEmpty);
      },
    );
  });

  group('the registry', () {
    test('an acquisition Niman cannot take is refused up front', () async {
      await serveBook(bytes(1));
      expect(
        () => start(format: OpdsFormat.azw3),
        throwsA(isA<ArgumentError>()),
      );
      expect(downloads.active, isEmpty);
    });

    test('disposed with a download running, it ends quietly', () async {
      final hold = Completer<void>();
      server = await FakeOpdsServer.start((r) async {
        r.response.headers.chunkedTransferEncoding = true;
        r.response.add(bytes(20000));
        await r.response.flush();
        await hold.future;
      });
      final download = start();
      await received(download, 20000);
      downloads.dispose();
      await expectLater(download.result, throwsA(isA<DownloadCancelled>()));
      // One more turn: the registry's own hearing of the end, which must not
      // tell a notifier that is gone.
      await Future<void>.delayed(Duration.zero);
      hold.complete();
      expect(files(), isEmpty);
    });
  });

  group('a full disk', () {
    test('is told by the codes of the platform that is running', () {
      for (final code in [112, 39]) {
        expect(isDiskFullCode(code, platform: DiskPlatform.windows), isTrue);
      }
      for (final code in [28, 122]) {
        expect(isDiskFullCode(code, platform: DiskPlatform.linux), isTrue);
      }
      for (final code in [28, 69]) {
        expect(isDiskFullCode(code, platform: DiskPlatform.apple), isTrue);
      }
    });

    test('is not told by a code that means something else there', () {
      // ENOTEMPTY on Linux, ERROR_INSUFFICIENT_BUFFER and
      // ERROR_OUT_OF_PAPER on Windows.
      expect(isDiskFullCode(39, platform: DiskPlatform.linux), isFalse);
      expect(isDiskFullCode(39, platform: DiskPlatform.apple), isFalse);
      expect(isDiskFullCode(122, platform: DiskPlatform.windows), isFalse);
      expect(isDiskFullCode(28, platform: DiskPlatform.windows), isFalse);
      expect(isDiskFullCode(112, platform: DiskPlatform.linux), isFalse);
      expect(isDiskFullCode(69, platform: DiskPlatform.linux), isFalse);
      expect(isDiskFullCode(null), isFalse);
    });

    test('is read from the error of a write', () {
      final error = FileSystemException(
        'x',
        'y',
        OSError('full', DiskPlatform.current.fullCodes.first),
      );
      expect(isDiskFull(error), isTrue);
      expect(isDiskFull(const FileSystemException('x', 'y')), isFalse);
    });
  });
}
