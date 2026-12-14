// The queue that reads the shelf into the books' index (#1510): one file at a
// time, newest first, resumable from the rows, following the index's changes,
// and stopped at once.
import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/search/books/book_columns.dart';
import 'package:niman/src/search/books/book_queue.dart';
import 'package:niman/src/search/books/book_reader.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

ShelfFile _file(String path, {int size = 10, int modified = 100}) =>
    (path: path, size: size, modified: modified, created: modified);

BookExtract _text(String text) => BookExtract(
  parts: [
    bookPartRow(place: 'page=1', label: '1', text: text, stemmers: const []),
  ],
);

/// A shelf the test edits and a reader it scripts.
final class _Bench {
  new() {
    db = BookIndexDatabase(NativeDatabase.memory());
    store = BookStore(db);
  }

  late final BookIndexDatabase db;
  late final BookStore store;
  List<ShelfFile> files = [];
  final List<String> reads = [];
  int running = 0;
  int mostRunning = 0;

  /// What reading a path does; by default it makes a part of its own name.
  Future<BookExtract> Function(BookJob job, bool Function() stopped)? script;

  Future<BookExtract> read(
    BookJob job,
    Set<StemLanguage> library, {
    bool Function()? stopped,
  }) async {
    running++;
    if (running > mostRunning) mostRunning = running;
    reads.add(job.path);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      final scripted = script;
      if (scripted != null) return await scripted(job, stopped ?? () => false);
      return _text('words of ${job.path}');
    } finally {
      running--;
    }
  }

  BookQueue queue({
    FileHolds? holds,
    Duration settle = Duration.zero,
    Duration retry = const Duration(minutes: 1),
  }) => BookQueue(
    store: store,
    read: read,
    shelf: () async => files,
    languages: () => const {},
    root: 'root',
    holds: holds ?? FileHolds(),
    settle: settle,
    retry: retry,
  );

  Future<void> idle(BookQueue queue) async {
    for (var i = 0; i < 400; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final counts = queue.progress.value;
      if (counts != null && counts.waiting == 0 && queue.isIdle) return;
    }
    fail('the queue did not go idle');
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late _Bench bench;

  setUp(() => bench = _Bench());
  tearDown(() => bench.db.close());

  test('reads the newest file first, one at a time', () async {
    bench.files = [
      _file('old.pdf'),
      _file('new.epub', modified: 300),
      _file('mid.pdf', modified: 200),
    ];
    final queue = bench.queue()..start();
    await bench.idle(queue);
    expect(bench.reads, ['new.epub', 'mid.pdf', 'old.pdf']);
    expect(bench.mostRunning, 1);
    final counts = queue.progress.value!;
    expect((counts.read, counts.total, counts.parts), (3, 3, 3));
    await queue.stop();
  });

  test('follows the index: a new file, a moved one, a deleted one', () async {
    bench.files = [_file('a.pdf'), _file('b.pdf', modified: 200)];
    final queue = bench.queue()..start();
    await bench.idle(queue);
    expect(bench.reads, ['b.pdf', 'a.pdf']);
    bench.files = [
      // a moved into a folder: its rows are kept, it is not read again.
      _file('Docs/a.pdf'),
      // b is gone; c is new.
      _file('c.epub', modified: 400),
    ];
    queue.changed();
    await bench.idle(queue);
    expect(bench.reads, ['b.pdf', 'a.pdf', 'c.epub']);
    final counts = queue.progress.value!;
    expect((counts.read, counts.total), (2, 2));
    await queue.stop();
  });

  test('a file that changes during its read is read again, and the read '
      'that began before writes nothing', () async {
    bench.files = [_file('a.pdf')];
    final first = Completer<void>();
    var calls = 0;
    bench.script = (job, stopped) async {
      calls++;
      if (calls == 1) {
        // The index hears of the change while the first read is under way.
        bench.files = [_file('a.pdf', size: 99, modified: 200)];
        await first.future;
        return _text('old words');
      }
      return _text('new words');
    };
    final queue = bench.queue()..start();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    queue.changed();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    first.complete();
    await bench.idle(queue);
    expect(calls, 2);
    final rows = await bench.db
        .customSelect(
          "SELECT rowid FROM parts_fts WHERE parts_fts MATCH '\"old\"'",
        )
        .get();
    expect(rows, isEmpty);
    final fresh = await bench.db
        .customSelect(
          "SELECT rowid FROM parts_fts WHERE parts_fts MATCH '\"new\"'",
        )
        .get();
    expect(fresh, hasLength(1));
    await queue.stop();
  });

  test('stopped, it answers at once and a late read writes nothing', () async {
    bench.files = [_file('a.pdf'), _file('b.pdf', modified: 50)];
    final hang = Completer<BookExtract>();
    bench.script = (job, stopped) => hang.future;
    final queue = bench.queue()..start();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final clock = Stopwatch()..start();
    await queue.stop();
    expect(clock.elapsedMilliseconds, lessThan(500));
    expect(queue.stopped, isTrue);
    // The read that was left behind lands after the stop: nothing is written,
    // and the second file was never started.
    hang.complete(_text('too late'));
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect((await bench.store.counts()).read, 0);
    expect(bench.reads, ['a.pdf']);
  });

  test('resumes from the rows: what was read is not read again', () async {
    bench.files = [
      _file('a.pdf', modified: 300),
      _file('b.pdf', modified: 200),
      _file('c.pdf'),
    ];
    var seen = 0;
    final gate = Completer<void>();
    bench.script = (job, stopped) async {
      if (++seen == 2) await gate.future;
      return _text('words of ${job.path}');
    };
    final first = bench.queue()..start();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await first.stop();
    expect((await bench.store.counts()).read, 1);
    // The next open: a queue over the same rows.
    bench.script = null;
    bench.reads.clear();
    final second = bench.queue()..start();
    await bench.idle(second);
    expect(bench.reads, ['b.pdf', 'c.pdf']);
    await second.stop();
  });

  test('a file that cannot be read is recorded and never retried until it '
      'changes', () async {
    bench
      ..files = [_file('bad.pdf'), _file('good.pdf', modified: 50)]
      ..script = (job, stopped) async {
        if (job.path == 'bad.pdf') throw const BookUnreadable('damaged');
        return _text('fine');
      };
    final first = bench.queue()..start();
    await bench.idle(first);
    await first.stop();
    final counts = await bench.store.counts();
    expect((counts.read, counts.failed), (1, 1));
    // Three opens later it is still not read, and nothing else is.
    for (var i = 0; i < 3; i++) {
      bench.reads.clear();
      final again = bench.queue()..start();
      await bench.idle(again);
      await again.stop();
      expect(bench.reads, isEmpty);
    }
    bench
      ..files = [
        _file('bad.pdf', size: 11, modified: 500),
        _file('good.pdf', modified: 50),
      ]
      ..script = null;
    final after = bench.queue()..start();
    await bench.idle(after);
    expect(bench.reads, ['bad.pdf']);
    await after.stop();
  });

  test('a busy file waits, and is tried again when its time is up', () async {
    bench.files = [_file('a.pdf'), _file('b.pdf', modified: 50)];
    var busy = true;
    bench.script = (job, stopped) async {
      if (job.path == 'a.pdf' && busy) throw const BookBusy('locked');
      return _text('ok ${job.path}');
    };
    final queue = bench.queue(retry: const Duration(milliseconds: 80))..start();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    // b was read behind it, and a is recorded as nothing.
    expect(bench.reads, ['a.pdf', 'b.pdf']);
    expect((await bench.store.counts()).failed, 0);
    busy = false;
    await Future<void>.delayed(const Duration(milliseconds: 120));
    queue.changed();
    await bench.idle(queue);
    expect(bench.reads.where((r) => r == 'a.pdf'), hasLength(2));
    expect((await bench.store.counts()).read, 2);
    await queue.stop();
  });

  test('a view that holds the file lets the read go when asked', () async {
    final holds = FileHolds();
    bench.files = [_file('a.pdf')];
    final started = Completer<void>();
    var interrupted = false;
    bench.script = (job, stopped) async {
      started.complete();
      while (!stopped()) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      interrupted = true;
      throw const BookBusy('held');
    };
    final queue = bench.queue(holds: holds)..start();
    await started.future;
    var renamed = false;
    await holds.around([p.join('root', 'a.pdf')], () async {
      // The read has let the file go by the time the operation runs.
      expect(interrupted, isTrue);
      renamed = true;
    });
    expect(renamed, isTrue);
    expect((await bench.store.counts()).failed, 0);
    await queue.stop();
  });

  test(
    'two libraries have a queue each, and neither hears the other',
    () async {
      final other = _Bench();
      addTearDown(other.db.close);
      bench.files = [_file('a.pdf')];
      other.files = [_file('x.pdf'), _file('y.pdf', modified: 50)];
      final first = bench.queue()..start();
      final second = other.queue()..start();
      await bench.idle(first);
      await other.idle(second);
      expect(first.progress.value!.total, 1);
      expect(second.progress.value!.total, 2);
      await first.stop();
      await second.stop();
      expect(other.reads, ['x.pdf', 'y.pdf']);
    },
  );
}
