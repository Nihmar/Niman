// The search over the books' index (#1510): what the words of a query find in
// the parts of real PDFs and EPUBs read by the reader, how a book is shown
// (its places, its best passage), and what the filters, the sorts and the
// exclusions do to the group.
//
// Real files and real pdfium: where pdfium cannot be loaded the PDF cases skip
// with the reason printed.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/search/books/book_columns.dart';
import 'package:niman/src/search/books/book_reader.dart';
import 'package:niman/src/search/books/book_search.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/books/book_texts.dart';
import 'package:niman/src/search/books/epub_parts.dart';
import 'package:niman/src/search/books/epub_texts.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../support/tiny_pdf.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  String? pdfium;
  late BookIndexDatabase db;
  late BookStore store;
  late BookReader reader;
  late BookSearch search;
  final shelf = <ShelfFile>[];
  final italian = {StemLanguage.italian};

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_book_search_');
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
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  setUp(() {
    shelf.clear();
    db = BookIndexDatabase(NativeDatabase.memory());
    store = BookStore(db);
    reader = BookReader(
      root: dir.path,
      cacheDir: () async => p.join(dir.path, 'cache'),
      startPdfium: () async {},
    );
    search = BookSearch(
      db,
      root: dir.path,
      stems: () async => QueryStems([StemLanguage.italian]),
      folders: (query) async => {
        for (final filter in query.filters)
          if (filter.kind == FilterKind.folder)
            filter.value: [
              for (final name in ['Docs', 'Altro'])
                if (name.toLowerCase() == filter.value.toLowerCase()) name,
            ],
      },
      library: () => italian,
      startPdfium: () async {},
      cacheDir: () async => p.join(dir.path, 'cache'),
    );
  });

  tearDown(() => db.close());

  /// Reads [file], listed at [rel], into the index as the queue does.
  Future<void> read(File file, String rel, {DateTime? modified}) async {
    if (modified != null) file.setLastModifiedSync(modified);
    final stat = file.statSync();
    final seconds = stat.modified.millisecondsSinceEpoch ~/ 1000;
    shelf.add((
      path: rel,
      size: stat.size,
      modified: seconds,
      created: seconds,
    ));
    await store.reconcile(shelf, library: italian);
    final job = (await store.next())!;
    final extract = await reader.read(job, italian);
    expect(await store.write(job, extract), isTrue);
  }

  Future<void> shelve(
    String rel,
    List<List<String>> pages, {
    DateTime? modified,
  }) => read(
    File(p.join(dir.path, rel))
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(tinyPdf(pages)),
    rel,
    modified: modified,
  );

  Future<List<BookHit>> find(
    String text, {
    SearchOrder order = SearchOrder.relevance,
  }) => search.search(parseQuery(text), order: order);

  Future<List<String>> found(
    String text, {
    SearchOrder order = SearchOrder.relevance,
  }) async => [for (final hit in await find(text, order: order)) hit.path];

  group('PDFs', () {
    setUp(() async {
      await shelve('Docs/storia.pdf', [
        ['La storia del paese', 'le case sono vecchie'],
        ['Il treno parte alle sette', 'dalla stazione del paese'],
        ['Una pagina qualunque'],
      ], modified: DateTime(2026, 3));
      await shelve('Altro/viaggi.pdf', [
        ['Il treno arriva in ritardo'],
        ['Un autobus per il mare'],
      ], modified: DateTime(2026));
      await shelve('zeta.pdf', [
        ['Tutta la casa e il giardino'],
      ], modified: DateTime(2026, 2));
    });

    test(
      'a word finds the books that hold it, with where and how many',
      () async {
        final hits = await find('treno');
        expect(hits.map((h) => h.path).toSet(), {
          'Docs/storia.pdf',
          'Altro/viaggi.pdf',
        });
        final storia = hits.firstWhere((h) => h.path == 'Docs/storia.pdf');
        expect((storia.places, storia.place, storia.label), (1, 'page=2', '2'));
        expect(storia.title, 'storia');
        expect(await found('inesistente'), isEmpty);
      },
      skip: pdfium,
    );

    test('another form of a word finds a book too, after the word '
        'itself', () async {
      // `casa` is written in zeta.pdf, `case` in storia.pdf.
      final hits = await found('casa');
      expect(hits, ['zeta.pdf', 'Docs/storia.pdf']);
    }, skip: pdfium);

    test('every word, a phrase, OR and what is left out apply to a '
        'part', () async {
      // Both words on one page.
      expect(await found('treno stazione'), ['Docs/storia.pdf']);
      // Two words that are on different pages of one book are no match.
      expect(await found('storia treno'), isEmpty);
      expect(await found('"treno parte"'), ['Docs/storia.pdf']);
      expect(await found('"parte treno"'), isEmpty);
      expect((await found('autobus OR giardino')).toSet(), {
        'Altro/viaggi.pdf',
        'zeta.pdf',
      });
      // The page that has the word and the other is left out, not the book.
      expect(await found('paese -treno'), ['Docs/storia.pdf']);
      expect(await found('treno -stazione'), ['Altro/viaggi.pdf']);
    }, skip: pdfium);

    test(
      'the filters of a file apply, the others leave the group out',
      () async {
        expect(await found('treno in:Docs'), ['Docs/storia.pdf']);
        expect(await found('treno in:docs'), ['Docs/storia.pdf']);
        expect(await found('treno in:Nowhere'), isEmpty);
        expect(await found('treno modified:>2026-02-15'), ['Docs/storia.pdf']);
        expect(await found('treno created:<2026-02-01'), ['Altro/viaggi.pdf']);
        // What a file has none of: asking for it finds nothing, asking for the
        // files without it changes nothing.
        expect(await found('treno #viaggio'), isEmpty);
        expect(await found('treno status:draft'), isEmpty);
        expect(await found('treno has:link'), isEmpty);
        expect((await found('treno -#viaggio -status:draft')).toSet(), {
          'Docs/storia.pdf',
          'Altro/viaggi.pdf',
        });
      },
      skip: pdfium,
    );

    test('a query with no word, or a superseded one, finds no book', () async {
      expect(await found('in:Docs'), isEmpty);
      final hits = await search.search(
        parseQuery('treno'),
        current: () => false,
      );
      expect(hits, isEmpty);
    }, skip: pdfium);

    test('a file with no text, or that failed, is not found', () async {
      await shelve('scan.pdf', [<String>[], <String>[]]);
      expect((await store.counts()).noText, 1);
      expect(await found('scan'), isEmpty);
    }, skip: pdfium);

    test(
      'the places of a book have their passages, read from the file',
      () async {
        final hit = (await find('paese')).single;
        expect(hit.places, 2);
        final places = await search.places(hit, parseQuery('paese'));
        expect(places.map((place) => place.place).toSet(), {
          'page=1',
          'page=2',
        });
        for (final place in places) {
          expect(place.passage, contains('<mark>paese</mark>'));
        }
      },
      skip: pdfium,
    );

    test('a word cut at the end of a line is found whole, and shown '
        'whole', () async {
      await shelve('cut.pdf', [
        ["Un bell'esem-", 'pio di testo diviso'],
      ]);
      final hit = (await find('esempio')).single;
      expect(hit.path, 'cut.pdf');
      final place = (await search.places(hit, parseQuery('esempio'))).single;
      expect(place.passage, contains('<mark>esempio</mark>'));
      expect(firstMarkedWord(place.passage), 'esempio');
    }, skip: pdfium);

    test('the row shows the place the tap opens, in every order, and the '
        'shorter page does not take it', () async {
      // Page 2 is the better match (the same word in a shorter page); page 1
      // is the first in the book.
      await shelve('Docs/ferrovia.pdf', [
        ['ferrovia ${'riga ' * 40}'],
        ['ferrovia'],
      ]);
      for (final order in SearchOrder.values) {
        final hits = await find('ferrovia', order: order);
        final hit = hits.single;
        final places = await search.places(hit, parseQuery('ferrovia'));
        expect(places.first.place, hit.place, reason: order.name);
        expect(places.map((place) => place.place).toSet(), {
          'page=1',
          'page=2',
        });
      }
      // By date and by name the book's first match is the place; by relevance
      // the best, and the same two are never apart.
      expect(
        (await find('ferrovia', order: SearchOrder.name)).single.place,
        'page=1',
      );
    }, skip: pdfium);

    test('a file that changed since it was read still opens its row, with no '
        'passage', () async {
      final hit = (await find('autobus')).single;
      File(p.join(dir.path, hit.path)).writeAsBytesSync(
        tinyPdf([
          ['altro'],
        ]),
      );
      final places = await search.places(hit, parseQuery('autobus'));
      expect(places.single.passage, isEmpty);
      expect(places.single.place, 'page=2');
    }, skip: pdfium);

    test('a book read with other stemmers still answers while it waits to '
        'be read again', () async {
      await store.reconcile(shelf, library: {StemLanguage.english});
      expect((await store.counts()).waiting, 3);
      expect(await found('treno'), isNotEmpty);
    }, skip: pdfium);
  });

  group('EPUBs', () {
    test(
      'a chapter is a place, named by its title, with its passage',
      () async {
        final file = writeTestEpub(
          p.join(dir.path, 'libro.epub'),
          title: 'Un libro',
          chapters: [
            (
              path: 'ch1.xhtml',
              body: '<h1>Inizio</h1><p>Il treno parte dalla stazione.</p>',
            ),
            (
              path: 'ch2.xhtml',
              body:
                  '<h1>Fine</h1><p>La storia finisce con un viaggio lungo.</p>',
            ),
          ],
          nav: [
            '<ol><li><a href="ch1.xhtml">Il primo capitolo</a></li>',
            '<li><a href="ch2.xhtml">L\'ultimo</a></li></ol>',
          ].join(),
        );
        await read(file, 'libro.epub');
        final hit = (await find('viaggio')).single;
        expect(hit.title, 'Un libro');
        expect(hit.place, 'chapter=OEBPS/ch2.xhtml&line=0');
        expect(hit.label, "L'ultimo");
        final place = (await search.places(hit, parseQuery('viaggio'))).single;
        expect(place.passage, contains('<mark>viaggio</mark>'));
      },
    );
  });

  group('the rows of EPUBs', () {
    test('a book is converted once for all its rows, and not at all for a '
        'query that was typed over', () async {
      final file = writeTestEpub(
        p.join(dir.path, 'rows.epub'),
        chapters: [
          (
            path: 'ch1.xhtml',
            body: '<h1>One</h1><p>The lighthouse stood alone.</p>',
          ),
          (
            path: 'ch2.xhtml',
            body: '<h1>Two</h1><p>Another lighthouse, further out.</p>',
          ),
        ],
      );
      await read(file, 'rows.epub');
      var converted = 0;
      final epubs = EpubTexts(
        convert: (abs, cache) async {
          converted++;
          return readEpubPartsHere(abs, cache).parts;
        },
      );
      final counting = BookSearch(
        db,
        root: dir.path,
        stems: () async => QueryStems([StemLanguage.italian]),
        folders: (_) async => const {},
        library: () => italian,
        startPdfium: () async {},
        cacheDir: () async => p.join(dir.path, 'cache'),
        epubs: epubs,
      );
      final query = parseQuery('lighthouse');
      final hit = (await counting.search(query)).single;
      // The rows of letters typed one after the other, all of one book.
      final rows = await Future.wait([
        for (var i = 0; i < 4; i++) counting.places(hit, query),
      ]);
      expect(converted, 1);
      for (final places in rows) {
        expect(places.first.passage, contains('<mark>lighthouse</mark>'));
      }
      // Another query for the same, unchanged book: still kept.
      await counting.places(hit, parseQuery('lighthouse stood'));
      expect(converted, 1);
      // A query that is gone never converts: a book not kept, not started.
      epubs.forget(file.path);
      expect(await counting.places(hit, query, current: () => false), isEmpty);
      expect(converted, 1);
      // And one that is wanted converts again.
      await counting.places(hit, query);
      expect(converted, 2);
    });
  });

  group('words of other scripts', () {
    test('a word inside a sentence of Chinese is found', () async {
      await store.reconcile([
        (path: 'cn.pdf', size: 1, modified: 1, created: 1),
      ]);
      final job = (await store.next())!;
      await store.write(
        job,
        BookExtract(
          parts: [
            bookPartRow(
              place: 'page=1',
              label: '1',
              text: '今日は天気がいいです',
              stemmers: const [],
            ),
          ],
        ),
      );
      expect(await found('天気'), ['cn.pdf']);
      expect(await found('天'), ['cn.pdf']);
      expect(await found('天気予報'), isEmpty);
    });
  });
}
