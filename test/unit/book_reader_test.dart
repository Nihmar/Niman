// Reading a file of the shelf into parts (#1510): a PDF page by page through
// pdfium itself, an EPUB by chapter, and what each says when it cannot be read.
//
// The PDF cases run real pdfium; where it cannot be loaded (a host with no
// way to fetch it) they skip with the reason printed.
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_archive.dart' show EpubRefusal, EpubRefused;
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_document_cache.dart';
import 'package:niman/src/search/books/book_hyphens.dart';
import 'package:niman/src/search/books/book_reader.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/books/epub_parts.dart';
import 'package:niman/src/search/books/pdf_parts.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart' show PdfException, PdfPasswordException;

import '../fakes/epub_builder.dart';
import '../support/tiny_pdf.dart';

BookJob _job(File file, String rel) {
  final stat = file.statSync();
  return (
    id: 1,
    path: rel,
    size: stat.size,
    modified: stat.modified.millisecondsSinceEpoch ~/ 1000,
  );
}

void main() {
  late Directory dir;
  late Directory cache;
  String? pdfium;
  late BookReader reader;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_reader_');
    cache = Directory(p.join(dir.path, 'cache'))..createSync();
    try {
      await startPdfiumForTests(
        Directory(p.join(dir.path, 'pdfium'))..createSync(),
      );
    } on Object catch (e) {
      pdfium = '$e';
      // The reason is the only trace the skip leaves.
      // ignore: avoid_print
      print('pdfium cannot be loaded here, the PDF cases skip: $e');
    }
    reader = BookReader(
      root: dir.path,
      cacheDir: () async => cache.path,
      startPdfium: () async {},
      chunkPages: 2,
    );
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  File pdf(String name, List<List<String>> pages) =>
      File(p.join(dir.path, name))..writeAsBytesSync(tinyPdf(pages));

  group('a PDF', () {
    test('has a part for each page with text, its words joined across a '
        'line', () async {
      final file = pdf('a.pdf', [
        ['Il primo esem-', 'pio di testo.'],
        <String>[],
        ['Terza pagina.', 'Nord-', 'Est'],
        ['Quarta', 'pagina'],
        ['Quinta'],
      ]);
      final read = await reader.read(_job(file, 'a.pdf'), const {});
      expect(read.parts.map((r) => r.place), [
        'page=1',
        'page=3',
        'page=4',
        'page=5',
      ]);
      expect(read.parts.map((r) => r.label), ['1', '3', '4', '5']);
      expect(read.parts.first.body, contains('esempio'));
      expect(read.parts.first.body, isNot(contains('esem ')));
      // pdfium itself marks a hyphen that ends a line, whatever follows it,
      // and the mark goes with the cut.
      expect(read.parts[1].body, contains('Nord'));
      expect(read.parts[1].body, isNot(contains('\u0002')));
    }, skip: pdfium);

    test('the excerpt is read through the same cleaning', () async {
      final file = pdf('b.pdf', [
        ['un esem-', 'pio'],
      ]);
      final texts = await PdfTexts.open(file.path, start: () async {});
      addTearDown(texts.close);
      final text = await texts.pageText(1);
      expect(text, contains('esempio'));
      expect(text, joinHyphenated(text));
    }, skip: pdfium);

    test('stemmed in the library languages', () async {
      final file = pdf('c.pdf', [
        ['Le case del paese sono vecchie'],
      ]);
      final read = await reader.read(_job(file, 'c.pdf'), {
        StemLanguage.italian,
      });
      expect(read.parts.single.stems, contains('cas'));
      expect(read.signature, 'it');
    }, skip: pdfium);

    test('without a page of text it has no part', () async {
      final file = pdf('scan.pdf', [<String>[], <String>[]]);
      final read = await reader.read(_job(file, 'scan.pdf'), const {});
      expect(read.parts, isEmpty);
    }, skip: pdfium);

    test('one that is not a PDF is unreadable', () async {
      final file = File(p.join(dir.path, 'bad.pdf'))
        ..writeAsStringSync('this is not a pdf at all');
      await expectLater(
        reader.read(_job(file, 'bad.pdf'), const {}),
        throwsA(isA<BookUnreadable>()),
      );
    }, skip: pdfium);

    test(
      'stopped between two pages it is busy, and lets the file go',
      () async {
        final file = pdf('d.pdf', [
          for (var i = 0; i < 6; i++) ['page $i'],
        ]);
        var asked = 0;
        await expectLater(
          reader.read(
            _job(file, 'd.pdf'),
            const {},
            stopped: () => ++asked > 3,
          ),
          throwsA(isA<BookBusy>()),
        );
        // Closed: the file can be deleted now, as Windows asks.
        await Future<void>.delayed(const Duration(milliseconds: 100));
        file.deleteSync();
      },
      skip: pdfium,
    );
  });

  group('any file', () {
    test('a file that changed since the row was made is busy, not '
        'recorded', () async {
      final file = File(p.join(dir.path, 'e.pdf'))..writeAsStringSync('12345');
      final job = _job(file, 'e.pdf');
      file.writeAsStringSync('1234567');
      await expectLater(reader.read(job, const {}), throwsA(isA<BookBusy>()));
    });

    test('a file that is gone is busy', () async {
      await expectLater(
        reader.read((
          id: 1,
          path: 'nowhere.pdf',
          size: 1,
          modified: 1,
        ), const {}),
        throwsA(isA<BookBusy>()),
      );
    });
  });

  group('an EPUB', () {
    String filler(int paragraphs) => [
      for (var i = 0; i < paragraphs; i++)
        '<p>Paragraph $i ${'lorem ipsum ' * 80}</p>',
    ].join();

    File book(String name, {String metadata = ''}) => writeTestEpub(
      p.join(dir.path, name),
      metadata: metadata,
      chapters: [
        (path: 'ch1.xhtml', body: '<h1>First</h1><p>The rain in Spain.</p>'),
        (path: 'ch2.xhtml', body: '<h1>Long</h1>${filler(200)}'),
        (path: 'ch3.xhtml', body: '<img src="x.png"/>'),
      ],
      nav: [
        '<ol><li><a href="ch1.xhtml">The start</a></li>',
        '<li><a href="ch2.xhtml">The long one</a></li></ol>',
      ].join(),
      files: {'OEBPS/x.png': List.filled(200, 7)},
    );

    test('has a part for a chapter, a long one cut at a paragraph', () async {
      final file = book('one.epub');
      final read = await reader.read(_job(file, 'one.epub'), const {});
      final parts = read.parts;
      // The first chapter, then the long one in pieces; the third has no text.
      expect(parts.first.place, 'chapter=OEBPS/ch1.xhtml&line=0');
      expect(parts.first.label, 'The start');
      expect(parts.first.body, contains('rain in Spain'));
      expect(parts.length, greaterThan(3));
      for (final part in parts.skip(1)) {
        expect(part.place, startsWith('chapter=OEBPS/ch2.xhtml&line='));
        expect(part.label, 'The long one');
        expect(part.body.length, lessThanOrEqualTo(epubPartLength + 2000));
      }
      // Cut at a paragraph: every piece after the first begins with one.
      expect(parts[2].body, startsWith('Paragraph'));
      // Nothing was extracted into the cache.
      expect(cache.listSync(), isEmpty);
    });

    test('the text of a part is what the index has', () async {
      final file = book('two.epub');
      final document = readEpub(file.path, '', pictures: false);
      final parts = epubPartsOf(document);
      for (final part in parts) {
        expect(epubPartText(document, part.place), part.text);
      }
      expect(
        epubPartText(document, 'chapter=OEBPS/nowhere.xhtml&line=0'),
        isNull,
      );
    });

    test('its own language stems it', () async {
      final file = book(
        'three.epub',
        metadata: '<dc:language>en</dc:language>',
      );
      final read = await reader.read(_job(file, 'three.epub'), {
        StemLanguage.italian,
      });
      expect(read.language, 'en');
      expect(read.signature, 'en');
      expect(read.title, 'A Test Book');
    });

    test('a book the reader has opened is read from its cache', () async {
      final file = book('four.epub');
      final document = readEpub(file.path, '', pictures: false);
      // The cache holds a conversion with another text: taken, not converted.
      final kept = EpubDocument(
        title: 'Kept',
        markdown: '# Cached\n\nOnly the cached words.\n',
        lineCount: 3,
        contents: const [],
        pictures: const {},
        links: const [],
        chapters: const [(file: 'OEBPS/ch1.xhtml', line: 0)],
        counts: document.counts,
      );
      writeCachedEpub(pictureDirOf(file.path, cache.path), kept);
      final read = await reader.read(_job(file, 'four.epub'), const {});
      expect(read.title, 'Kept');
      expect(read.parts.single.body, contains('cached words'));
    });

    test('one that is not an EPUB is unreadable', () async {
      final file = File(p.join(dir.path, 'bad.epub'))
        ..writeAsStringSync('not a zip');
      await expectLater(
        reader.read(_job(file, 'bad.epub'), const {}),
        throwsA(isA<BookUnreadable>()),
      );
    });
  });

  group('what a failure says of the file', () {
    test('pdfium reports every open error as one exception: only the code of '
        "a format, a password or a security handler is the file's own", () {
      for (final code in [3, 4, 5]) {
        expect(
          pdfFault(PdfException('open', code)),
          isA<BookUnreadable>(),
          reason: 'code $code',
        );
      }
      expect(
        pdfFault(const PdfPasswordException('no password')),
        isA<BookUnreadable>(),
      );
      // The file error (held by another program, not here yet), an error with
      // no name, a failed start and a failed isolate: the file may be fine.
      for (final other in <Object>[
        const PdfException('open', 2),
        const PdfException('open', 1),
        const PdfException('open'),
        StateError('pdfium cannot start'),
        const FileSystemException('locked'),
        IsolateSpawnException('no isolate'),
      ]) {
        expect(pdfFault(other), isA<BookBusy>(), reason: '$other');
      }
    });

    test('an isolate that cannot start or ran out of memory is no damaged '
        'book, a refusal of its zip is', () {
      for (final busy in <Object>[
        IsolateSpawnException('no isolate'),
        RemoteError('Computation ended without result', ''),
        const OutOfMemoryError(),
        const FileSystemException('cloud file'),
      ]) {
        expect(epubFault(busy), isA<BookBusy>(), reason: '$busy');
      }
      for (final damaged in <Object>[
        const FormatException('not a zip'),
        const EpubRefused(EpubRefusal.protected, 'encrypted'),
        StateError('no chapters'),
      ]) {
        expect(epubFault(damaged), isA<BookUnreadable>(), reason: '$damaged');
      }
    });

    test(
      'a pdfium that cannot start leaves the file busy, not failed',
      () async {
        final file = pdf('start.pdf', [
          ['a page'],
        ]);
        final failing = BookReader(
          root: dir.path,
          cacheDir: () async => cache.path,
          startPdfium: () async => throw StateError('no pdfium here'),
        );
        await expectLater(
          failing.read(_job(file, 'start.pdf'), const {}),
          throwsA(isA<BookBusy>()),
        );
      },
      skip: pdfium,
    );
  });
}
