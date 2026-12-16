// What the Shelf's books cost the index (#1522): the triggers on the writing
// of notes that are no books, the fill of an index from before them, and a
// page of a big shelf, first and deep, in every order.
//
// The rows are written straight into the index, as `tree_queries_perf_test`
// does, so the numbers are SQLite's. Every run prints them and asserts a
// backstop; `NIMAN_PERF=1` holds the ceilings (AGENTS.md).
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:niman/src/shelf/shelf_book_page.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:niman/src/shelf/shelf_book_where.dart';

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The bar [ceiling] is held to, per [_referenceHost].
double _bar(double ceiling) => _referenceHost ? ceiling : ceiling * 5;

const int _notes = 200000;
const int _books = 50000;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late IndexDatabase db;

  setUp(() async {
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
  });

  Future<double> timed(Future<void> Function() body) async {
    final clock = Stopwatch()..start();
    await body();
    return clock.elapsedMicroseconds / 1000;
  }

  Future<void> addFiles(String folder, String extension, int count) =>
      db.customStatement(
        'WITH RECURSIVE s(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM s '
        'WHERE i < $count) '
        'INSERT INTO notes (path, parent, name, is_dir, size, modified, '
        'created, pinned, name_key) '
        "SELECT '$folder/n' || i || '.$extension', 0, "
        "'n' || i || '.$extension', 0, 1, i, i, 0, "
        "'n' || printf('%07d', i) || '.$extension' FROM s",
      );

  Future<void> dropShelf() async {
    for (final what in [
      'TRIGGER shelf_books_add',
      'TRIGGER shelf_books_drop',
      'TRIGGER shelf_books_change',
      'TABLE $shelfAuthorsTable',
      'TABLE $shelfBooksTable',
    ]) {
      await db.customStatement('DROP $what');
    }
  }

  test('a library of notes pays little for the books it has not', () async {
    final kept = await timed(() => addFiles('a', 'md', _notes));
    final touched = await timed(
      () => db.customStatement('UPDATE notes SET size = size + 1'),
    );
    await dropShelf();
    await db.customStatement('DELETE FROM notes');
    final bare = await timed(() => addFiles('b', 'md', _notes));
    final bareTouched = await timed(
      () => db.customStatement('UPDATE notes SET size = size + 1'),
    );
    _say(
      '$_notes notes: written in ${kept.round()} ms (${bare.round()} without '
      'the shelf), written again in ${touched.round()} ms '
      '(${bareTouched.round()})',
    );
    // Two or three microseconds a note, where reading one takes hundreds.
    expect(kept - bare, lessThan(_bar(1000)));
    expect(touched - bareTouched, lessThan(_bar(1500)));
  });

  test('an index from before the books is filled behind the tree', () async {
    await dropShelf();
    await addFiles('a', 'md', _notes);
    await addFiles('b', 'epub', _books);
    final ms = await timed(db.ensureShelfBooks);
    _say('$_books books among $_notes notes: filled in ${ms.round()} ms');
    expect((await ShelfBookQueries(db).counts())[BookKind.epub], _books);
    expect(ms, lessThan(_bar(1500)));
  });

  test('a page costs the page, wherever it is in the shelf', () async {
    await addFiles('a', 'epub', _books);
    await addFiles('b', 'cbz', _books);
    final queries = ShelfBookQueries(db);
    for (final order in ShelfBookOrder.values) {
      for (final kind in [null, BookKind.comic]) {
        await queries.page(
          order: order,
          where: ShelfBookWhere(kind: kind),
        );
        late ShelfBookPage page;
        final first = await timed(
          () async => page = await queries.page(
            order: order,
            where: ShelfBookWhere(kind: kind),
          ),
        );
        // Half the shelf on: the cursor of a page that long.
        final half = await queries.page(
          order: order,
          where: ShelfBookWhere(kind: kind),
          limit: kind == null ? _books : _books ~/ 2,
        );
        final deep = await timed(
          () async => page = await queries.page(
            order: order,
            where: ShelfBookWhere(kind: kind),
            after: half.next,
          ),
        );
        _say(
          'page by ${order.name}, ${kind?.name ?? 'every kind'}: '
          'first ${first.toStringAsFixed(1)} ms, '
          'deep ${deep.toStringAsFixed(1)} ms',
        );
        expect(page.books, hasLength(60));
        expect(first, lessThan(_bar(10)));
        expect(deep, lessThan(_bar(10)));
      }
    }
  });

  test('the next file to read is found and written at once', () async {
    await addFiles('a', 'epub', _books);
    final store = ShelfBookStore(db);
    await store.next();
    const rounds = 100;
    final ms = await timed(() async {
      for (var i = 0; i < rounds; i++) {
        final job = (await store.next())!;
        await store.write(job, BookDetails(title: 'Title $i'));
      }
    });
    _say(
      'next and write, $_books waiting: '
      '${(ms / rounds).toStringAsFixed(2)} ms a book',
    );
    expect(ms / rounds, lessThan(_bar(5)));
  });
}

/// Prints a measurement. The numbers are the point of this file, so they
/// go to the console rather than into an assertion message nobody sees.
// ignore: avoid_print
void _say(String line) => print(line);
