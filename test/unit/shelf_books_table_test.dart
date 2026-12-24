// #1522: the index keeps a row for every book of the library through
// triggers on `notes`, whole before any file is opened; what a file says is
// written over it, for the file as it was found; and the orders are paged
// through their indexes.
import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/shelf/book_author.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';
import 'package:niman/src/shelf/shelf_book_page.dart';
import 'package:niman/src/shelf/shelf_book_page_query.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:niman/src/shelf/shelf_book_where.dart';

void main() {
  late IndexDatabase db;
  late ShelfBookQueries queries;
  late ShelfBookStore store;

  DateTime at(int second) => DateTime.fromMillisecondsSinceEpoch(second * 1000);

  Future<int> addFile(
    String path, {
    int size = 1,
    int modified = 0,
    int created = 0,
    bool isDir = false,
  }) => db
      .into(db.notes)
      .insert(
        NotesCompanion.insert(
          path: path,
          parent: 0,
          name: path.split('/').last,
          nameKey: nameSortKey(path.split('/').last),
          isDir: isDir,
          size: size,
          modified: at(modified),
          created: at(created),
        ),
      );

  Future<void> change(int id, NotesCompanion to) =>
      (db.update(db.notes)..where((t) => t.id.equals(id))).write(to);

  Future<void> rename(int id, String path) => change(
    id,
    NotesCompanion(
      path: Value(path),
      name: Value(path.split('/').last),
      nameKey: Value(nameSortKey(path.split('/').last)),
    ),
  );

  Future<List<ShelfBook>> all([
    ShelfBookOrder order = ShelfBookOrder.title,
    BookKind? kind,
  ]) async => (await queries.page(
    order: order,
    where: ShelfBookWhere(kind: kind),
  )).books;

  Future<List<String>> names([
    ShelfBookOrder order = ShelfBookOrder.title,
    BookKind? kind,
  ]) async => [for (final book in await all(order, kind)) book.name];

  /// [names] with the order's own direction turned over.
  Future<List<String>> namesOver([
    ShelfBookOrder order = ShelfBookOrder.title,
    BookKind? kind,
  ]) async => [
    for (final book in (await queries.page(
      order: order,
      descending: !order.descending,
      where: ShelfBookWhere(kind: kind),
    )).books)
      book.name,
  ];

  Future<int> authorRows() async =>
      (await db
              .customSelect('SELECT count(*) AS c FROM $shelfAuthorsTable')
              .getSingle())
          .read<int>('c');

  /// Reads every waiting file as [details] says it is.
  Future<void> readAll(Map<String, BookDetails> details) async {
    for (var job = await store.next(); job != null; job = await store.next()) {
      expect(
        await store.write(job, details[job.path] ?? const BookDetails()),
        isTrue,
      );
    }
  }

  setUp(() {
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    queries = ShelfBookQueries(db);
    store = ShelfBookStore(db);
  });

  group('the rows', () {
    test('are the books of the library, whatever else it holds', () async {
      await addFile('a.epub');
      await addFile('docs/B.PDF');
      for (final extension in ['cbz', 'CBR', 'cb7', 'cbt']) {
        await addFile('comics/c.$extension');
      }
      await addFile('note.md');
      await addFile('cover.jpg');
      await addFile('epub');
      await addFile('folder.epub', isDir: true);
      final books = await all();
      expect(books.map((book) => book.path), [
        'a.epub',
        'docs/B.PDF',
        'comics/c.cb7',
        'comics/c.CBR',
        'comics/c.cbt',
        'comics/c.cbz',
      ]);
      for (final book in books) {
        expect(book.kind, BookKind.of(book.path), reason: book.path);
      }
      expect(await queries.counts(), {
        BookKind.epub: 1,
        BookKind.pdf: 1,
        BookKind.comic: 4,
      });
    });

    test('go with their file, the authors too', () async {
      final id = await addFile('a.epub');
      await readAll({
        'a.epub': const BookDetails(authors: [BookAuthor('Italo Svevo')]),
      });
      expect(await authorRows(), 1);
      await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
      expect(await all(), isEmpty);
      expect(await authorRows(), 0);
    });

    test('follow a rename, and keep what was read', () async {
      final id = await addFile('b.epub');
      final unread = await addFile('c.epub');
      await readAll({'b.epub': const BookDetails(title: 'Senilità')});
      await rename(id, 'x/z.epub');
      await rename(unread, 'x/a.epub');
      final books = await all();
      expect(books.map((book) => book.path), ['x/a.epub', 'x/z.epub']);
      expect(books.last.title, 'Senilità');
      expect(await store.next(), isNull, reason: 'the content is the same');
    });

    test('wait again when the file changed, and show what it said', () async {
      final id = await addFile('b.epub', modified: 5);
      await readAll({
        'b.epub': const BookDetails(title: 'Old', fingerprint: 'f'),
      });
      await change(id, const NotesCompanion(size: Value(1)));
      expect(await store.next(), isNull, reason: 'written as it was');
      expect((await all()).single.fingerprint, 'f');
      await change(id, const NotesCompanion(size: Value(2)));
      expect((await store.next())?.path, 'b.epub');
      expect(await names(), ['Old']);
      expect(
        (await all()).single.fingerprint,
        isNull,
        reason: 'it told the old content apart',
      );
      await readAll({'b.epub': const BookDetails(title: 'New')});
      await change(id, NotesCompanion(modified: Value(at(9))));
      expect((await store.next())?.modified, 9);
    });

    test('come and go as a file becomes a book, or another kind', () async {
      final id = await addFile('a.txt');
      expect(await all(), isEmpty);
      await rename(id, 'a.epub');
      await readAll({
        'a.epub': const BookDetails(
          title: 'T',
          authors: [BookAuthor('Italo Svevo')],
        ),
      });
      await rename(id, 'a.pdf');
      final book = (await all()).single;
      expect(book.kind, BookKind.pdf);
      expect(book.title, isNull, reason: 'what the EPUB said is not its own');
      expect(await authorRows(), 0);
      expect((await store.next())?.kind, BookKind.pdf);
      await rename(id, 'a.txt');
      expect(await all(), isEmpty);
    });

    test('are made for the files of an index from before them', () async {
      await addFile('a.epub', size: 3, modified: 7);
      await addFile('note.md');
      for (final statement in [
        'DROP TRIGGER shelf_books_add',
        'DROP TRIGGER shelf_books_drop',
        'DROP TRIGGER shelf_books_change',
        'DROP TABLE $shelfAuthorsTable',
        'DROP TABLE $shelfBooksTable',
      ]) {
        await db.customStatement(statement);
      }
      await addFile('b.pdf');
      await db.ensureShelfBooks();
      await db.ensureShelfBooks();
      expect(await names(), ['a', 'b']);
      final job = (await store.next())!;
      expect((job.path, job.size, job.modified), ('a.epub', 3, 7));
      await addFile('c.cbz');
      expect(await names(), ['a', 'b', 'c'], reason: 'kept from then on');
    });
  });

  group('tables from before the year and the publisher', () {
    test('get them, and the books are read once more', () async {
      await addFile('a.epub');
      await addFile('b.pdf');
      await addFile('c.cbz');
      await addFile('d.epub');
      const said = BookDetails(title: 'Said', fingerprint: 'f');
      for (var left = 3; left > 0; left--) {
        await store.write((await store.next())!, said);
      }
      // One that could not be read has nothing more to say now.
      await store.fail((await store.next())!);
      for (final statement in [
        'DROP INDEX shelf_books_year',
        'DROP INDEX shelf_books_kind_year',
        'DROP INDEX shelf_books_publisher',
        for (final column in ['year', 'year_key', 'publisher', 'publisher_key'])
          'ALTER TABLE $shelfBooksTable DROP COLUMN $column',
      ]) {
        await db.customStatement(statement);
      }

      await db.ensureShelfBooks();
      expect(await store.waiting(), 2, reason: 'an EPUB and the comic');
      final kept = await queries.byPaths(['d.epub', 'c.cbz']);
      for (final book in kept.values) {
        expect((book.title, book.fingerprint), ('Said', 'f'));
      }
      await readAll({
        'd.epub': const BookDetails(title: 'D', year: 1923, publisher: 'P'),
      });
      await db.ensureShelfBooks();
      expect(await store.waiting(), 0, reason: 'once');
      final book = (await queries.byPaths(['d.epub']))['d.epub']!;
      expect((book.year, book.publisher), (1923, 'P'));
      await addFile('e.epub');
      expect(await store.waiting(), 1, reason: 'kept from then on');
      expect((await all(ShelfBookOrder.year)).first.path, 'd.epub');
    });
  });

  test('tables from before the chapters get them, and only the EPUBs are read '
      'once more', () async {
    await addFile('a.epub');
    await addFile('b.pdf');
    await addFile('c.cbz');
    const said = BookDetails(title: 'Said', fingerprint: 'f');
    await readAll({'a.epub': said, 'b.pdf': said, 'c.cbz': said});
    await db.customStatement(
      'ALTER TABLE $shelfBooksTable DROP COLUMN chapters',
    );
    await db.ensureShelfBooks();
    expect((await store.next())!.path, 'a.epub');
    expect(await store.waiting(), 1);
    expect((await queries.byPaths(['a.epub']))['a.epub']!.title, 'Said');
    await readAll({'a.epub': const BookDetails(title: 'A', chapters: 23)});
    await db.ensureShelfBooks();
    expect(await store.waiting(), 0, reason: 'once');
    expect((await queries.byPaths(['a.epub']))['a.epub']!.chapters, 23);
  });

  test(
    'a table from before the chapter key gets it backfilled and indexed',
    () async {
      await addFile('a.epub');
      await addFile('b.epub');
      await addFile('c.pdf');
      await readAll({
        'a.epub': const BookDetails(title: 'A', chapters: 4),
        'b.epub': const BookDetails(title: 'B', chapters: 9),
      });
      for (final statement in [
        'DROP INDEX shelf_books_chapters',
        'DROP INDEX shelf_books_kind_chapters',
        'ALTER TABLE $shelfBooksTable DROP COLUMN chapters_key',
      ]) {
        await db.customStatement(statement);
      }
      await db.ensureShelfBooks();
      expect(await store.waiting(), 0, reason: 'no book had to be read again');
      expect(await names(ShelfBookOrder.chapters), ['B', 'A', 'c']);
      final plan = await db
          .customSelect(
            'EXPLAIN QUERY PLAN SELECT * FROM $shelfBooksTable '
            'ORDER BY chapters_key, title_key, id LIMIT 10',
          )
          .get();
      expect(
        plan.map((row) => row.read<String>('detail')).join('; '),
        contains('shelf_books_chapters'),
      );
    },
  );

  group('what was read', () {
    test('is kept whole', () async {
      await addFile('a.epub');
      await readAll({
        'a.epub': const BookDetails(
          title: ' La coscienza di Zeno ',
          authors: [
            BookAuthor('Italo Svevo', fileAs: 'Svevo, Italo'),
            BookAuthor('Italo Svevo'),
            BookAuthor(' '),
            BookAuthor(r'"Anna" \ Bo'),
          ],
          series: 'Classici',
          seriesIndex: '12.5',
          year: 1923,
          publisher: ' Cappelli ',
          language: 'it',
          identifier: '9788804',
          fingerprint: 'f',
        ),
      });
      final book = (await all()).single;
      expect(book.title, 'La coscienza di Zeno');
      expect(book.authors, ['Italo Svevo', r'"Anna" \ Bo']);
      expect((book.series, book.seriesIndex), ('Classici', '12.5'));
      expect((book.language, book.identifier), ('it', '9788804'));
      expect((book.year, book.publisher), (1923, 'Cappelli'));
      expect(book.fingerprint, 'f');
      expect((await queries.byPaths(['a.epub', 'gone.epub'])).keys, ['a.epub']);
    });

    test('is not written over a file that changed or went', () async {
      final id = await addFile('a.epub');
      final job = (await store.next())!;
      await change(id, const NotesCompanion(size: Value(9)));
      expect(await store.write(job, const BookDetails(title: 'x')), isFalse);
      expect(await store.fail(job), isFalse);
      expect((await store.next())?.size, 9);
      await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
      expect(await store.write(job, const BookDetails(title: 'x')), isFalse);
      expect(await authorRows(), 0);
    });

    test('a file that cannot be read waits for a change', () async {
      final id = await addFile('a.epub');
      expect(await store.fail((await store.next())!), isTrue);
      expect(await store.next(), isNull);
      expect(await store.waiting(), 0);
      expect(await names(), ['a'], reason: 'it is on the shelf all the same');
      await change(id, const NotesCompanion(size: Value(9)));
      expect(await store.waiting(), 1);
    });

    test('the newest file is read first, but for those skipped', () async {
      await addFile('old.epub', modified: 1);
      final newest = await addFile('new.epub', modified: 3);
      await addFile('mid.epub', modified: 2);
      expect((await store.next())?.path, 'new.epub');
      expect((await store.next(skip: {newest}))?.path, 'mid.epub');
    });
  });

  test('the publishers are found by a part of their name, once', () async {
    await addFile('a.epub');
    await addFile('b.epub');
    await addFile('c.epub');
    await readAll({
      'a.epub': const BookDetails(publisher: 'Éditions du Seuil'),
      'b.epub': const BookDetails(publisher: 'Einaudi'),
      'c.epub': const BookDetails(publisher: 'einaudi'),
    });
    expect(
      [for (final name in await queries.publishers()) (name.key, name.books)],
      [('editions du seuil', 1), ('einaudi', 2)],
    );
    expect(
      [for (final name in await queries.publishers(matching: 'sEU')) name.name],
      ['Éditions du Seuil'],
    );
  });

  group('the orders', () {
    setUp(() async {
      await addFile('1.epub', created: 1);
      await addFile('2.cbz', created: 2);
      await addFile('3.cbz', created: 3);
      await addFile('anon.pdf', created: 4);
      await readAll({
        '1.epub': const BookDetails(
          title: 'Zeno',
          authors: [BookAuthor('Italo Svevo')],
          chapters: 10,
        ),
        '2.cbz': const BookDetails(
          title: 'Issue B',
          authors: [BookAuthor('Zoe Abba')],
          series: 'Saga',
          seriesIndex: '10',
        ),
        '3.cbz': const BookDetails(
          title: 'Issue A',
          authors: [BookAuthor('Zoe Abba')],
          series: 'Saga',
          seriesIndex: '2',
        ),
      });
    });

    test('are the ones they say', () async {
      expect(await names(), ['anon', 'Issue A', 'Issue B', 'Zeno']);
      expect(await names(ShelfBookOrder.author), [
        'Issue A',
        'Issue B',
        'Zeno',
        'anon',
      ]);
      expect(await names(ShelfBookOrder.series), [
        'Issue A',
        'Issue B',
        'anon',
        'Zeno',
      ]);
      expect(await names(ShelfBookOrder.added), [
        'anon',
        'Issue A',
        'Issue B',
        'Zeno',
      ]);
      expect(await names(ShelfBookOrder.title, BookKind.comic), [
        'Issue A',
        'Issue B',
      ]);
    });

    test(
      'by chapters, the most first, and the books without a count last',
      () async {
        await addFile('4.epub', created: 5);
        await addFile('5.epub', created: 6);
        await readAll({
          '1.epub': const BookDetails(title: 'Zeno', chapters: 10),
          '4.epub': const BookDetails(title: 'Long', chapters: 30),
          '5.epub': const BookDetails(title: 'Short', chapters: 10),
        });
        expect(await names(ShelfBookOrder.chapters), [
          'Long',
          'Short',
          'Zeno',
          'anon',
          'Issue A',
          'Issue B',
        ]);
        expect(await namesOver(ShelfBookOrder.chapters, BookKind.epub), [
          'Zeno',
          'Short',
          'Long',
        ]);
      },
    );

    test('page by page are the same, each read from its index', () async {
      for (final order in ShelfBookOrder.values) {
        for (final kind in [null, BookKind.comic]) {
          final paged = <String>[];
          ShelfBookCursor? after;
          do {
            final page = await queries.page(
              order: order,
              where: ShelfBookWhere(kind: kind),
              after: after,
              limit: 1,
            );
            paged.addAll(page.books.map((book) => book.name));
            after = page.next;
          } while (after != null);
          expect(paged, await names(order, kind), reason: '$order $kind');
        }
      }
    });

    test('turned over, the books without what it goes by stay last', () async {
      expect(await namesOver(ShelfBookOrder.chapters), [
        'Zeno',
        ...(await names()).where((name) => name != 'Zeno'),
      ]);
      for (final order in ShelfBookOrder.values) {
        final whole = await namesOver(order);
        expect(whole.toSet(), (await names(order)).toSet(), reason: '$order');
        final paged = <String>[];
        ShelfBookCursor? after;
        do {
          final page = await queries.page(
            order: order,
            descending: !order.descending,
            after: after,
            limit: 1,
          );
          paged.addAll(page.books.map((book) => book.name));
          after = page.next;
        } while (after != null);
        expect(paged, whole, reason: '$order');
      }
    });
  });

  test('an author is ordered by the surname', () {
    String key(String name, [String? fileAs]) =>
        BookAuthor(name, fileAs: fileAs).sortKey;
    expect(key('Italo Svevo'), 'svevo italo');
    expect(key('Svevo, Italo'), 'svevo italo');
    expect(key('Ursula K. Le Guin', 'Le Guin, Ursula K.'), 'le guin ursula k.');
    expect(key('Omero'), 'omero');
    expect(key('  Émile   Zola '), 'zola emile');
  });

  test('no page sorts or reads the whole table', () async {
    for (final order in ShelfBookOrder.values) {
      for (final kind in [null, BookKind.comic]) {
        final columns = order.columns.join(', ');
        final plan = await db
            .customSelect(
              'EXPLAIN QUERY PLAN SELECT * FROM $shelfBooksTable WHERE '
              '${kind == null ? '' : 'kind = 2 AND '}'
              '($columns) > (${order.columns.map((_) => '?').join(', ')}) '
              'ORDER BY $columns LIMIT 10',
              variables: [
                for (final _ in order.columns) const Variable<String>(''),
              ],
            )
            .get();
        final text = plan.map((row) => row.read<String>('detail')).join('; ');
        expect(text, contains('SEARCH'), reason: '$order $kind: $text');
        expect(text, isNot(contains('TEMP B-TREE')), reason: '$order: $text');
      }
    }
  });

  test('nor does a page of an order turned over', () async {
    for (final order in ShelfBookOrder.values) {
      for (final kind in [null, BookKind.comic]) {
        final query = ShelfBookPageQuery(
          order: order,
          descending: !order.descending,
          where: ShelfBookWhere(kind: kind),
        );
        final after = ShelfBookCursor([for (final _ in order.columns) '']);
        for (final stretch in query.stretches(null)) {
          final (statement, variables) = query.read(
            stretch,
            after: after,
            limit: 10,
          );
          final plan = await db
              .customSelect(
                'EXPLAIN QUERY PLAN $statement',
                variables: variables,
              )
              .get();
          final text = plan.map((row) => row.read<String>('detail')).join('; ');
          final reason = '$order $kind $stretch: $text';
          expect(text, isNot(contains('SCAN')), reason: reason);
          expect(text, isNot(contains('TEMP B-TREE')), reason: reason);
        }
      }
    }
  });
}
