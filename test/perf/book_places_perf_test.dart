// What the rows of the books' group cost when a query is typed over EPUBs that
// were never opened (#1510): each row reads the passages of its book from the
// file, and an EPUB's text is its conversion. Eight books of 500 chapters, a
// word typed letter by letter, every row of every query built as the screen
// builds them; the time until the last read is over, and how many conversions
// were started.
//
// Printed, not held to a bar: it is the measurement behind the pool, the
// cache and the cancel of `BookSearch.places`.
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 20))
library;

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/search/books/book_reader.dart';
import 'package:niman/src/search/books/book_search.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';

const _words = [
  'light',
  'house',
  'keeper',
  'climbed',
  'stairs',
  'ocean',
  'storm',
  'night',
  'book',
  'chapter',
  'ship',
  'harbour',
  'winter',
  'letter',
  'quiet',
  'village',
  'morning',
  'garden',
  'river',
  'bridge',
  'window',
  'candle',
  'story',
  'travel',
  'silver',
  'mountain',
  'forest',
  'shadow',
  'whisper',
  'lantern',
];

String _sentence(int seed, int length) =>
    [for (var i = 0; i < length; i++) _words[(seed * 31 + i * 7 + i * i) % 30]]
        .join(' ');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  late BookIndexDatabase db;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('niman_places_perf_');
    db = BookIndexDatabase(NativeDatabase.memory());
    final store = BookStore(db);
    final reader = BookReader(
      root: dir.path,
      cacheDir: () async => p.join(dir.path, 'cache'),
      startPdfium: () async {},
    );
    final shelf = <ShelfFile>[];
    for (var book = 0; book < 8; book++) {
      final file = writeTestEpub(
        p.join(dir.path, 'book$book.epub'),
        chapters: [
          for (var i = 0; i < 500; i++)
            (
              path: 'ch$i.xhtml',
              body:
                  '<h1>Chapter $i</h1>${[for (var j = 0; j < 12; j++) '<p>${_sentence(book * 1000 + i * 20 + j, 40)}</p>'].join()}',
            ),
        ],
      );
      final stat = file.statSync();
      final seconds = stat.modified.millisecondsSinceEpoch ~/ 1000;
      shelf.add((
        path: 'book$book.epub',
        size: stat.size,
        modified: seconds,
        created: seconds,
      ));
      await store.reconcile(shelf);
      final job = (await store.next())!;
      await store.write(job, await reader.read(job, const {}));
    }
    print('  8 books of 500 chapters read into the index');
  });

  tearDownAll(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  test('a word typed letter by letter over eight books never opened', () async {
    final search = BookSearch(
      db,
      root: dir.path,
      stems: () async => QueryStems([StemLanguage.english]),
      folders: (_) async => const {},
      library: () => {StemLanguage.english},
      startPdfium: () async {},
      cacheDir: () async => p.join(dir.path, 'cache'),
    );
    final clock = Stopwatch()..start();
    final reads = <Future<void>>[];
    // The screen's own: a query is wanted until the next one is typed.
    var typing = 0;
    for (final typed in ['li', 'lig', 'ligh', 'light']) {
      final query = parseQuery(typed);
      final mine = ++typing;
      final hits = await search.search(query);
      // The rows of this query are built as they come on screen.
      for (final hit in hits) {
        reads.add(
          search.places(hit, query, current: () => mine == typing).then((_) {}),
        );
      }
      // The debounce of the next keystroke.
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    final typedIn = clock.elapsedMilliseconds;
    await Future.wait(reads);
    print(
      '  typed in $typedIn ms; every row of every query read after '
      '${clock.elapsedMilliseconds} ms (${reads.length} reads asked, '
      '${search.epubs.started} conversions started)',
    );
  });
}
