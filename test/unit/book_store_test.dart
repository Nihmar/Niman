// The books' index (#1510): its rows, and every change of it as one
// transaction: a file's parts, its row and its place in the queue move
// together or not at all.
import 'dart:io';

import 'package:drift/drift.dart'
    show
        ApplyInterceptor,
        BatchedStatements,
        QueryExecutor,
        QueryInterceptor,
        Variable,
        driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/db/index_columns.dart';
import 'package:niman/src/search/books/book_columns.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

/// Fails the write of a part's words while [failing] is set: the process that
/// dies between the rows of a book.
final class _Dying extends QueryInterceptor {
  bool failing = false;

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) {
    if (failing &&
        statements.statements.any((s) => s.contains('INSERT INTO parts_fts'))) {
      throw StateError('killed here');
    }
    return executor.runBatched(statements);
  }
}

ShelfFile _file(
  String path, {
  int size = 100,
  int modified = 1000,
  int created = 900,
}) => (path: path, size: size, modified: modified, created: created);

BookExtract _read(List<String> texts, {Set<StemLanguage> library = const {}}) {
  final stemmers = bookStemmers(null, library);
  return BookExtract(
    parts: [
      for (final (i, text) in texts.indexed)
        bookPartRow(
          place: 'page=${i + 1}',
          label: '${i + 1}',
          text: text,
          stemmers: stemmers,
        ),
    ],
    signature: BookStore.expectedStems(null, library),
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late BookIndexDatabase db;
  late _Dying dying;
  late BookStore store;

  setUp(() {
    dying = _Dying();
    db = BookIndexDatabase(NativeDatabase.memory().interceptWith(dying));
    store = BookStore(db);
  });

  tearDown(() => db.close());

  Future<List<int>> parts(String expression) async => [
    for (final row
        in await db
            .customSelect(
              'SELECT rowid AS id FROM parts_fts WHERE parts_fts MATCH ? '
              'ORDER BY rowid',
              variables: [Variable<String>(expression)],
            )
            .get())
      row.read<int>('id'),
  ];

  test('new files wait, the newest first, and a read replaces nothing it '
      'should not', () async {
    final change = await store.reconcile([
      _file('a.pdf', modified: 100),
      _file('Docs/b.epub', modified: 300),
      _file('c.pdf', modified: 200),
    ]);
    expect(change.added, 3);
    expect((await store.next())!.path, 'Docs/b.epub');
    final counts = await store.counts();
    expect((counts.waiting, counts.total), (3, 3));
    // The same shelf again changes nothing.
    expect(
      (await store.reconcile([
        _file('a.pdf', modified: 100),
        _file('Docs/b.epub', modified: 300),
        _file('c.pdf', modified: 200),
      ])).any,
      isFalse,
    );
  });

  test('what is read is found by its words, and by its stems', () async {
    await store.reconcile([_file('a.pdf')]);
    final job = (await store.next())!;
    final extract = _read(
      ['Le case del paese sono vecchie', 'Il treno parte alle sette'],
      library: {StemLanguage.italian},
    );
    expect(await store.write(job, extract), isTrue);
    expect(await store.next(), isNull);
    final counts = await store.counts();
    expect((counts.read, counts.parts), (1, 2));
    expect(await parts('"treno"'), [2]);
    expect(await parts('"paese"'), [1]);
    // A stem of `case` is `cas`: the stem table holds it, the words do not.
    final stems = await db
        .customSelect(
          'SELECT rowid AS id FROM part_stems_fts '
          "WHERE part_stems_fts MATCH '\"cas\"'",
        )
        .get();
    expect([for (final r in stems) r.read<int>('id')], [1]);
  });

  test('the columns are those a note is made with', () {
    const text = 'Le case del paese 今日は天気 sono vecchie';
    final row = bookPartRow(
      place: 'page=1',
      label: '1',
      text: text,
      stemmers: bookStemmers(null, {StemLanguage.italian}),
    );
    final note = IndexColumns.of(
      title: '',
      aliases: const [],
      headings: const [],
      tags: const [],
      text: text,
      library: {StemLanguage.italian},
    );
    expect(row.body, note.body);
    expect(row.stems, note.stems!.body);
    expect(row.body, contains('天気'));
  });

  test('a read of a file that changed meanwhile writes nothing', () async {
    await store.reconcile([_file('a.pdf')]);
    final job = (await store.next())!;
    // The file changed, and the index heard of it, while it was being read.
    await store.reconcile([_file('a.pdf', size: 200, modified: 2000)]);
    expect(await store.write(job, _read(['old text'])), isFalse);
    expect(await parts('"old"'), isEmpty);
    expect((await store.counts()).waiting, 1);
    // The job of the new file writes.
    final again = (await store.next())!;
    expect(again.size, 200);
    expect(await store.write(again, _read(['new text'])), isTrue);
    expect(await parts('"new"'), hasLength(1));
  });

  test('a file read twice, or forgotten meanwhile, writes once', () async {
    await store.reconcile([_file('a.pdf')]);
    final job = (await store.next())!;
    expect(await store.write(job, _read(['one'])), isTrue);
    // A second read of the same job finds the row read already.
    expect(await store.write(job, _read(['two'])), isFalse);
    expect(await parts('"two"'), isEmpty);
    // The file is deleted while another read is under way.
    await store.reconcile([_file('b.pdf')]);
    final other = (await store.next())!;
    await store.reconcile(const []);
    expect(await store.write(other, _read(['three'])), isFalse);
    expect((await store.counts()).total, 0);
    expect(await parts('"one"'), isEmpty);
  });

  test('a write killed in the middle leaves the book as it was', () async {
    await store.reconcile([_file('a.pdf')]);
    final job = (await store.next())!;
    dying.failing = true;
    await expectLater(
      store.write(job, _read(['one', 'two'])),
      throwsA(anything),
    );
    dying.failing = false;
    expect((await store.counts()).waiting, 1);
    expect(await parts('"one"'), isEmpty);
    final rows = await db.customSelect('SELECT id FROM book_parts').get();
    expect(rows, isEmpty);
    // And it can be read afterwards.
    expect(await store.write(job, _read(['one'])), isTrue);
  });

  test('a read again killed in the middle keeps the parts it had', () async {
    final it = {StemLanguage.italian};
    await store.reconcile([_file('a.pdf')], library: it);
    await store.write((await store.next())!, _read(['uno'], library: it));
    await store.reconcile([_file('a.pdf')], library: {StemLanguage.english});
    final job = (await store.next())!;
    dying.failing = true;
    await expectLater(store.write(job, _read(['due'])), throwsA(anything));
    dying.failing = false;
    expect(await parts('"uno"'), [1]);
    expect(await parts('"due"'), isEmpty);
    expect((await store.counts()).waiting, 1);
  });

  test('a move keeps the rows, a change drops the parts, a delete takes '
      'them', () async {
    await store.reconcile([
      _file('a.pdf', size: 10),
      _file('b.pdf', size: 20, modified: 2000),
      _file('c.pdf', size: 30, modified: 3000),
    ]);
    for (var i = 0; i < 3; i++) {
      final job = (await store.next())!;
      expect(await store.write(job, _read(['word${job.size}'])), isTrue);
    }
    final change = await store.reconcile([
      // a moved into a folder.
      _file('Moved/a.pdf', size: 10),
      // b changed.
      _file('b.pdf', size: 21, modified: 2100),
      // c is gone.
    ]);
    expect(
      (change.moved, change.changed, change.removed, change.added),
      (1, 1, 1, 0),
    );
    expect(await parts('"word10"'), hasLength(1));
    expect(await parts('"word20"'), isEmpty);
    expect(await parts('"word30"'), isEmpty);
    final counts = await store.counts();
    expect((counts.read, counts.waiting), (1, 1));
    final path = await db
        .customSelect('SELECT path FROM books WHERE state = 1')
        .getSingle();
    expect(path.read<String>('path'), 'Moved/a.pdf');
  });

  test('a file that failed is not tried again until it changes', () async {
    await store.reconcile([_file('a.pdf')]);
    final job = (await store.next())!;
    expect(await store.settle(job, BookState.failed), isTrue);
    for (var i = 0; i < 3; i++) {
      expect((await store.reconcile([_file('a.pdf')])).any, isFalse);
      expect(await store.next(), isNull);
    }
    expect((await store.counts()).failed, 1);
    await store.reconcile([_file('a.pdf', modified: 5000)]);
    expect((await store.next())!.modified, 5000);
  });

  test('a change of the library languages reads the books again, keeping '
      'their parts meanwhile', () async {
    final it = {StemLanguage.italian};
    await store.reconcile([_file('a.pdf')], library: it);
    final job = (await store.next())!;
    await store.write(job, _read(['le case'], library: it));
    expect((await store.reconcile([_file('a.pdf')], library: it)).any, isFalse);
    final change = await store.reconcile(
      [_file('a.pdf')],
      library: {StemLanguage.english},
    );
    expect(change.restemmed, 1);
    expect((await store.counts()).waiting, 1);
    expect(await parts('"case"'), [1]);
  });

  test('a file whose own language is stemmed in it, whatever the library '
      'says', () async {
    await store.reconcile([_file('a.epub')], library: {StemLanguage.italian});
    final job = (await store.next())!;
    final stemmers = bookStemmers('en', {StemLanguage.italian});
    await store.write(
      job,
      BookExtract(
        parts: [
          bookPartRow(
            place: 'p',
            label: '',
            text: 'running',
            stemmers: stemmers,
          ),
        ],
        language: 'en',
        signature: BookStore.expectedStems('en', {StemLanguage.italian}),
      ),
    );
    // The library's languages change; the book is in English still.
    final change = await store.reconcile(
      [_file('a.epub')],
      library: {StemLanguage.french},
    );
    expect(change.restemmed, 0);
  });

  test('a file written at another version is wiped and read again', () async {
    final dir = Directory.systemTemp.createTempSync('niman_books_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'books.db'));
    var first = BookIndexDatabase(NativeDatabase(file));
    await BookStore(first).reconcile([_file('a.pdf')]);
    await first.customStatement('PRAGMA user_version = 5');
    await first.close();
    first = BookIndexDatabase(NativeDatabase(file));
    addTearDown(first.close);
    expect((await BookStore(first).counts()).total, 0);
    final version = await first.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), bookIndexVersion);
  });
}
