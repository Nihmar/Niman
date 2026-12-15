// The pictures of the Shelf's covers (#1522): which picture a book offers
// as its cover, how it is decoded within bounds, scaled and kept as a JPEG.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/comic_cover.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_decode.dart';
import 'package:niman/src/shelf/covers/cover_encode.dart';
import 'package:niman/src/shelf/covers/cover_geometry.dart';
import 'package:niman/src/shelf/covers/cover_maker.dart';
import 'package:niman/src/shelf/covers/cover_pixels.dart';
import 'package:niman/src/shelf/covers/cover_read.dart';
import 'package:niman/src/shelf/covers/epub_cover.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';
import '../fakes/cover_pictures.dart';
import '../fakes/epub_builder.dart';

Future<Uint8List?> _fails(String path) =>
    throw FileSystemException('busy', path);

Future<Uint8List?> _notABook(String path) => throw const FormatException('x');

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_cover_'));
  tearDown(() => dir.deleteSync(recursive: true));
  String at(String name) => p.join(dir.path, name);

  group('size', () {
    test('a picture is scaled to fit, the aspect kept', () {
      expect(coverSizeFor(960, 1440), (width: 320, height: 480));
    });

    test('a small picture is not scaled up, unless asked', () {
      expect(coverSizeFor(100, 150), (width: 100, height: 150));
      expect(coverSizeFor(100, 150, upscale: true), (width: 320, height: 480));
    });

    test('a wide picture is bounded in width too', () {
      expect(coverSizeFor(3200, 300), (width: 640, height: 60));
    });

    test('a very tall picture keeps a pixel of width', () {
      expect(coverSizeFor(1, 20000), (width: 1, height: 480));
    });

    test('a picture that declares too much is refused', () {
      expect(coverDeclaredSizeOk((width: 30000, height: 30000)), isFalse);
      expect(coverDeclaredSizeOk((width: 40000, height: 10)), isFalse);
      expect(coverDeclaredSizeOk((width: 6000, height: 8000)), isTrue);
    });
  });

  group('decoding', () {
    test('a picture comes at the size it is kept at, not its own', () async {
      final pixels = (await decodeCoverPicture(solidPng(960, 1440)))!;
      expect((pixels.width, pixels.height), (320, 480));
      expect(pixels.data, hasLength(320 * 480 * 4));
    });

    test('a small picture is not scaled up', () async {
      final pixels = (await decodeCoverPicture(solidJpeg(60, 90)))!;
      expect((pixels.width, pixels.height), (60, 90));
    });

    test('a picture that declares gigabytes is refused unread', () async {
      expect(pictureSizeOf(hostilePng(30000, 30000)), isNotNull);
      expect(await decodeCoverPicture(hostilePng(30000, 30000)), isNull);
    });

    test('bytes that are no picture are none', () async {
      expect(await decodeCoverPicture(Uint8List(100)), isNull);
      final cut = solidPng(100, 100).sublist(0, 60);
      expect(await decodeCoverPicture(Uint8List.fromList(cut)), isNull);
    });
  });

  group('encoding', () {
    test('a transparent picture is laid on white', () async {
      final pixels = (await decodeCoverPicture(
        solidPng(40, 60, red: 0, green: 0, blue: 0, alpha: 0),
      ))!;
      final jpeg = await encodeCoverJpeg(pixels);
      final (r, g, b) = jpegPixel(jpeg, 20, 30);
      expect([r, g, b], everyElement(greaterThan(250)));
    });

    test('a half transparent one is half way to white', () async {
      final pixels = (await decodeCoverPicture(
        solidPng(40, 60, red: 255, green: 0, blue: 0, alpha: 128),
      ))!;
      final (r, g, b) = jpegPixel(await encodeCoverJpeg(pixels), 20, 30);
      expect(r, greaterThan(245));
      expect(g, closeTo(127, 6));
      expect(b, closeTo(127, 6));
    });

    test("pdfium's pixels are blue first", () {
      final bgra = CoverPixels(
        data: Uint8List.fromList([255, 0, 0, 255]),
        width: 1,
        height: 1,
        bgra: true,
      );
      final (r, g, b) = jpegPixel(encodeCoverJpegHere(bgra), 0, 0);
      expect(b, greaterThan(200));
      expect(r, lessThan(60));
      expect(g, lessThan(60));
    });
  });

  group('an EPUB', () {
    File book(
      String name, {
      String metadata = '',
      String body = '<p>Hello</p>',
      Map<String, List<int>> files = const {},
    }) => writeTestEpub(
      at(name),
      chapters: [(path: 'ch1.xhtml', body: body)],
      metadata: metadata,
      files: files,
    );

    test('gives the cover its package names', () async {
      final epub = book(
        'a.epub',
        metadata: '<meta name="cover" content="f0"/>',
        files: {'OEBPS/images/cover.png': solidPng(30, 45)},
      );
      final bytes = await epubCoverPicture(epub.path);
      expect(pictureSizeOf(bytes!), (width: 30, height: 45));
    });

    test('falls back on the first picture of the first page', () async {
      final epub = book(
        'b.epub',
        body: '<p><img src="pics/one.png" alt=""/></p>',
        files: {
          'OEBPS/pics/one.png': solidPng(20, 30),
          'OEBPS/pics/two.png': solidPng(21, 31),
        },
      );
      final bytes = await epubCoverPicture(epub.path);
      expect(pictureSizeOf(bytes!), (width: 20, height: 30));
    });

    test('falls back when the cover item is no picture', () async {
      final epub = book(
        'c.epub',
        metadata: '<meta name="cover" content="f0"/>',
        body: '<p><img src="x.png"/></p>',
        files: {
          'OEBPS/cover.svg': '<svg/>'.codeUnits,
          'OEBPS/x.png': solidPng(12, 18),
        },
      );
      final bytes = await epubCoverPicture(epub.path);
      expect(pictureSizeOf(bytes!), (width: 12, height: 18));
    });

    test('has none when its first page is not small', () async {
      final epub = book(
        'd.epub',
        body: '<p>${'word ' * 60000}</p><img src="x.png"/>',
        files: {'OEBPS/x.png': solidPng(12, 18)},
      );
      expect(await epubCoverPicture(epub.path), isNull);
    });

    test('has none without a picture', () async {
      expect(await epubCoverPicture(book('e.epub').path), isNull);
    });

    test('refuses a cover that declares gigabytes', () async {
      final epub = book(
        'f.epub',
        metadata: '<meta name="cover" content="f0"/>',
        files: {'OEBPS/cover.png': hostilePng(30000, 30000)},
      );
      expect(await epubCoverPicture(epub.path), isNull);
    });

    test('a file that is no zip has none', () async {
      final file = File(at('g.epub'))..writeAsBytesSync([1, 2, 3, 4]);
      expect(await epubCoverPicture(file.path), isNull);
    });
  });

  group('a comic', () {
    test('gives the page marked as the front cover', () async {
      final comic = writeTestComic(at('a.cbz'), {
        'ComicInfo.xml': testComicInfo(
          '<Pages><Page Image="1" Type="FrontCover"/></Pages>',
        ),
        '001.png': solidPng(10, 15),
        '002.png': solidPng(11, 16),
        '003.png': solidPng(12, 17),
      });
      final bytes = await comicCoverPicture(comic.path);
      expect(pictureSizeOf(bytes!), (width: 11, height: 16));
    });

    test('gives the first page otherwise', () async {
      final comic = writeTestComic(at('b.cbz'), {
        '002.png': solidPng(11, 16),
        '001.png': solidPng(10, 15),
      });
      final bytes = await comicCoverPicture(comic.path);
      expect(pictureSizeOf(bytes!), (width: 10, height: 15));
    });

    test('has none when its page declares gigabytes', () async {
      final comic = writeTestComic(at('c.cbz'), {
        '001.png': hostilePng(30000, 30000),
      });
      expect(await comicCoverPicture(comic.path), isNull);
    });

    test('has none when it holds no page', () async {
      final comic = writeTestComic(at('d.cbz'), {'notes.txt': 'hello'});
      expect(await comicCoverPicture(comic.path), isNull);
    });
  });

  group('reading on an isolate', () {
    test('a file that cannot be read is a failure that may pass', () async {
      final read = await readCoverPicture(at('x'), _fails, CoverAbort());
      expect(read, (bytes: null, failed: true));
    });

    test('a file that is no book is none', () async {
      final read = await readCoverPicture(at('x'), _notABook, CoverAbort());
      expect(read, (bytes: null, failed: false));
    });

    test('a word raised before it begins spares the file', () async {
      final abort = CoverAbort()..raise();
      expect(await readCoverPicture(at('x'), _fails, abort), isNull);
    });

    test('the file is closed when it answers', () async {
      final comic = writeTestComic(at('a.cbz'), {'1.png': solidPng(9, 12)});
      final read = await readCoverPicture(
        comic.path,
        comicCoverPicture,
        CoverAbort(),
      );
      expect(read!.bytes, isNotNull);
      // Windows refuses to delete a file that is still open.
      comic.deleteSync();
    });
  });

  group('the cover of a book', () {
    CoverTask task(String path, BookKind kind) =>
        CoverTask(path: path, kind: kind, abort: CoverAbort());

    test('an EPUB comes as a JPEG at the kept size', () async {
      final epub = writeTestEpub(
        at('a.epub'),
        chapters: [(path: 'ch1.xhtml', body: '<p>x</p>')],
        metadata: '<meta name="cover" content="f0"/>',
        files: {'OEBPS/cover.png': solidPng(960, 1440)},
      );
      final outcome = await makeCover(task(epub.path, BookKind.epub));
      expect(jpegSize(outcome.bytes!), (320, 480));
    });

    test('a comic comes as a JPEG', () async {
      final comic = writeTestComic(at('a.cbz'), {'1.png': solidPng(90, 120)});
      final outcome = await makeCover(task(comic.path, BookKind.comic));
      expect(jpegSize(outcome.bytes!), (90, 120));
    });

    test('a book with no cover is none, and not a failure', () async {
      final epub = writeTestEpub(
        at('b.epub'),
        chapters: [(path: 'ch1.xhtml', body: '<p>x</p>')],
      );
      final outcome = await makeCover(task(epub.path, BookKind.epub));
      expect(outcome.isNone, isTrue);
    });

    test('a damaged file is none', () async {
      final file = File(at('c.cbz'))..writeAsBytesSync([9, 9, 9, 9, 9, 9]);
      expect((await makeCover(task(file.path, BookKind.comic))).isNone, isTrue);
    });

    test('a file that is not there is a failure that may pass', () async {
      final outcome = await makeCover(task(at('gone.epub'), BookKind.epub));
      expect(outcome.didFail, isTrue);
    });

    test('a stop is a failure, not none', () async {
      final abort = CoverAbort()..raise();
      final comic = writeTestComic(at('d.cbz'), {'1.png': solidPng(9, 12)});
      final outcome = await makeCover(
        CoverTask(path: comic.path, kind: BookKind.comic, abort: abort),
      );
      expect(outcome.didFail, isTrue);
    });
  });
}
