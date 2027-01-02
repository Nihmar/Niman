// The books a library has twice: which ones look alike by what the index holds
// of them, and the search over a real index and real files.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/shelf/book_author.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_fingerprint.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/duplicates/book_duplicates.dart';
import 'package:niman/src/shelf/duplicates/book_likeness.dart';
import 'package:niman/src/shelf/duplicates/dismissed_books.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:niman/src/sync/reconcile.dart';
import 'package:niman/src/sync/state_file_merge.dart';
import 'package:path/path.dart' as p;

void main() {
  group('alike', () {
    var id = 0;
    setUp(() => id = 0);

    BookTraits book(
      String path, {
      String? title,
      List<String>? authors,
      String? place,
      String? language,
      String? identifier,
      String? content,
    }) => (
      id: ++id,
      kind: BookKind.of(path)!,
      path: path,
      title: title,
      authors: authors == null ? null : jsonEncode(authors),
      seriesIndex: place,
      language: language,
      identifier: identifier,
      content: content,
    );

    /// The one group of [books], all of them, and what it is; null for none.
    BookLikeness? of(
      List<BookTraits> books, {
      List<Set<int>> apart = const [],
    }) {
      final groups = findAlike(books, apart: apart);
      if (groups.isEmpty) return null;
      expect(groups, hasLength(1));
      expect(groups.single.ids.toSet(), {for (final book in books) book.id});
      return groups.single.likeness;
    }

    test('by content, whatever the files are called', () {
      expect(
        of([book('a.epub', content: 'x'), book('B/b.epub', content: 'x')]),
        BookLikeness.identical,
      );
      expect(
        of([book('a.epub', content: 'x'), book('B/b.epub', content: 'y')]),
        isNull,
      );
    });

    test('by identifier: an ISBN in ten digits or thirteen, a scheme or '
        'none', () {
      for (final (one, other) in [
        ('9780306406157', '0306406152'),
        ('978-0-306-40615-7', 'urn:isbn:9780306406157'),
        (
          'urn:uuid:8D2B6C1E-0f3a-4f0e-9c57-1b2a3c4d5e6f',
          '8d2b6c1e-0f3a-4f0e-9c57-1b2a3c4d5e6f',
        ),
      ]) {
        expect(
          of([
            book('a.epub', title: 'One', identifier: one),
            book('b.epub', title: 'Another', identifier: other),
          ]),
          BookLikeness.identifier,
          reason: '$one $other',
        );
      }
    });

    test('an identifier that tells no book apart makes no group', () {
      for (final empty in [
        '',
        '1234',
        'bookid',
        'urn:uuid:00000000-0000-0000-0000-000000000000',
      ]) {
        expect(
          of([
            book('a.epub', title: 'One', identifier: empty),
            book('b.epub', title: 'Another', identifier: empty),
          ]),
          isNull,
          reason: empty,
        );
      }
    });

    test('by title and author, however they are written', () {
      expect(
        of([
          book('a.epub', title: 'The Café', authors: ['J.K. Rowling']),
          book('b.epub', title: 'the cafe', authors: ['ROWLING, J. K.']),
          book('c.pdf', title: 'The  café!', authors: ['X', 'J K Rowling']),
        ]),
        BookLikeness.title,
      );
      expect(
        of([
          book('a.epub', title: 'Dune', authors: ['Frank Herbert']),
          book('b.epub', title: 'Dune', authors: ['Brian Herbert']),
        ]),
        isNull,
      );
    });

    test("a file's name speaks for it, when another book says the same "
        'words', () {
      expect(
        of([
          book('a.epub', title: 'Dune', authors: ['Frank Herbert']),
          book('B/Frank Herbert - Dune.pdf'),
          book('C/Dune (Frank Herbert).pdf'),
        ]),
        BookLikeness.title,
      );
      expect(of([book('A/slides.pdf'), book('B/slides.pdf')]), isNull);
    });

    test('two volumes, and two languages, are two books', () {
      BookTraits saga(String path, {String? place, String? language}) => book(
        path,
        title: 'Saga',
        authors: ['Ann'],
        place: place,
        language: language,
      );
      expect(
        of([saga('a.epub', place: '1'), saga('b.epub', place: '2')]),
        null,
      );
      expect(
        of([saga('a.epub', place: '1'), saga('b.epub', place: '1.0')]),
        BookLikeness.title,
      );
      expect(
        of([saga('a.epub', language: 'en'), saga('b.epub', language: 'it')]),
        isNull,
      );
      for (final same in ['en-US', 'UND', 'eng', null]) {
        expect(
          of([saga('a.epub', language: 'en'), saga('b.epub', language: same)]),
          BookLikeness.title,
          reason: '$same',
        );
      }
    });

    test('books set aside are no group, until a third comes', () {
      final books = [
        book('a.epub', content: 'x'),
        book('b.epub', content: 'x'),
      ];
      expect(
        of(
          books,
          apart: [
            {1, 2},
          ],
        ),
        isNull,
      );
      expect(
        of(
          [...books, book('c.epub', content: 'x')],
          apart: [
            {1, 2},
          ],
        ),
        BookLikeness.identical,
      );
    });
  });

  group('the search', () {
    late Directory root;
    late IndexDatabase db;
    late Indexer indexer;
    late LibraryShelf shelf;

    File file(String path) => File(p.joinAll([root.path, ...path.split('/')]));

    void write(String path, String text) => file(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);

    setUp(() async {
      root = await Directory.systemTemp.createTemp('niman_book_twice_');
      db = IndexDatabase(NativeDatabase.memory());
      indexer = Indexer(db);
      shelf = LibraryShelf(
        root: root.path,
        db: db,
        indexChanges: const Stream.empty(),
        holds: FileHolds(),
      );
    });

    tearDown(() async {
      shelf.dispose();
      await indexer.close();
      await db.close();
      await root.delete(recursive: true);
    });

    /// Indexes the library, its books read as [details] has them.
    Future<void> scan(Map<String, BookDetails> details) async {
      await indexer.fullScan(root.path);
      final store = ShelfBookStore(db);
      for (
        var job = await store.next();
        job != null;
        job = await store.next()
      ) {
        final said = details[job.path];
        // The others wait on.
        if (said == null) break;
        await store.write(
          job,
          BookDetails(
            title: said.title,
            authors: said.authors,
            fingerprint: await bookFingerprint(file(job.path).path),
          ),
        );
      }
    }

    Future<BookDuplicatesFound> find() async =>
        (await shelf.duplicates.find(stop: DuplicateStop()))!;

    List<(BookLikeness, String)> shown(BookDuplicatesFound found) => [
      for (final group in found.groups)
        (group.likeness, [for (final book in group.books) book.path].join(' ')),
    ];

    const dune = BookDetails(
      title: 'Dune',
      authors: [BookAuthor('Frank Herbert')],
    );

    test('puts the identical first, and in a group the one more was made '
        'of', () async {
      write('Books/dune.epub', 'dune');
      write('New/dune-copy.epub', 'dune');
      write('Books/emma.epub', 'emma');
      write('Books/emma.pdf', 'emma, in pages');
      write('alone.epub', 'alone');
      write(
        'Notes/Dune.md',
        '---\nannotates: "[[New/dune-copy.epub]]"\nrating: 4\n---\n\n'
            '> [!quote] [[New/dune-copy.epub#page=2|p. 2]]\n> Spice.\n',
      );
      write(
        '.niman/reading.json',
        jsonEncode({
          'Books/emma.pdf': {
            'page': 2,
            'at': '2026-12-01T00:00:00Z',
            'progress': 0.4,
          },
        }),
      );
      const emma = BookDetails(
        title: 'Emma',
        authors: [BookAuthor('Jane Austen')],
      );
      await scan({
        'Books/dune.epub': dune,
        'New/dune-copy.epub': dune,
        'Books/emma.epub': emma,
        'Books/emma.pdf': emma,
        'alone.epub': const BookDetails(title: 'Alone'),
      });
      final found = await find();
      expect(shown(found), [
        (BookLikeness.identical, 'New/dune-copy.epub Books/dune.epub'),
        (BookLikeness.title, 'Books/emma.pdf Books/emma.epub'),
      ]);
      expect(found.waiting, 0);
      final [first, second] = found.groups.first.books;
      expect(first.item.rating, 4);
      expect((first.noted, second.noted), (true, false));
      expect(first.file.uses, 1);
      expect(first.isSameAs(second), isTrue);
      final [pdf, epub] = found.groups.last.books;
      expect(pdf.isSameAs(epub), isFalse);
      expect(pdf.losesPlaceTo(epub), isTrue);
      expect(epub.losesPlaceTo(pdf), isFalse);
    });

    test('a group set aside stays so when a book is renamed or written '
        'again, and comes back when it is asked for', () async {
      write('a.epub', 'one');
      write('b.epub', 'another');
      await scan({'a.epub': dune, 'b.epub': dune});
      final key = await shelf.duplicates.setAside((await find()).groups.single);

      file('a.epub').renameSync(file('moved.epub').path);
      write('b.epub', 'another, with its details changed');
      await scan({'moved.epub': dune, 'b.epub': dune});
      var found = await find();
      expect(found.groups, isEmpty);
      expect(
        {for (final book in found.aside.single.books) book.path},
        {'moved.epub', 'b.epub'},
      );

      await shelf.duplicates.takeBack(key!);
      found = await find();
      expect(found.groups, hasLength(1));
      expect(found.aside, isEmpty);
    });

    test('says how many books wait to be read, and stops when asked', () async {
      write('a.epub', 'one');
      write('b.epub', 'one');
      await scan(const {});
      final found = await find();
      expect(found.groups, isEmpty);
      expect(found.waiting, 2);
      expect(await shelf.duplicates.find(stop: DuplicateStop()..ask()), isNull);
    });

    test('what two devices set aside is merged by the sync', () async {
      expect(libraryStateFiles, contains(DismissedBooks.filePath));
      final sides = <String>[];
      for (final name in ['one', 'two']) {
        final side = p.join(root.path, name);
        await DismissedBooks(side).add([
          (path: '$name.epub', fingerprint: null),
          (path: '$name.pdf', fingerprint: 'f'),
        ]);
        sides.add(p.join(side, DismissedBooks.filePath));
      }
      final merged = await mergeStateFiles(
        DismissedBooks.filePath,
        base: null,
        local: sides[0],
        remote: sides[1],
      );
      expect(jsonDecode(merged.text!), hasLength(2));
    });
  });
}
