// What the Shelf's grid costs on a big shelf (#1523): a page under each
// filter and order, a search, the lists of authors, and the reading of what
// is said of the books, with thousands of them read, rated and annotated.
//
// The rows are written straight into the index, as in
// `shelf_books_perf_test`. Every run prints the numbers and asserts a
// backstop; `NIMAN_PERF=1` holds the ceilings (AGENTS.md).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/library_shelf_grid.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/grid/shelf_origin.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:path/path.dart' as p;

final bool _referenceHost = Platform.environment['NIMAN_PERF'] == '1';

/// The bar [ceiling] is held to, per [_referenceHost].
double _bar(double ceiling) => _referenceHost ? ceiling : ceiling * 5;

const int _notes = 200000;
const int _books = 50000;

/// The books opened, and the ones with a companion note.
const int _said = 2000;

void main() {
  late IndexDatabase db;
  late Directory root;
  late LibraryShelfGrid grid;

  Future<double> timed(Future<void> Function() body) async {
    final clock = Stopwatch()..start();
    await body();
    return clock.elapsedMicroseconds / 1000;
  }

  String series(int count) =>
      'WITH RECURSIVE s(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM s '
      'WHERE i < $count) ';

  Future<void> addFiles(String folder, String extension, int count) =>
      db.customStatement(
        '${series(count)}'
        'INSERT INTO notes (path, parent, name, is_dir, size, modified, '
        'created, pinned, name_key) '
        "SELECT '$folder/n' || i || '.$extension', 0, "
        "'n' || i || '.$extension', 0, 1, i, i, 0, "
        "'n' || printf('%07d', i) || '.$extension' FROM s",
      );

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_grid_perf_');
    addTearDown(() => root.delete(recursive: true));
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await addFiles('notes', 'md', _notes);
    await addFiles('books', 'epub', _books);
    await db.customStatement(
      "UPDATE shelf_books SET state = 1, title = 'Title ' || id, "
      "title_key = 'title ' || id, authors = json_array('Author ' || "
      "(id % 5000)), author_key = 'author ' || (id % 5000)",
    );
    await db.customStatement(
      'INSERT INTO shelf_authors (book_id, place, name, name_key) '
      "SELECT id, 0, 'Author ' || (id % 5000), "
      "'author ' || (id % 5000) FROM shelf_books",
    );
    // The first notes are companions, of one book each.
    await db.customStatement(
      'INSERT INTO frontmatter_fields (note_id, key, value) '
      "SELECT id, 'annotates', '[[books/n' || "
      "replace(substr(name, 2), '.md', '') || '.epub]]' FROM notes "
      "WHERE path LIKE 'notes/%' ORDER BY id LIMIT $_said",
    );
    await db.customStatement(
      'INSERT INTO frontmatter_fields (note_id, key, value) '
      "SELECT note_id, 'rating', 1 + note_id % 5 FROM frontmatter_fields "
      "WHERE key = 'annotates'",
    );
    await db.customStatement(
      'INSERT INTO frontmatter_fields (note_id, key, value) '
      "SELECT note_id, 'finished', '2026-12-01' FROM frontmatter_fields "
      "WHERE key = 'annotates' AND note_id % 2 = 0",
    );
    await db.customStatement(
      'INSERT INTO note_stems (stem, note_id, source) '
      "SELECT name, id, 'filename' FROM notes WHERE path LIKE 'books/%'",
    );
    Directory(p.join(root.path, '.niman')).createSync();
    void state(String name, Map<String, Object?> Function(int i) entry) =>
        File(p.join(root.path, '.niman', '$name.json')).writeAsStringSync(
          jsonEncode({
            for (var i = 1; i <= _said; i++) 'books/n$i.epub': entry(i),
          }),
        );
    state(
      'reading',
      (i) => {
        'page': 1,
        'at': DateTime.utc(2026).add(Duration(minutes: i)).toIso8601String(),
        'progress': 0.5,
      },
    );
    state('books', (i) => {'catalog': 'c${i % 3}', 'entry': '$i'});
    grid = LibraryShelfGrid(root: root.path, db: db);
  });

  test('a page, whatever is asked of the books', () async {
    await grid.page();
    final facts = await timed(() async {
      grid.forget();
      final counts = await grid.counts();
      expect(counts.all, _books);
      expect(counts.states[ShelfReadState.read], _said ~/ 2);
      expect(counts.states[ShelfReadState.reading], _said ~/ 2);
    });
    _say(
      'what is said of $_said books, read again with the counts: '
      '${facts.toStringAsFixed(0)} ms',
    );
    expect(facts, lessThan(_bar(400)));

    late ShelfGridPage page;
    for (final (name, filter) in [
      ('no filter', ShelfFilter.none),
      ('unread', const ShelfFilter(state: ShelfReadState.unread)),
      ('reading', const ShelfFilter(state: ShelfReadState.reading)),
      ('4 stars', const ShelfFilter(stars: 4)),
      ('by hand', const ShelfFilter(origin: ShelfOrigin.byHand())),
      ('no PDF there', const ShelfFilter(kind: BookKind.pdf)),
      ('found early', const ShelfFilter(text: 'title')),
      ('found nowhere', const ShelfFilter(text: 'nowhere')),
    ]) {
      for (final sort in ShelfSort.values) {
        Future<void> read() async =>
            page = await grid.page(filter: filter, sort: sort);
        await read();
        final ms = await timed(read);
        _say('$name, by ${sort.name}: ${ms.toStringAsFixed(1)} ms');
        final none = filter.kind == BookKind.pdf || filter.text == 'nowhere';
        expect(page.items, none ? isEmpty : hasLength(60));
        // The only question that reads every book is a word none has.
        expect(ms, lessThan(_bar(filter.text == 'nowhere' ? 400 : 50)));
      }
    }
    for (final matching in ['', 'author 49']) {
      final ms = await timed(() => grid.authors(matching: matching));
      _say('authors with "$matching": ${ms.toStringAsFixed(1)} ms');
      expect(ms, lessThan(_bar(150)));
    }
  });
}

// The measure is the point of the run (AGENTS.md): the assertion is a bar.
// ignore: avoid_print
void _say(String line) => print(line);
