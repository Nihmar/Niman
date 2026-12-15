// Where a comic read online is left (#1526): kept on the device under a key
// of its own, started from the server's last read when nothing is kept,
// written beside the library's when the comic is a file of it, and carried
// into the library's reading positions when it is downloaded.
//
// Every wait is for the event itself.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/online_comic_places.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/outside_place_carry.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_opds_server.dart';
import '../fakes/opds_samples.dart';

const Duration _ceiling = Duration(seconds: 120);

void main() {
  late Directory dir;
  late Directory library;
  late OutsideBooks device;
  late ReadingPositions positions;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('niman_online_places_');
    library = await Directory(p.join(dir.path, 'library')).create();
    device = OutsideBooks(() async => p.join(dir.path, 'device'));
    positions = ReadingPositions(library.path);
  });

  tearDown(() => dir.delete(recursive: true));

  const here = PdfLocation(page: 12);
  const mangaChoice = ComicChoice(direction: ComicDirection.rightToLeft);

  group('the key', () {
    test("is the catalog's and the entry's, and none of a file's", () {
      final key = onlineComicKey('9f3a6c1d0b27e845', 'urn:uuid:1234');
      expect(key, startsWith('opds:9f3a6c1d0b27e845:'));
      expect(key, isNot(startsWith('id:')));
      expect(key, isNot(startsWith('sha256:')));
    });

    test('tells one entry from another, and one catalog from another', () {
      final keys = {
        onlineComicKey('c1', 'a'),
        onlineComicKey('c1', 'b'),
        onlineComicKey('c2', 'a'),
        onlineComicKey('c1', 'a'),
      };
      expect(keys, hasLength(3));
    });

    test("is as long as any other, whatever the entry's id is", () {
      final long = onlineComicKey('c1', 'https://x.example/${'a' * 5000}');
      expect(long.length, onlineComicKey('c1', 'a').length);
    });
  });

  group('where the comic starts', () {
    OnlineComicPlaces places({int? serverPage}) =>
        OnlineComicPlaces(device: device, key: 'k', serverPage: serverPage);

    test('is the place kept on the device', () async {
      await device.write('k', here);
      expect(await places(serverPage: 3).read('k'), here);
    });

    test('is, with none kept, where the server says it was read', () async {
      final location = await places(serverPage: 3).read('k');
      expect(location, const PdfLocation(page: 3));
      // Starting there is not reading: nothing was written.
      expect(await device.read('k'), isNull);
    });

    test('is the first page when neither says', () async {
      expect(await places().read('k'), isNull);
    });
  });

  group('while it is read', () {
    test('the device keeps the place and the choice, and the library is '
        'left alone while the comic is none of its files', () async {
      final places = OnlineComicPlaces(
        device: device,
        key: 'k',
        positions: positions,
        inLibrary: () => null,
      );
      await places.write('k', here, progress: 0.4);
      await places.setComicChoice('k', mangaChoice);
      expect(await device.read('k'), here);
      expect(await device.comicChoice('k'), mangaChoice);
      expect(
        File(p.join(library.path, ReadingPositions.filePath)).existsSync(),
        isFalse,
      );
    });

    test('once the comic is a file of the library the place and the choice '
        'are written there too', () async {
      var path = null as String?;
      final places = OnlineComicPlaces(
        device: device,
        key: 'k',
        positions: positions,
        inLibrary: () => path,
      );
      await places.write('k', const PdfLocation(page: 2));
      path = 'Comics/Saga.cbz';
      await places.write('k', here, progress: 0.5);
      await places.setComicChoice('k', mangaChoice);
      expect(await positions.read('Comics/Saga.cbz'), here);
      expect(await positions.comicChoice('Comics/Saga.cbz'), mangaChoice);
      expect(await device.read('k'), here);
    });
  });

  group('carrying the place into the library', () {
    OutsidePlace place() => OutsidePlace(device, 'k');

    test('writes the place and the choice for the file', () async {
      await device.write('k', here);
      await device.setComicChoice('k', mangaChoice);
      await carryPlaceToLibrary(
        place: place(),
        positions: positions,
        path: 'Comics/Saga.cbz',
        keepTheLibrarys: true,
      );
      expect(await positions.read('Comics/Saga.cbz'), here);
      expect(await positions.comicChoice('Comics/Saga.cbz'), mangaChoice);
    });

    test('leaves a library that has a place for the file as it is', () async {
      await device.write('k', here);
      await device.setComicChoice('k', mangaChoice);
      await positions.write('Comics/Saga.cbz', const PdfLocation(page: 40));
      await carryPlaceToLibrary(
        place: place(),
        positions: positions,
        path: 'Comics/Saga.cbz',
        keepTheLibrarys: true,
      );
      expect(
        await positions.read('Comics/Saga.cbz'),
        const PdfLocation(page: 40),
      );
      expect(
        await positions.comicChoice('Comics/Saga.cbz'),
        isNot(mangaChoice),
      );
    });

    test(
      'keeps a choice the library already has, and brings the place',
      () async {
        await device.write('k', here);
        await device.setComicChoice('k', mangaChoice);
        await positions.setComicChoice(
          'Comics/Saga.cbz',
          const ComicChoice(mode: ComicMode.stream),
        );
        await carryPlaceToLibrary(
          place: place(),
          positions: positions,
          path: 'Comics/Saga.cbz',
          keepTheLibrarys: true,
        );
        expect(await positions.read('Comics/Saga.cbz'), here);
        expect(
          await positions.comicChoice('Comics/Saga.cbz'),
          const ComicChoice(mode: ComicMode.stream),
        );
      },
    );

    test('with nothing kept carries nothing', () async {
      await carryPlaceToLibrary(
        place: place(),
        positions: positions,
        path: 'Comics/Saga.cbz',
        keepTheLibrarys: true,
      );
      expect(positions.read('Comics/Saga.cbz'), completion(isNull));
    });
  });

  group('a comic downloaded into the library', () {
    late CatalogService catalogs;
    late LibraryBooks books;
    late FakeOpdsServer server;
    const catalog = Catalog(id: 'c1', name: 'comics', url: 'http://x/opds');
    late OpdsEntry entry;

    setUp(() async {
      final repo = LibraryConfigRepo(library.path);
      catalogs = CatalogService(
        libraryPath: library.path,
        config: repo,
        secrets: FakeCatalogSecretStore(),
      );
      books = LibraryBooks(
        root: library.path,
        config: repo,
        catalogs: catalogs,
        wrote: (_, _) async {},
        places: device,
      );
      server = await FakeOpdsServer.start((r) {
        r.response.headers.contentType = ContentType.parse('application/zip');
        r.response.add(List.filled(600, 3));
      });
      entry = OpdsEntry(
        id: 'urn:comic:1',
        title: 'Saga',
        kind: OpdsEntryKind.acquisition,
        authors: const ['Brian K. Vaughan'],
        pageStream: OpdsPageTemplate(
          template: '/p/{pageNumber}',
          base: server.url('/opds'),
          count: 10,
        ),
      );
    });

    tearDown(() async {
      books.dispose();
      catalogs.close();
      await server.close();
    });

    Future<String> download({OpdsEntry? of}) async {
      final done = books.download(
        catalog: Catalog(
          id: catalog.id,
          name: catalog.name,
          url: server.url('/opds').toString(),
        ),
        entry: of ?? entry,
        acquisition: sampleAcquisition(
          server.url('/get/saga.cbz'),
          format: OpdsFormat.cbz,
          type: 'application/zip',
        ),
        defaultFolder: 'Libri',
        unknownAuthor: 'x',
      );
      final book = await done.result.timeout(_ceiling);
      await books.seen.timeout(_ceiling);
      return book.path;
    }

    test(
      'brings the place and the choice it had with it, the reader closed',
      () async {
        final key = onlineComicKey('c1', entry.id);
        await device.write(key, here);
        await device.setComicChoice(key, mangaChoice);
        final path = await download();
        expect(await positions.read(path), here);
        expect(await positions.comicChoice(path), mangaChoice);
      },
    );

    test('and, with the reader open, goes on being written to both', () async {
      final key = onlineComicKey('c1', entry.id);
      await device.write(key, here);
      final path = await download();
      final places = OnlineComicPlaces(
        device: device,
        key: key,
        positions: positions,
        inLibrary: () => path,
      );
      await places.write(key, const PdfLocation(page: 30));
      expect(await positions.read(path), const PdfLocation(page: 30));
      expect(await device.read(key), const PdfLocation(page: 30));
    });

    test('keeps the place the library already had for it', () async {
      final key = onlineComicKey('c1', entry.id);
      await device.write(key, here);
      // The file is where the download will put it, read on another device.
      await positions.write(
        'Libri/Brian K. Vaughan/Saga.cbz',
        const PdfLocation(page: 55),
      );
      final path = await download();
      expect(await positions.read(path), const PdfLocation(page: 55));
    });

    test('is not given a place when it was never read online', () async {
      final path = await download();
      expect(await positions.read(path), isNull);
    });

    test('a book that was no stream carries nothing, though a place is '
        'kept under its key', () async {
      final plain = sampleEntry(id: 'urn:comic:1', title: 'Saga');
      await device.write(onlineComicKey('c1', plain.id), here);
      final path = await download(of: plain);
      expect(await positions.read(path), isNull);
    });
  });
}
