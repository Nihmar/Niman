// The queue that reads what the books say about themselves into the index
// (#1522): nothing until the Shelf asks, newest first, one at a time, a busy
// file tried again later, a change never lost, and a stop that is at once.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/shelf/book_author.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/book_read_failure.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/shelf/shelf_book_queue.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_shelf_timers.dart';

void main() {
  late IndexDatabase db;
  late ShelfBookStore store;
  late ShelfBookQueries queries;
  late FakeShelfTimers timers;
  late FileHolds holds;
  late DateTime now;
  late List<String> reads;
  late Map<String, Future<BookDetails> Function()> readers;
  late int written;
  late ShelfBookQueue queue;
  final root = p.join(Directory.systemTemp.path, 'library');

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

  /// A reader that answers [details] at once.
  Future<BookDetails> Function() answers(String title) =>
      () async => BookDetails(
        title: title,
        authors: [BookAuthor('By $title')],
        fingerprint: 'f-$title',
      );

  Future<String?> titleOf(String path) async =>
      (await queries.byPaths([path]))[path]?.title;

  ShelfBookQueue makeQueue({DateTime Function()? clock}) => ShelfBookQueue(
    store: store,
    root: root,
    read: (kind, path) {
      final relative = p.posix.joinAll(p.split(p.relative(path, from: root)));
      reads.add(relative);
      return (readers[relative] ?? answers(relative))();
    },
    holds: holds,
    retryAfter: const Duration(seconds: 10),
    retryAtMost: const Duration(seconds: 25),
    onWritten: () => written++,
    timer: timers.call,
    now: clock ?? () => now,
  );

  setUp(() {
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    store = ShelfBookStore(db);
    queries = ShelfBookQueries(db);
    timers = FakeShelfTimers();
    holds = FileHolds();
    now = DateTime.utc(2026, 12, 15);
    reads = [];
    readers = {};
    written = 0;
    queue = makeQueue();
    addTearDown(queue.stop);
  });

  test('does nothing before the Shelf asks, whatever the index says', () async {
    await addFile('a.epub');
    queue.changed();
    await pumpEventQueue();
    expect(reads, isEmpty);
    expect(timers.pending, isEmpty);
    expect(queue.wanted, isFalse);
    expect(await store.waiting(), 1);
  });

  test('reads what waits, the newest first, and writes it', () async {
    await addFile('old.epub', modified: 1);
    await addFile('new.pdf', modified: 3);
    await addFile('mid.cbz', modified: 2);
    queue.want();
    await queue.pass;
    expect(reads, ['new.pdf', 'mid.cbz', 'old.epub']);
    expect(await store.waiting(), 0);
    expect(await titleOf('mid.cbz'), 'mid.cbz');
    final book = (await queries.byPaths(['new.pdf']))['new.pdf']!;
    expect(book.authors, ['By new.pdf']);
    expect(book.fingerprint, 'f-new.pdf');
    expect(book.kind, BookKind.pdf);
    expect(written, 3);
    expect(timers.pending, isEmpty);
  });

  test('hands the reader the file in the library, on this platform', () async {
    await addFile('shelf/a.epub');
    String? opened;
    final own = ShelfBookQueue(
      store: store,
      root: root,
      read: (kind, path) async {
        opened = path;
        return const BookDetails();
      },
      holds: holds,
      timer: timers.call,
    )..want();
    await own.pass;
    expect(opened, p.join(root, 'shelf', 'a.epub'));
    own.stop();
  });

  test('takes a hold on the file while it is read, and lets it go', () async {
    await addFile('a.epub');
    final path = p.join(root, 'a.epub');
    final reading = Completer<BookDetails>();
    var held = 0;
    readers['a.epub'] = () {
      held = holds.holding(path).length;
      return reading.future;
    };
    queue.want();
    await pumpEventQueue();
    expect(held, 1);
    var moved = false;
    final move = holds.around([path], () async => moved = true);
    await pumpEventQueue();
    expect(moved, isFalse, reason: 'a rename waits for the read');
    reading.complete(const BookDetails(title: 'A'));
    await move;
    expect(moved, isTrue);
    await queue.pass;
    expect(holds.holding(path), isEmpty);
  });

  test(
    'records a file that cannot be read, and does not try it again',
    () async {
      await addFile('bad.epub', modified: 2);
      await addFile('good.epub', modified: 1);
      readers['bad.epub'] = () async => throw const BookUnreadable('not a zip');
      queue.want();
      await queue.pass;
      expect(reads, ['bad.epub', 'good.epub']);
      expect(await store.waiting(), 0);
      expect(await titleOf('good.epub'), 'good.epub');
      queue.changed();
      timers.fireAll();
      await queue.pass;
      expect(reads, hasLength(2), reason: 'it waits for the file to change');
      expect(timers.pending, isEmpty);
    },
  );

  test('a file that changes after it failed is read again', () async {
    final id = await addFile('bad.epub', modified: 1);
    var fixed = false;
    readers['bad.epub'] = () async => fixed
        ? const BookDetails(title: 'Fixed')
        : throw const BookUnreadable('x');
    queue.want();
    await queue.pass;
    fixed = true;
    await (db.update(db.notes)..where((t) => t.id.equals(id))).write(
      NotesCompanion(size: const Value(2), modified: Value(at(5))),
    );
    queue.changed();
    timers.fireAll();
    await queue.pass;
    expect(await titleOf('bad.epub'), 'Fixed');
  });

  group('a busy file', () {
    test('is left, the others go on, and it is tried again later', () async {
      await addFile('busy.pdf', modified: 2);
      await addFile('free.pdf', modified: 1);
      var attempts = 0;
      readers['busy.pdf'] = () async {
        if (++attempts < 3) throw const BookBusy('sharing violation');
        return const BookDetails(title: 'Busy');
      };
      queue.want();
      await queue.pass;
      expect(reads, ['busy.pdf', 'free.pdf']);
      expect(await store.waiting(), 1);
      // Nothing else waits, and the file is still tried again.
      expect(timers.delays, [const Duration(seconds: 10)]);

      now = now.add(const Duration(seconds: 10));
      timers.fireNext();
      await queue.pass;
      expect(reads, ['busy.pdf', 'free.pdf', 'busy.pdf']);
      expect(timers.delays, [const Duration(seconds: 20)], reason: 'it grows');

      now = now.add(const Duration(seconds: 20));
      timers.fireNext();
      await queue.pass;
      expect(await titleOf('busy.pdf'), 'Busy');
      expect(await store.waiting(), 0);
      expect(timers.pending, isEmpty);
    });

    test('waits at most so long', () async {
      await addFile('busy.pdf');
      readers['busy.pdf'] = () async => throw const BookBusy('held');
      queue.want();
      await queue.pass;
      final waits = <Duration>[];
      for (var i = 0; i < 4; i++) {
        waits.add(timers.delays.single);
        now = now.add(timers.delays.single);
        timers.fireNext();
        await queue.pass;
      }
      expect(waits.map((w) => w.inSeconds), [10, 20, 25, 25]);
    });

    test(
      'whose wait ends as the pass does is tried again all the same',
      () async {
        await addFile('a.epub');
        readers['a.epub'] = () async => throw const BookBusy('held');
        // Six seconds pass between any two looks at the clock: the ten the file
        // waits are over between the last look for a file and the end.
        queue = makeQueue(
          clock: () {
            final then = now;
            now = now.add(const Duration(seconds: 6));
            return then;
          },
        )..want();
        await queue.pass;
        expect(timers.delays, [Duration.zero]);
        readers.remove('a.epub');
        timers.fireNext();
        await queue.pass;
        expect(await titleOf('a.epub'), 'a.epub');
        queue.stop();
      },
    );

    test('is not read again by a change before its time', () async {
      await addFile('busy.pdf');
      await addFile('other.pdf', modified: 5);
      readers['busy.pdf'] = () async => throw const BookBusy('held');
      queue.want();
      await queue.pass;
      expect(reads, ['other.pdf', 'busy.pdf']);
      await addFile('third.pdf', modified: 9);
      queue.changed();
      timers.fireNext();
      await queue.pass;
      expect(reads.where((r) => r == 'busy.pdf'), hasLength(1));
      expect(reads.last, 'third.pdf');
      expect(timers.delays, [const Duration(seconds: 10)]);
    });

    test('is a file that is gone from the index, forgotten', () async {
      final id = await addFile('busy.pdf');
      readers['busy.pdf'] = () async => throw const BookBusy('held');
      queue.want();
      await queue.pass;
      await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
      now = now.add(const Duration(seconds: 10));
      timers.fireNext();
      await queue.pass;
      expect(timers.pending, isEmpty);
    });
  });

  test('an error in one book does not end the queue', () async {
    await addFile('boom.epub', modified: 2);
    await addFile('fine.epub', modified: 1);
    readers['boom.epub'] = () async => throw StateError('boom');
    queue.want();
    await queue.pass;
    expect(reads, ['boom.epub', 'fine.epub']);
    expect(await titleOf('fine.epub'), 'fine.epub');
    expect(timers.delays, [const Duration(seconds: 10)]);
  });

  group('a change of the index', () {
    test('while a file is read is looked at before the pass ends', () async {
      await addFile('a.epub', modified: 1);
      final reading = Completer<BookDetails>();
      readers['a.epub'] = () => reading.future;
      queue.want();
      await pumpEventQueue();
      await addFile('b.epub', modified: 2);
      queue.changed();
      expect(timers.pending, isEmpty, reason: 'the pass looks by itself');
      reading.complete(const BookDetails(title: 'A'));
      await queue.pass;
      expect(reads, ['a.epub', 'b.epub']);
      expect(await store.waiting(), 0);
      expect(timers.pending, isEmpty);
    });

    test('after the pass ended wakes it once, a moment later', () async {
      await addFile('a.epub');
      queue.want();
      await queue.pass;
      await addFile('b.epub');
      for (var i = 0; i < 5; i++) {
        queue.changed();
      }
      expect(timers.delays, [const Duration(seconds: 2)]);
      timers.fireAll();
      await queue.pass;
      expect(reads, ['a.epub', 'b.epub']);
    });
  });

  test('a file that changed while it was read is read again', () async {
    final id = await addFile('a.epub', modified: 1);
    var first = true;
    readers['a.epub'] = () async {
      if (first) {
        first = false;
        await (db.update(db.notes)..where((t) => t.id.equals(id))).write(
          NotesCompanion(size: const Value(9), modified: Value(at(7))),
        );
        return const BookDetails(title: 'Old');
      }
      return const BookDetails(title: 'New');
    };
    queue.want();
    await queue.pass;
    expect(reads, ['a.epub', 'a.epub']);
    expect(await titleOf('a.epub'), 'New');
  });

  group('stopping', () {
    test('is at once, without waiting for the file being read', () async {
      await addFile('a.epub', modified: 2);
      await addFile('b.epub', modified: 1);
      final reading = Completer<BookDetails>();
      readers['a.epub'] = () => reading.future;
      queue.want();
      await pumpEventQueue();
      queue.stop();
      await queue.pass;
      expect(queue.stopped, isTrue);
      reading.complete(const BookDetails(title: 'Late'));
      await pumpEventQueue();
      expect(reads, ['a.epub'], reason: 'nothing else is started');
      expect(await store.waiting(), 2, reason: 'and nothing is written');
      expect(written, 0);
    });

    test('keeps the hold until the file is let go of', () async {
      await addFile('a.epub');
      final path = p.join(root, 'a.epub');
      final reading = Completer<BookDetails>();
      readers['a.epub'] = () => reading.future;
      queue.want();
      await pumpEventQueue();
      queue.stop();
      await queue.pass;
      expect(holds.holding(path), hasLength(1));
      reading.complete(const BookDetails());
      await pumpEventQueue();
      expect(holds.holding(path), isEmpty);
    });

    test('cancels what it was waiting on, and asks for nothing more', () async {
      await addFile('busy.epub');
      readers['busy.epub'] = () async => throw const BookBusy('held');
      queue.want();
      await queue.pass;
      expect(timers.pending, hasLength(1));
      queue.stop();
      expect(timers.pending, isEmpty);
      queue
        ..changed()
        ..want();
      expect(timers.pending, isEmpty);
      expect(reads, ['busy.epub']);
    });

    test('while it waits to look again, does not look', () async {
      await addFile('a.epub');
      queue.want();
      await queue.pass;
      await addFile('b.epub');
      queue
        ..changed()
        ..stop();
      timers.fireAll();
      await queue.pass;
      expect(reads, ['a.epub']);
    });
  });

  test('a closed index ends the pass, and nothing throws', () async {
    await addFile('a.epub');
    await db.close();
    queue.want();
    await queue.pass;
    expect(reads, isEmpty);
  });
}
