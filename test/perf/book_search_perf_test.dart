// What a query over the books' index costs, and what the index costs on disk
// (#1510): `NIMAN_BOOK_PARTS` parts (400 000 by default, the design's size) of
// 100 a book, in a file on disk through the same `BookSearch` the app asks.
//
// The numbers are printed. The design's bar, 500 ms a first page at 400 000
// parts, is held on a run that asks for it (`NIMAN_PERF=1`); otherwise the
// backstop is three times as wide, since a shared runner's clock is not the
// reference host's.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 30))
library;

import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/search/books/book_columns.dart';
import 'package:niman/src/search/books/book_search.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

final int _parts =
    int.tryParse(Platform.environment['NIMAN_BOOK_PARTS'] ?? '') ?? 400000;
final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The bar of a first page at 400 000 parts, in milliseconds.
const double _bar = 500;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  late BookIndexDatabase db;
  late BookSearch search;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_book_perf_');
    db = BookIndexDatabase(NativeDatabase(File(p.join(dir.path, 'books.db'))));
    final clock = Stopwatch()..start();
    final books = _parts ~/ 100;
    await db.customStatement(
      'WITH RECURSIVE g(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM g '
      'WHERE i < $books) '
      'INSERT INTO books (id, path, name_key, size, modified, created, state, '
      "parts, stems) SELECT i, 'Folder' || (i % 20) || '/book' || i || '.pdf', "
      "'book' || i, 1000, 1700000000 + i * 100, 1700000000 + i * 100, 1, 100, "
      "'it' FROM g",
    );
    await db.customStatement(
      'WITH RECURSIVE g(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM g '
      'WHERE i < $_parts) '
      'INSERT INTO book_parts (id, book_id, ordinal, place, label) '
      "SELECT i, (i - 1) / 100 + 1, (i - 1) % 100, 'page=' || ((i - 1) % 100 + 1), "
      "'' || ((i - 1) % 100 + 1) FROM g",
    );
    await db.customStatement(
      'WITH RECURSIVE g(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM g '
      'WHERE i < $_parts) '
      'INSERT INTO parts_fts (rowid, body) SELECT i, '
      "'alpha beta word' || (i % 1000) || ' filler text no ' || (i % 97) || "
      "CASE WHEN i % 5 < 3 THEN ' common context code' ELSE '' END || "
      "CASE WHEN i % 100 = 0 THEN ' zebra' ELSE '' END || "
      "CASE WHEN i % 2 = 0 THEN ' sun' ELSE ' moon' END || "
      "CASE WHEN i % 20000 = 0 THEN ' casa' ELSE '' END FROM g",
    );
    await db.customStatement(
      'WITH RECURSIVE g(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM g '
      'WHERE i < $_parts) '
      'INSERT INTO part_stems_fts (rowid, body_stem) SELECT i, '
      "CASE WHEN i % 5 = 0 THEN 'cas ' ELSE '' END || "
      "CASE WHEN i % 3 = 0 THEN 'sun moon' ELSE '' END FROM g "
      'WHERE i % 5 = 0 OR i % 3 = 0',
    );
    print(
      'built $_parts parts (${_parts ~/ 100} books) in '
      '${clock.elapsedMilliseconds} ms, file '
      '${File(p.join(dir.path, 'books.db')).lengthSync() >> 20} MB',
    );
    search = BookSearch(
      db,
      root: dir.path,
      stems: () async => QueryStems([StemLanguage.italian]),
      folders: (query) async => {
        for (final filter in query.filters)
          if (filter.kind == FilterKind.folder) filter.value: [filter.value],
      },
      library: () => {StemLanguage.italian},
      startPdfium: () async {},
      cacheDir: () async => dir.path,
    );
  });

  tearDownAll(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  const queries = <String>[
    'zebra',
    'casa',
    'common',
    'zebra casa',
    'common context',
    'sun moon',
    '"alpha beta"',
    'common -zebra',
    'zebra in:Folder3',
    'common modified:>2023-11-14',
    'wor',
  ];

  for (final order in SearchOrder.values) {
    test('first page of each query, ${order.name}', () async {
      final slowest = <String, double>{};
      for (final text in queries) {
        final query = parseQuery(text);
        // One to warm the cache, then the median of three.
        await search.search(query, order: order);
        final times = <double>[];
        var found = 0;
        for (var i = 0; i < 3; i++) {
          final clock = Stopwatch()..start();
          final hits = await search.search(query, order: order);
          times.add(clock.elapsedMicroseconds / 1000);
          found = hits.length;
        }
        times.sort();
        slowest[text] = times[1];
        print(
          '  ${order.name.padRight(9)} ${text.padRight(30)} '
          '${times[1].toStringAsFixed(0).padLeft(6)} ms  ($found books)',
        );
      }
      final worst = slowest.values.reduce(max);
      final ceiling = _referenceHost ? _bar : _bar * 3;
      if (_parts >= 400000) {
        expect(
          worst,
          lessThan(ceiling),
          reason:
              'the slowest first page at $_parts parts, ${order.name}: '
              '${slowest.entries.where((e) => e.value == worst).first.key}',
        );
      }
    });
  }

  test('the places of a book, asked for its row', () async {
    final hit = (await search.search(parseQuery('common'))).first;
    final clock = Stopwatch()..start();
    var count = 0;
    for (var i = 0; i < 5; i++) {
      // The passages are read from the file; only the places are timed here
      // by asking a book with no file, which answers with the SQL's rows.
      count = (await search.places(hit, parseQuery('common'))).length;
    }
    print('  places of a book: ${clock.elapsedMilliseconds / 5} ms ($count)');
  });

  test('the file per MB of text, as the reader writes it', () async {
    final dir2 = Directory.systemTemp.createTempSync('niman_book_size_');
    addTearDown(() => dir2.deleteSync(recursive: true));
    final file = File(p.join(dir2.path, 'size.db'));
    final sized = BookIndexDatabase(NativeDatabase(file));
    final store = BookStore(sized);
    // Real prose: the repository's own documentation, cut into pages of 3 000
    // characters, stemmed in English.
    final text = [
      for (final entity in Directory('docs').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.md'))
          entity.readAsStringSync(),
    ].join('\n');
    final stemmers = bookStemmers(null, {StemLanguage.english});
    final rows = <BookPartRow>[];
    var textBytes = 0;
    for (var at = 0; at < text.length; at += 3000) {
      final page = text.substring(at, min(at + 3000, text.length));
      textBytes += page.length;
      rows.add(
        bookPartRow(
          place: 'page=${rows.length + 1}',
          label: '${rows.length + 1}',
          text: page,
          stemmers: stemmers,
        ),
      );
    }
    await store.reconcile([(path: 'a.pdf', size: 1, modified: 1, created: 1)]);
    final job = (await store.next())!;
    final clock = Stopwatch()..start();
    await store.write(job, BookExtract(parts: rows));
    final wrote = clock.elapsedMilliseconds;
    await sized.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    await sized.close();
    final bytes = file.lengthSync();
    print(
      '  ${(textBytes / 1048576).toStringAsFixed(2)} MB of text '
      '(${rows.length} parts), ${(bytes / 1048576).toStringAsFixed(2)} MB '
      'file: '
      '${(bytes / textBytes).toStringAsFixed(2)} bytes a byte; '
      'written in $wrote ms',
    );
    expect(bytes / textBytes, lessThan(6));
  });
}
