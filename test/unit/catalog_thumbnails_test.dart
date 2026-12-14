// Thumbnails of a catalog's entries (#1521): fetched when a row asks, kept in
// a device cache that is bounded and written whole, `data:` addresses decoded
// in place. Every wait is for the event, never for a time.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/thumbnails/catalog_thumbnails.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_key.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_opds_server.dart';

const Duration _ceiling = Duration(seconds: 120);

OpdsLink _link(Uri url) => OpdsLink(href: url.toString(), url: url);

void main() {
  late Directory dir;
  late Directory cacheDir;
  FakeOpdsServer? server;
  FakeOpdsServer? other;
  late CatalogThumbnails thumbnails;
  var access = const CatalogAccess();

  Catalog catalog({String user = ''}) => Catalog(
    id: 'c1',
    name: 'x',
    url: server!.url('/opds').toString(),
    user: user,
  );

  CatalogThumbnails make({
    int concurrency = 4,
    int maxImageBytes = 4 * 1024 * 1024,
    int cacheBytes = BoundedFolderCache.defaultMaxBytes,
    Duration retryAfter = const Duration(minutes: 2),
    Future<CatalogAccess> Function(Catalog catalog)? accessOf,
  }) => CatalogThumbnails(
    cache: BoundedFolderCache(cacheDir, maxBytes: cacheBytes),
    accessOf: accessOf ?? (_) async => access,
    concurrency: concurrency,
    maxImageBytes: maxImageBytes,
    retryAfter: retryAfter,
    timeout: const Duration(seconds: 20),
  );

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_thumbs_');
    cacheDir = Directory(p.join(dir.path, 'cache'));
    access = const CatalogAccess();
    thumbnails = make();
  });
  tearDown(() async {
    thumbnails.close();
    await server?.close();
    await other?.close();
    server = null;
    other = null;
    dir.deleteSync(recursive: true);
  });

  Uint8List image(int n, [int fill = 9]) =>
      Uint8List.fromList(List.filled(n, fill));

  Future<void> serveImages({String type = 'image/jpeg', int n = 100}) async {
    server = await FakeOpdsServer.start((r) {
      r.response.headers.contentType = ContentType.parse(type);
      r.response.add(image(n));
    });
  }

  List<String> cached() =>
      cacheDir.existsSync()
            ? [for (final f in cacheDir.listSync()) p.basename(f.path)]
            : <String>[]
        ..sort();

  group('a thumbnail', () {
    test('is fetched when asked for, and kept', () async {
      await serveImages();
      final url = server!.url('/cover/1.jpg');
      final bytes = await thumbnails.request(catalog(), _link(url)).bytes;
      expect(bytes, image(100));
      expect(server!.requests, hasLength(1));
      expect(cached(), [thumbnailKeyOf(url)]);
    });

    test(
      'is read from the cache the second time, by another service',
      () async {
        await serveImages();
        final url = server!.url('/cover/1.jpg');
        await thumbnails.request(catalog(), _link(url)).bytes;
        final again = make();
        addTearDown(again.close);
        expect(await again.request(catalog(), _link(url)).bytes, image(100));
        expect(server!.requests, hasLength(1));
      },
    );

    test('asked for twice at once is fetched once', () async {
      await serveImages();
      final url = server!.url('/cover/1.jpg');
      final results = await Future.wait([
        thumbnails.request(catalog(), _link(url)).bytes,
        thumbnails.request(catalog(), _link(url)).bytes,
      ]);
      expect(results, [image(100), image(100)]);
      expect(server!.requests, hasLength(1));
    });

    test('is the data of a data: address, with no network', () async {
      final png = image(40, 3);
      final plain = Uri.parse('data:image/png;base64,${base64.encode(png)}');
      expect(await thumbnails.request(_noServer(), _link(plain)).bytes, png);
      final escaped = Uri.parse('data:image/png,%03%03%03');
      expect(
        await thumbnails.request(_noServer(), _link(escaped)).bytes,
        Uint8List.fromList([3, 3, 3]),
      );
      expect(cached(), isEmpty, reason: 'it is in the feed already');
    });

    test('is none for a data: address that holds nothing', () async {
      expect(
        await thumbnails
            .request(_noServer(), _link(Uri.parse('data:image/png,')))
            .bytes,
        isNull,
      );
    });

    test('is none for an address that is neither web nor data', () async {
      final link = _link(Uri.parse('ftp://example.org/a.jpg'));
      expect(await thumbnails.request(_noServer(), link).bytes, isNull);
    });
  });

  group('a thumbnail that does not come', () {
    test('is none, and is not asked for again at once', () async {
      server = await FakeOpdsServer.start((r) => r.response.statusCode = 404);
      final url = server!.url('/cover/1.jpg');
      expect(await thumbnails.request(catalog(), _link(url)).bytes, isNull);
      expect(await thumbnails.request(catalog(), _link(url)).bytes, isNull);
      expect(server!.requests, hasLength(1));
      expect(cached(), isEmpty);
    });

    test('is asked for again once the wait is over', () async {
      server = await FakeOpdsServer.start((r) => r.response.statusCode = 404);
      thumbnails.close();
      thumbnails = make(retryAfter: Duration.zero);
      final url = server!.url('/cover/1.jpg');
      await thumbnails.request(catalog(), _link(url)).bytes;
      await thumbnails.request(catalog(), _link(url)).bytes;
      expect(server!.requests, hasLength(2));
    });

    test('is none for a web page, and for an image over the cap', () async {
      await serveImages(type: 'text/html');
      expect(
        await thumbnails.request(catalog(), _link(server!.url('/a'))).bytes,
        isNull,
      );
      await server!.close();
      await serveImages(n: 5000);
      thumbnails.close();
      thumbnails = make(maxImageBytes: 1000);
      expect(
        await thumbnails.request(catalog(), _link(server!.url('/b'))).bytes,
        isNull,
      );
      expect(cached(), isEmpty);
    });

    test(
      'is none when the catalog needs a password this device lacks',
      () async {
        await serveImages();
        access = const CatalogAccess(needsPassword: true);
        final bytes = await thumbnails
            .request(catalog(user: 'reader'), _link(server!.url('/a')))
            .bytes;
        expect(bytes, isNull);
        expect(server!.requests, isEmpty);
      },
    );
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
        r.response.headers.contentType = ContentType('image', 'png');
        r.response.add(image(10));
      });
      access = const CatalogAccess(
        credentials: OpdsCredentials(username: 'reader', password: 'p4ss'),
      );
      final bytes = await thumbnails
          .request(catalog(user: 'reader'), _link(server!.url('/a.png')))
          .bytes;
      expect(bytes, image(10));
    });

    test(
      'read before it changed is not made into a connection after it',
      () async {
        server = await FakeOpdsServer.start((r) {
          final auth = r.headers.value(HttpHeaders.authorizationHeader);
          if (auth != 'Basic ${base64.encode(utf8.encode('reader:new'))}') {
            r.response.statusCode = HttpStatus.unauthorized;
            r.response.headers.set(
              HttpHeaders.wwwAuthenticateHeader,
              'Basic realm="x"',
            );
            return;
          }
          r.response.headers.contentType = ContentType('image', 'png');
          r.response.add(image(10));
        });
        final gate = Completer<void>();
        var asked = 0;
        thumbnails.close();
        thumbnails = make(
          accessOf: (_) async {
            // The first read is held back until the account has changed.
            if (++asked == 1) {
              await gate.future;
              return const CatalogAccess(
                credentials: OpdsCredentials(
                  username: 'reader',
                  password: 'old',
                ),
              );
            }
            return const CatalogAccess(
              credentials: OpdsCredentials(username: 'reader', password: 'new'),
            );
          },
        );
        final request = thumbnails.request(
          catalog(user: 'reader'),
          _link(server!.url('/a.png')),
        );
        while (asked == 0) {
          await pumpEventQueue();
        }
        thumbnails.forget('c1');
        gate.complete();
        expect(await request.bytes.timeout(_ceiling), image(10));
        expect(asked, 2, reason: 'the old account was not used');
      },
    );

    test('is not sent to another origin', () async {
      other = await FakeOpdsServer.start((r) {
        r.response.statusCode = HttpStatus.unauthorized;
        r.response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Basic realm="y"',
        );
      });
      await serveImages();
      access = const CatalogAccess(
        credentials: OpdsCredentials(username: 'reader', password: 'p4ss'),
      );
      final bytes = await thumbnails
          .request(catalog(user: 'reader'), _link(other!.url('/a.png')))
          .bytes;
      expect(bytes, isNull);
      expect(other!.requests, isNotEmpty);
      expect(other!.requests.map((r) => r.authorization), everyElement(isNull));
    });
  });

  group('the network', () {
    test('is used by at most the number of fetches allowed at once', () async {
      var active = 0;
      var peak = 0;
      final arrived = <Completer<void>>[Completer(), Completer()];
      final release = Completer<void>();
      var seen = 0;
      server = await FakeOpdsServer.start((r) async {
        active++;
        if (active > peak) peak = active;
        if (seen < arrived.length) arrived[seen++].complete();
        await release.future;
        r.response.headers.contentType = ContentType('image', 'png');
        r.response.add(image(10));
        active--;
      });
      thumbnails.close();
      thumbnails = make(concurrency: 2);
      final requests = [
        for (var i = 0; i < 8; i++)
          thumbnails.request(catalog(), _link(server!.url('/c/$i.png'))),
      ];
      await Future.wait(arrived.map((c) => c.future)).timeout(_ceiling);
      release.complete();
      final all = await Future.wait(requests.map((r) => r.bytes));
      expect(all, everyElement(image(10)));
      expect(peak, 2);
    });

    test(
      'is not asked for a thumbnail that was given up before it began',
      () async {
        final first = Completer<void>();
        final release = Completer<void>();
        server = await FakeOpdsServer.start((r) async {
          if (!first.isCompleted) first.complete();
          await release.future;
          r.response.headers.contentType = ContentType('image', 'png');
          r.response.add(image(10));
        });
        thumbnails.close();
        thumbnails = make(concurrency: 1);
        final running = thumbnails.request(
          catalog(),
          _link(server!.url('/1.png')),
        );
        await first.future.timeout(_ceiling);
        final queued = thumbnails.request(
          catalog(),
          _link(server!.url('/2.png')),
        )..cancel();
        expect(await queued.bytes, isNull);
        release.complete();
        expect(await running.bytes, image(10));
        expect(server!.requests, hasLength(1));
      },
    );

    test('goes first to the thumbnail asked for last', () async {
      final first = Completer<void>();
      final release = Completer<void>();
      final order = <String>[];
      server = await FakeOpdsServer.start((r) async {
        order.add(r.uri.path);
        if (!first.isCompleted) first.complete();
        await release.future;
        r.response.headers.contentType = ContentType('image', 'png');
        r.response.add(image(10));
      });
      thumbnails.close();
      thumbnails = make(concurrency: 1);
      final all = [thumbnails.request(catalog(), _link(server!.url('/1.png')))];
      await first.future.timeout(_ceiling);
      all
        ..add(thumbnails.request(catalog(), _link(server!.url('/2.png'))))
        ..add(thumbnails.request(catalog(), _link(server!.url('/3.png'))));
      release.complete();
      await Future.wait(all.map((r) => r.bytes));
      expect(order, ['/1.png', '/3.png', '/2.png']);
    });
  });

  group('the cache', () {
    late BoundedFolderCache cache;

    Future<void> put(String key, int n) => cache.write(key, image(n));

    void age(String key, Duration by) =>
        File(p.join(cacheDir.path, key))
            .setLastModifiedSync(DateTime.now().subtract(by));

    setUp(() => cache = BoundedFolderCache(cacheDir, maxBytes: 1000));

    test('has nothing for a key it never kept', () async {
      expect(await cache.read('nothing'), isNull);
    });

    test('keeps what it is given, whole, and no temp file', () async {
      await put('a', 300);
      expect(await cache.read('a'), image(300));
      expect(cached(), ['a']);
    });

    test(
      'drops the least recently used when it grows past its bound',
      () async {
        await put('a', 300);
        await put('b', 300);
        await put('c', 300);
        age('a', const Duration(hours: 3));
        age('b', const Duration(hours: 2));
        age('c', const Duration(hours: 1, minutes: 30));
        // A read renews the stamp of what it reads: `a` is the one in use now.
        expect(await cache.read('a'), isNotNull);
        await put('d', 300);
        expect(cached(), ['a', 'd']);
        expect(await cache.size(), 600);
      },
    );

    test('keeps what was written last, however large', () async {
      await put('a', 300);
      await put('b', 300);
      age('a', const Duration(hours: 2));
      age('b', const Duration(hours: 1, minutes: 30));
      await put('c', 600);
      expect(cached(), ['c']);
    });

    test('counts a rewritten thumbnail once', () async {
      await put('a', 400);
      await put('a', 400);
      await put('b', 400);
      expect(cached(), ['a', 'b']);
    });

    test('is emptied by clear', () async {
      await put('a', 300);
      await cache.clear();
      expect(cached(), isEmpty);
      await put('b', 300);
      expect(cached(), ['b']);
    });

    test('drops the files of one prefix and leaves the others', () async {
      await put('x.1', 100);
      await put('x.2', 100);
      await put('y.1', 100);
      await cache.removeWithPrefix('x.');
      expect(cached(), ['y.1']);
      expect(await cache.size(), 100);
      // What it held is counted again: the bound is still the bound.
      await put('y.2', 450);
      await put('y.3', 450);
      expect(await cache.size(), lessThanOrEqualTo(1000));
      expect(cached(), contains('y.3'));
    });

    test('lists the keys of one prefix', () async {
      await put('x.1', 10);
      await put('x.2', 10);
      await put('y.1', 10);
      expect(await cache.keysWithPrefix('x.'), unorderedEquals(['x.1', 'x.2']));
      expect(await cache.keysWithPrefix('z.'), isEmpty);
    });

    test('names a thumbnail by the hash of its address', () {
      final key = thumbnailKeyOf(Uri.parse('https://x.org/a.jpg'));
      expect(key, hasLength(64));
      expect(key, matches(RegExp(r'^[0-9a-f]+$')));
      expect(thumbnailKeyOf(Uri.parse('https://x.org/b.jpg')), isNot(key));
    });
  });
}

Catalog _noServer() =>
    const Catalog(id: 'c0', name: 'none', url: 'http://127.0.0.1:1/opds');
