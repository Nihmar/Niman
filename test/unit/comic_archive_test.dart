// A comic's archive: its pages found, sorted and bounded, its ComicInfo.xml,
// the archives it refuses, and which of them are costly to read from.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_archive.dart';
import 'package:niman/src/comic/comic_costly.dart';
import 'package:niman/src/comic/comic_manga.dart';
import 'package:niman/src/comic/comic_refused.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';

String _fixture(String name) => p.join('test', 'fixtures', 'comic', name);

Future<Uint8List> _head(String path) async =>
    Uint8List.sublistView(await File(path).readAsBytes(), 0, 64);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_comic_'));
  tearDown(() => dir.deleteSync(recursive: true));

  String path(String name) => p.join(dir.path, name);

  Future<ComicRefusal> refusalOf(String file) async {
    try {
      await (await ComicArchive.open(file)).close();
    } on ComicRefused catch (error) {
      return error.reason;
    }
    fail('the comic was not refused');
  }

  group('the pages of a zip', () {
    test('are the pictures, in natural order of their paths', () async {
      final file = writeTestComic(path('a.cbz'), {
        'ch10/p1.png': testPng(10, 10),
        'ch2/p10.png': testPng(11, 10),
        'ch2/p2.png': testPng(12, 10),
        'ch2/p1.JPG': testJpeg(13, 10),
      });
      final comic = await ComicArchive.open(file.path);
      expect(
        [for (final page in comic.pages) page.name],
        ['ch2/p1.JPG', 'ch2/p2.png', 'ch2/p10.png', 'ch10/p1.png'],
      );
      expect(comic.costly, isFalse);
      expect(comic.info, isNull);
      await comic.close();
    });

    test('skip what is not a picture the app decodes', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p1.png': testPng(4, 4),
        'p2.jpeg': testJpeg(4, 4),
        'p3.gif': testGif(4, 4),
        'p4.webp': testWebp(4, 4),
        'p5.bmp': testBmp(4, 4),
        'notes.txt': 'text',
        'p6.tiff': [1, 2, 3],
        'p7.avif': [1, 2, 3],
        'Thumbs.db': [1, 2, 3],
      });
      final comic = await ComicArchive.open(file.path);
      expect(comic.pages, hasLength(5));
      await comic.close();
    });

    test('skip directories, __MACOSX and anything hidden', () async {
      final file = writeTestComic(
        path('a.cbz'),
        {
          'dir/p1.png': testPng(4, 4),
          '__MACOSX/dir/._p1.png': testPng(4, 4),
          '__MACOSX/p9.png': testPng(4, 4),
          'dir/._p2.png': testPng(4, 4),
          '.hidden/p3.png': testPng(4, 4),
          'dir/.p4.png': testPng(4, 4),
          'dir.png/readme.txt': 'a folder named like a picture',
        },
        directories: ['dir/', 'dir.png/'],
      );
      final comic = await ComicArchive.open(file.path);
      expect([for (final page in comic.pages) page.name], ['dir/p1.png']);
      await comic.close();
    });

    test('declare their size and their checksum', () async {
      final png = testPng(30, 40);
      final file = writeTestComic(path('a.cbz'), {'p1.png': png});
      final comic = await ComicArchive.open(file.path);
      expect(comic.pages.single.size, png.length);
      expect(comic.pages.single.crc32, isNotNull);
      await comic.close();
    });

    test('are read whole, or by their head', () async {
      final png = testPng(30, 400);
      final file = writeTestComic(path('a.cbz'), {'p1.png': png});
      final comic = await ComicArchive.open(file.path);
      expect(await comic.pageBytes(0), png);
      expect(await comic.pageHead(0, 24), png.sublist(0, 24));
      expect(await comic.pageHead(0, png.length * 2), png);
      await comic.close();
    });

    test('are read out of order, a head between two whole ones', () async {
      final pages = [for (var i = 0; i < 6; i++) testPng(10 + i, 20)];
      final file = writeTestComic(path('a.cbz'), {
        for (var i = 0; i < 6; i++) 'p$i.png': pages[i],
      });
      final comic = await ComicArchive.open(file.path);
      expect(await comic.pageBytes(4), pages[4]);
      expect(await comic.pageHead(1, 24), pages[1].sublist(0, 24));
      expect(await comic.pageBytes(0), pages[0]);
      expect(await comic.pageBytes(5), pages[5]);
      await comic.close();
    });

    test('are listed in the order the archive stores them too', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p10.png': testPng(4, 4),
        'p2.png': testPng(5, 4),
        'p1.png': testPng(6, 4),
      });
      final comic = await ComicArchive.open(file.path);
      // Reading order p1, p2, p10; stored p10, p2, p1.
      expect(comic.storageOrder, [2, 1, 0]);
      await comic.close();
    });
  });

  group('a tar', () {
    test('reads like a zip', () async {
      final png = testPng(9, 9);
      final file = writeTestComic(path('a.cbt'), {
        'b/p2.png': testPng(9, 8),
        'b/p10.png': png,
      }, tar: true);
      final comic = await ComicArchive.open(file.path);
      expect(
        [for (final page in comic.pages) page.name],
        ['b/p2.png', 'b/p10.png'],
      );
      expect(await comic.pageBytes(1), png);
      expect(comic.costly, isFalse);
      await comic.close();
    });
  });

  group('ComicInfo.xml', () {
    test('is read, and is no page', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p1.png': testPng(4, 4),
        'ComicInfo.xml': testComicInfo(
          '<Series>S</Series><Manga>Yes</Manga>'
          '<Pages><Page Image="0" DoublePage="True"/></Pages>',
        ),
      });
      final comic = await ComicArchive.open(file.path);
      expect(comic.pages, hasLength(1));
      expect(comic.info?.series, 'S');
      expect(comic.info?.manga, ComicManga.yes);
      expect(comic.info?.doublePages, {0});
      await comic.close();
    });

    test('the shallowest one wins, whatever the case of its name', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p1.png': testPng(4, 4),
        'deep/deeper/ComicInfo.xml': testComicInfo('<Series>deep</Series>'),
        'sub/comicinfo.XML': testComicInfo('<Series>sub</Series>'),
      });
      final comic = await ComicArchive.open(file.path);
      expect(comic.info?.series, 'sub');
      await comic.close();
    });

    test('one that is damaged leaves the comic readable', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p1.png': testPng(4, 4),
        'ComicInfo.xml': '<ComicInfo><Title>cut',
      });
      final comic = await ComicArchive.open(file.path);
      expect(comic.info, isNull);
      expect(comic.pages, hasLength(1));
      await comic.close();
    });

    test('one in a UTF-8 file with a byte order mark is read', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p1.png': testPng(4, 4),
        'ComicInfo.xml': '\uFEFF${testComicInfo('<Title>Caf\u00e9</Title>')}',
      });
      final comic = await ComicArchive.open(file.path);
      expect(comic.info?.title, 'Caf\u00e9');
      await comic.close();
    });
  });

  group('the archives refused', () {
    test('a file that is not an archive', () async {
      final file = File(path('a.cbz'))
        ..writeAsBytesSync(List.generate(500, (i) => i % 251));
      expect(await refusalOf(file.path), ComicRefusal.notAComic);
    });

    test('an empty file', () async {
      final file = File(path('a.cbz'))..writeAsBytesSync(const []);
      expect(await refusalOf(file.path), ComicRefusal.notAComic);
    });

    test('an archive without a picture', () async {
      final file = writeTestComic(path('a.cbz'), {'readme.txt': 'hello'});
      expect(await refusalOf(file.path), ComicRefusal.noPages);
    });

    test('an archive whose pictures are all hidden', () async {
      final file = writeTestComic(path('a.cbz'), {
        '__MACOSX/p1.png': testPng(4, 4),
      });
      expect(await refusalOf(file.path), ComicRefusal.noPages);
    });

    test('an archive whose pages are encrypted', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p1.png': testPng(4, 4),
        'p2.png': testPng(5, 5),
      }, password: 'secret');
      expect(await refusalOf(file.path), ComicRefusal.protected);
    });

    test('an archive with more pages than a comic can have', () async {
      final file = writeTestComic(path('a.cbz'), {
        for (var i = 0; i <= comicMaxPages; i++)
          'p${i.toString().padLeft(5, '0')}.png': const [1],
      });
      expect(await refusalOf(file.path), ComicRefusal.tooLarge);
    });

    test('an archive with the most pages a comic can have is read', () async {
      final file = writeTestComic(path('a.cbz'), {
        for (var i = 0; i < comicMaxPages; i++)
          'p${i.toString().padLeft(5, '0')}.png': const [1],
      });
      final comic = await ComicArchive.open(file.path);
      expect(comic.pages, hasLength(comicMaxPages));
      expect(comic.pages.last.name, 'p19999.png');
      await comic.close();
    });

    test('a page that unpacks to more than a page can', () async {
      final file = writeTestComic(path('a.cbz'), {
        'p1.png': Uint8List(comicMaxPageBytes + 1),
      });
      expect(await refusalOf(file.path), ComicRefusal.tooLarge);
    });

    test('a file that is not there is not refused, it is not found', () {
      expect(
        ComicArchive.open(path('absent.cbz')),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('says what it was in the log', () async {
      try {
        await ComicArchive.open(
          writeTestComic(path('a.cbz'), {'x.txt': 'x'}).path,
        );
        fail('not refused');
      } on ComicRefused catch (error) {
        expect(error.detail, isNotEmpty);
        expect(error.toString(), contains('noPages'));
      }
    });
  });

  group('the archives of the other formats', () {
    test(
      'a RAR packed file by file: pages, ComicInfo.xml, not costly',
      () async {
        final comic = await ComicArchive.open(_fixture('synthetic_comic.cbr'));
        expect(
          [for (final page in comic.pages) page.name],
          ['comic/page001.png', 'comic/page002.png', 'comic/page003.png'],
        );
        expect(comic.info?.series, 'Synthetic');
        expect(comic.costly, isFalse);
        final bytes = await comic.pageBytes(1);
        expect(bytes, hasLength(1032));
        expect(bytes.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 13, 10, 26, 10]);
        expect(await comic.pageHead(1, 16), bytes.sublist(0, 16));
        await comic.close();
      },
    );

    test('a 7z is costly, and gives its pages', () async {
      final comic = await ComicArchive.open(_fixture('real_pages.cb7'));
      expect(comic.costly, isTrue);
      expect(
        [for (final page in comic.pages) page.name],
        ['comic/p01.png', 'comic/p02.png', 'comic/p03.png'],
      );
      expect(await comic.pageBytes(2), testPng(6, 9));
      expect(comic.info?.manga, ComicManga.yesAndRightToLeft);
      expect(comic.info?.frontCovers, {0});
      await comic.close();
    });

    test('a 7z of the other fixtures too', () async {
      final comic = await ComicArchive.open(_fixture('synthetic_comic.cb7'));
      expect(comic.costly, isTrue);
      expect(comic.pages, hasLength(3));
      await comic.close();
    });

    test('a solid RAR holding no picture is refused as empty', () async {
      expect(await refusalOf(_fixture('best_solid.rar')), ComicRefusal.noPages);
      expect(await refusalOf(_fixture('solid_rar4.rar')), ComicRefusal.noPages);
    });

    test('a zip named .cbr opens as a zip', () async {
      final file = writeTestComic(path('a.cbr'), {'p1.png': testPng(4, 4)});
      final comic = await ComicArchive.open(file.path);
      expect(comic.costly, isFalse);
      expect(comic.pages, hasLength(1));
      await comic.close();
    });
  });

  group('which RAR archives are solid', () {
    test('RAR 5, from the archive flags of its main header', () async {
      expect(rarIsSolid(await _head(_fixture('best_solid.rar'))), isTrue);
      expect(rarIsSolid(await _head(_fixture('synthetic_comic.cbr'))), isFalse);
    });

    test('RAR 4, from the flags of its main header', () async {
      expect(rarIsSolid(await _head(_fixture('solid_rar4.rar'))), isTrue);
      final flat = await _head(_fixture('solid_rar4.rar'));
      flat[10] = 0;
      expect(rarIsSolid(flat), isFalse);
    });

    test('is not known for what it cannot read', () {
      expect(rarIsSolid(Uint8List(0)), isNull);
      expect(
        rarIsSolid(Uint8List.fromList('PK\x03\x04 not rar'.codeUnits)),
        isNull,
      );
      expect(
        rarIsSolid(
          Uint8List.fromList([0x52, 0x61, 0x72, 0x21, 0x1A, 0x07, 1, 0]),
        ),
        isNull,
      );
      expect(
        rarIsSolid(
          Uint8List.fromList([0x52, 0x61, 0x72, 0x21, 0x1A, 0x07, 0, 1, 2]),
        ),
        isNull,
      );
    });
  });
}
