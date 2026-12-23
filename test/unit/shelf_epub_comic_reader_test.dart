// What an EPUB and a comic say about themselves, as the Shelf reads them
// (#1522): from the container and the description alone, on an isolate.
// The XML is written in pieces.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/book_descriptions.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_fingerprint.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/book_read_failure.dart';
import 'package:niman/src/shelf/comic_book_details.dart';
import 'package:niman/src/shelf/comic_book_reader.dart';
import 'package:niman/src/shelf/epub_book_reader.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';
import '../fakes/epub_builder.dart';

const String _encryption =
    '<encryption xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
    '<EncryptedData><CipherData><CipherReference URI="OEBPS/c1.xhtml"/>'
    '</CipherData></EncryptedData></encryption>';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('niman_shelf_read_'));
  tearDown(() => dir.deleteSync(recursive: true));

  String path(String name) => p.join(dir.path, name);

  const chapter = (path: 'c1.xhtml', body: '<p>Call me Ishmael.</p>');

  group('what a book is about', () {
    Future<String?> about(String name, BookKind kind) =>
        BookDescriptions(root: dir.path)
            .of(ShelfBook(id: 1, path: name, kind: kind));

    test('is read off an EPUB, as text', () async {
      writeTestEpub(
        path('a.epub'),
        chapters: [chapter],
        metadata:
            '<dc:description>&lt;p&gt;One&lt;/p&gt;&lt;p&gt;Two&lt;/p&gt;'
            '</dc:description>',
      );
      expect(await about('a.epub', BookKind.epub), 'One\n\nTwo');
      writeTestEpub(path('b.epub'), chapters: [chapter]);
      expect(await about('b.epub', BookKind.epub), isNull);
    });

    test('is the summary of a comic', () async {
      writeTestComic(path('a.cbz'), {
        'ComicInfo.xml': testComicInfo('<Summary>Two pilots.</Summary>'),
        'p1.png': testPng(8, 8),
      });
      expect(await about('a.cbz', BookKind.comic), 'Two pilots.');
    });

    test('is nothing for a book that does not read, or a PDF', () async {
      File(path('x.epub')).writeAsStringSync('no book');
      expect(await about('x.epub', BookKind.epub), isNull);
      expect(await about('gone.epub', BookKind.epub), isNull);
      expect(await about('a.pdf', BookKind.pdf), isNull);
    });
  });

  group('an EPUB', () {
    test('gives what its package says, and its fingerprint', () async {
      final file = writeTestEpub(
        path('a.epub'),
        chapters: [chapter],
        title: 'La coscienza di Zeno',
        metadata:
            '<dc:creator id="a" xmlns:opf="http://www.idpf.org/2007/opf" '
            'opf:file-as="Svevo, Italo">Italo Svevo</dc:creator>'
            '<dc:creator opf:role="ill" xmlns:opf="http://www.idpf.org/2007/opf">'
            'Pictures</dc:creator>'
            '<dc:language>it</dc:language>'
            '<dc:publisher>Cappelli</dc:publisher>'
            '<dc:date>1923-05-01</dc:date>'
            '<dc:identifier opf:scheme="ISBN" '
            'xmlns:opf="http://www.idpf.org/2007/opf">978-88-04-12345-6'
            '</dc:identifier>'
            '<meta property="belongs-to-collection" id="s">Opere</meta>'
            '<meta refines="#s" property="group-position">2</meta>',
      );
      final details = await readEpubDetails(file.path);
      expect(details.title, 'La coscienza di Zeno');
      expect(details.authors.map((a) => '${a.name}|${a.fileAs}'), [
        'Italo Svevo|Svevo, Italo',
      ]);
      expect(details.language, 'it');
      expect((details.year, details.publisher), (1923, 'Cappelli'));
      expect(details.identifier, '9788804123456');
      expect(details.series, 'Opere');
      expect(details.seriesIndex, '2');
      expect(details.fingerprint, await bookFingerprint(file.path));
    });

    test('counts the chapters its zip holds, in the spine', () async {
      final file = writeTestEpub(
        path('a.epub'),
        chapters: [
          chapter,
          (path: 'text/c 2.xhtml', body: '<p>Two</p>'),
          (path: 'gone.xhtml', body: '<p>Three</p>'),
        ],
        hrefs: {'text/c 2.xhtml': 'text/c%202.xhtml'},
        omit: {'gone.xhtml'},
      );
      expect((await readEpubDetails(file.path)).chapters, 2);
    });

    test('is read though its text is encrypted', () async {
      final file = writeTestEpub(
        path('drm.epub'),
        chapters: [chapter],
        title: 'Protected',
        files: {'META-INF/encryption.xml': _encryption.codeUnits},
      );
      expect((await readEpubDetails(file.path)).title, 'Protected');
    });

    test('that is no zip is unreadable for good', () async {
      final file = File(path('b.epub'))..writeAsStringSync('not a zip at all');
      await expectLater(
        readEpubDetails(file.path),
        throwsA(isA<BookUnreadable>()),
      );
    });

    test('that is a zip of something else is unreadable for good', () async {
      final file = writeTestComic(path('c.epub'), {'p1.png': testPng(2, 2)});
      await expectLater(
        readEpubDetails(file.path),
        throwsA(isA<BookUnreadable>()),
      );
    });

    test('that is not there is busy, for later', () async {
      await expectLater(
        readEpubDetails(path('gone.epub')),
        throwsA(isA<BookBusy>()),
      );
    });
  });

  group('a comic', () {
    Future<void> reads(
      String info,
      void Function(BookDetails details) check,
    ) async {
      final file = writeTestComic(path('a.cbz'), {
        'ComicInfo.xml': testComicInfo(info),
        'p1.png': testPng(8, 8),
      });
      final details = await readComicDetails(file.path);
      check(details);
      expect(details.fingerprint, await bookFingerprint(file.path));
    }

    test('gives its title, its writers, its series and its language', () async {
      await reads(
        '<Title>Chapter One</Title><Series>Saga</Series><Number>12</Number>'
        '<Writer>Brian K. Vaughan, Fiona Staples</Writer>'
        '<LanguageISO>en</LanguageISO>'
        '<Year>2012</Year><Publisher>Image</Publisher>',
        (details) {
          expect(details.title, 'Chapter One');
          expect(details.authors.map((a) => a.name), [
            'Brian K. Vaughan',
            'Fiona Staples',
          ]);
          expect(details.series, 'Saga');
          expect(details.seriesIndex, '12');
          expect(details.language, 'en');
          expect((details.year, details.publisher), (2012, 'Image'));
        },
      );
    });

    test('is titled by its series and number when it has no title', () async {
      await reads('<Series>Saga</Series><Number>12.5</Number>', (details) {
        expect(details.title, 'Saga 12.5');
        expect(details.seriesIndex, '12.5');
      });
      await reads('<Series>Saga</Series>', (details) {
        expect(details.title, 'Saga');
        expect(details.seriesIndex, isNull);
      });
    });

    test('with a number and no series has neither title nor series', () async {
      await reads('<Number>3</Number>', (details) {
        expect(details.title, isNull);
        expect(details.series, isNull);
        expect(details.seriesIndex, isNull);
      });
    });

    test('with no description has nothing but its fingerprint', () async {
      final file = writeTestComic(path('b.cbz'), {'p1.png': testPng(8, 8)});
      final details = await readComicDetails(file.path);
      expect(details.title, isNull);
      expect(details.authors, isEmpty);
      expect(details.fingerprint, await bookFingerprint(file.path));
    });

    test('is read from a 7z and a RAR as from a zip', () async {
      for (final name in ['synthetic_comic.cb7', 'synthetic_comic.cbr']) {
        final details = await readComicDetails(
          p.join('test', 'fixtures', 'comic', name),
        );
        expect(details.fingerprint, isNotNull, reason: name);
      }
    });

    test('that is no archive is unreadable for good', () async {
      final file = File(path('c.cbz'))..writeAsStringSync('nothing');
      await expectLater(
        readComicDetails(file.path),
        throwsA(isA<BookUnreadable>()),
      );
    });

    test('that is not there is busy, for later', () async {
      await expectLater(
        readComicDetails(path('gone.cbz')),
        throwsA(isA<BookBusy>()),
      );
    });
  });

  group('the details of a ComicInfo', () {
    test('of none are none', () {
      final details = comicBookDetails(null, fingerprint: 'f');
      expect(details.title, isNull);
      expect(details.fingerprint, 'f');
    });
  });
}
