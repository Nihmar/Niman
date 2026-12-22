// What a library offers the Shelf (#1522): nothing until it asks, the books
// made on an index from before them, a signal that is one for a run of
// changes, and a close that is at once and clean.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/shelf_books_table.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book_order.dart';

import '../fakes/fake_shelf_timers.dart';

void main() {
  late IndexDatabase db;
  late StreamController<void> index;
  late FakeShelfTimers timers;
  late List<String> reads;
  late Map<String, Completer<BookDetails>> held;
  late LibraryShelf shelf;
  late Directory root;
  late List<void> signals;
  const coalesce = Duration(milliseconds: 7);

  DateTime at(int second) => DateTime.fromMillisecondsSinceEpoch(second * 1000);

  Future<int> addFile(String path, {int modified = 0}) => db
      .into(db.notes)
      .insert(
        NotesCompanion.insert(
          path: path,
          parent: 0,
          name: path.split('/').last,
          nameKey: nameSortKey(path.split('/').last),
          isDir: false,
          size: 1,
          modified: at(modified),
          created: at(0),
        ),
      );

  Future<List<String>> titles() async => [
    for (final book in (await shelf.queries.page(
      order: ShelfBookOrder.title,
    )).books)
      '${book.title}',
  ];

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_shelf_');
    addTearDown(() => root.delete(recursive: true));
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    index = StreamController<void>.broadcast();
    addTearDown(index.close);
    timers = FakeShelfTimers();
    reads = [];
    held = {};
    signals = [];
    shelf = LibraryShelf(
      root: root.path,
      db: db,
      indexChanges: index.stream,
      read: (kind, path) {
        final name = path.split(RegExp(r'[\\/]')).last;
        reads.add(name);
        return held[name]?.future ??
            Future.value(BookDetails(title: 'T-$name'));
      },
      holds: FileHolds(),
      timer: timers.call,
      coalesce: coalesce,
    );
    addTearDown(shelf.dispose);
    shelf.changes.listen(signals.add);
  });

  /// Makes the index the way a library from before the books has it.
  Future<void> dropBooks() async {
    for (final trigger in ['add', 'drop', 'change']) {
      await db.customStatement('DROP TRIGGER shelf_books_$trigger');
    }
    await db.customStatement('DROP TABLE $shelfAuthorsTable');
    await db.customStatement('DROP TABLE $shelfBooksTable');
  }

  test('does nothing before it is asked for', () async {
    await addFile('a.epub');
    index.add(null);
    await pumpEventQueue();
    expect(reads, isEmpty);
    expect(timers.pending, isEmpty);
    expect(signals, isEmpty);
  });

  test('reads the books when it is asked, and says so when it did', () async {
    await addFile('a.epub', modified: 2);
    await addFile('b.pdf', modified: 1);
    await shelf.want();
    // The reading goes on behind the ask.
    while (reads.length < 2 || (await titles()).contains('null')) {
      await pumpEventQueue();
    }
    expect(reads, ['a.epub', 'b.pdf']);
    expect(await titles(), ['T-a.epub', 'T-b.pdf']);
    // One signal for the two rows, once the timer fires.
    expect(timers.delays, [coalesce]);
    timers.fireAll();
    await pumpEventQueue();
    expect(signals, hasLength(1));
  });

  test('makes the books itself on an index from before them', () async {
    await dropBooks();
    await addFile('old.epub');
    await shelf.want();
    while ((await titles()).contains('null') || (await titles()).isEmpty) {
      await pumpEventQueue();
    }
    expect(await titles(), ['T-old.epub']);
  });

  test('asked twice is asked once', () async {
    await addFile('a.epub');
    await Future.wait([shelf.want(), shelf.want()]);
    await shelf.want();
    while (reads.isEmpty) {
      await pumpEventQueue();
    }
    await pumpEventQueue();
    expect(reads, ['a.epub']);
  });

  test('follows the index: a change finds the book that came', () async {
    await shelf.want();
    await pumpEventQueue();
    await addFile('new.epub');
    index
      ..add(null)
      ..add(null)
      ..add(null);
    await pumpEventQueue();
    // A run of changes is one look, a moment from now.
    expect(timers.pending.where((t) => t.delay != coalesce), hasLength(1));
    timers.fireAll();
    while (reads.isEmpty) {
      await pumpEventQueue();
    }
    expect(reads, ['new.epub']);
  });

  test('the index changing is a signal to the Shelf, one for a run', () async {
    await shelf.want();
    index
      ..add(null)
      ..add(null);
    await pumpEventQueue();
    expect(timers.pending.where((t) => t.delay == coalesce), hasLength(1));
    timers.fireAll();
    await pumpEventQueue();
    expect(signals, hasLength(1));
  });

  test('a run of changes made quietly is one signal, at its end', () async {
    await shelf.want();
    timers.fireAll();
    await pumpEventQueue();
    signals.clear();
    final held = Completer<void>();
    final run = shelf.quietly(() => held.future);
    index.add(null);
    await pumpEventQueue();
    timers.fireAll();
    await pumpEventQueue();
    index.add(null);
    await pumpEventQueue();
    timers.fireAll();
    await pumpEventQueue();
    expect(signals, isEmpty);
    held.complete();
    await run;
    timers.fireAll();
    await pumpEventQueue();
    expect(signals, hasLength(1));
    // One in which nothing changed says nothing.
    await shelf.quietly(() async {});
    expect(timers.pending, isEmpty);
  });

  group('what is said of the books', () {
    final origin = BookOrigin(
      catalogId: 'home',
      entryId: 'e',
      url: 'https://books.test/e',
      at: at(1),
    );

    /// One signal comes, and only after [change].
    Future<void> announces(FutureOr<void> Function() change) async {
      timers.fireAll();
      await pumpEventQueue();
      signals.clear();
      await change();
      await pumpEventQueue();
      timers.fireAll();
      await pumpEventQueue();
      expect(signals, hasLength(1));
    }

    test('is a signal when a reader writes a place down', () async {
      await addFile('a.epub');
      await shelf.want();
      Future<int?> reading() async =>
          (await shelf.grid.counts()).states[ShelfReadState.reading];
      expect(await reading(), 0);
      await announces(() async {
        await File('${root.path}/.niman/reading.json').create(recursive: true);
        await File('${root.path}/.niman/reading.json').writeAsString(
          '{"a.epub": {"page": 2, "at": "2026-12-01T00:00:00Z", '
          '"progress": 0.5}}',
        );
        ReadingProgress.written.value++;
      });
      // And the grid does not answer from what it read before.
      expect(await reading(), 1);
    });

    test('is a signal when an origin is recorded, in this library', () async {
      await shelf.want();
      await announces(() => BookOrigins(root.path).record('a.epub', origin));
      final other = await Directory.systemTemp.createTemp('niman_other_');
      addTearDown(() => other.delete(recursive: true));
      signals.clear();
      await BookOrigins(other.path).record('a.epub', origin);
      await pumpEventQueue();
      timers.fireAll();
      await pumpEventQueue();
      expect(signals, isEmpty);
    });

    test('is a signal when the sync brings either file', () async {
      final sync = StreamController<Set<String>>.broadcast();
      addTearDown(sync.close);
      shelf.followSync(sync.stream);
      await shelf.want();
      for (final path in [ReadingPositions.filePath, BookOrigins.filePath]) {
        await announces(() => sync.add({'x.md', path}));
      }
      signals.clear();
      sync.add({'x.md'});
      await pumpEventQueue();
      timers.fireAll();
      await pumpEventQueue();
      expect(signals, isEmpty);
      shelf.dispose();
      expect(sync.hasListener, isFalse);
    });
  });

  group('closing', () {
    test('while a book is read is at once, and nothing is written', () async {
      await addFile('slow.epub');
      held['slow.epub'] = Completer<BookDetails>();
      await shelf.want();
      while (reads.isEmpty) {
        await pumpEventQueue();
      }
      shelf.dispose();
      held['slow.epub']!.complete(const BookDetails(title: 'Late'));
      await pumpEventQueue();
      expect(
        (await shelf.queries.page(order: ShelfBookOrder.title))
            .books
            .single
            .title,
        isNull,
      );
      expect(shelf.isDisposed, isTrue);
      expect(timers.pending, isEmpty);
    });

    test(
      'ends what it listens to, and what is asked after is nothing',
      () async {
        final ended = Completer<void>();
        shelf.changes.listen((_) {}, onDone: ended.complete);
        shelf.dispose();
        await ended.future;
        await addFile('late.epub');
        index.add(null);
        await shelf.want();
        await pumpEventQueue();
        expect(reads, isEmpty);
        expect(timers.pending, isEmpty);
        shelf.dispose();
      },
    );
  });
}
