// The queue that reads the shelf into the books' index (#1510): one file at a
// time, newest first, resumable from the rows, following the index's changes,
// and stopped at once. Nothing here waits for a time to pass: the tests wait
// for the queue's own events (its progress, the reads it makes, the timers it
// sets, which they hold and fire).
import 'dart:async';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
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

/// A timer the test holds: it fires when the test says so.
final class _HeldTimer implements Timer {
  new(this.wait, this._fire);

  final Duration wait;
  final void Function() _fire;
  bool cancelled = false;
  bool fired = false;

  void fire() {
    fired = true;
    _fire();
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled && !fired;

  @override
  int get tick => 0;
}

/// A shelf the test edits and a reader it scripts.
final class _Bench {
  new() {
    db = BookIndexDatabase(NativeDatabase.memory());
    store = BookStore(db);
  }

  late final BookIndexDatabase db;
  late final BookStore store;
  List<ShelfFile> files = [];

  /// Listing the shelf fails while it is set.
  bool shelfFails = false;
  final List<String> reads = [];
  int running = 0;
  int mostRunning = 0;

  /// Counts the reads that were started, for a test to wait on.
  final ValueNotifier<int> started = ValueNotifier(0);

  /// The timers the queue made, in order.
  final List<_HeldTimer> timers = [];
  final ValueNotifier<int> timersMade = ValueNotifier(0);

  /// The clock a queue with held timers reads.
  DateTime clock = DateTime(2026, 12, 17);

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
    started.value = reads.length;
    try {
      // A turn of the event loop, so that two reads at once would overlap.
      await Future<void>.value();
      final scripted = script;
      if (scripted != null) return await scripted(job, stopped ?? () => false);
      return _text('words of ${job.path}');
    } finally {
      running--;
    }
  }

  BookQueue queue({
    FileHolds? holds,
    Duration retry = const Duration(minutes: 1),
    Duration longestRetry = const Duration(hours: 1),
    Duration settle = Duration.zero,
    bool held = false,
  }) => BookQueue(
    store: store,
    read: read,
    shelf: () async => shelfFails ? throw StateError('no shelf') : files,
    languages: () => const {},
    root: 'root',
    holds: holds ?? FileHolds(),
    settle: settle,
    retry: retry,
    longestRetry: longestRetry,
    now: held ? () => clock : null,
    timer: held
        ? (wait, fire) {
            final timer = _HeldTimer(wait, fire);
            timers.add(timer);
            timersMade.value = timers.length;
            return timer;
          }
        : null,
  );

  /// Fires the last timer the queue made, the clock having reached it.
  void fireLast() {
    final timer = timers.last;
    clock = clock.add(timer.wait);
    timer.fire();
  }
}

/// Completes when [done] is true, now or when [source] next notifies.
Future<void> when(Listenable source, bool Function() done) {
  if (done()) return Future<void>.value();
  final completer = Completer<void>();
  void check() {
    if (!completer.isCompleted && done()) {
      source.removeListener(check);
      completer.complete();
    }
  }

  source.addListener(check);
  // A ceiling, for a queue that never gets there: not a time anything waits.
  return completer.future.timeout(const Duration(minutes: 2));
}

Future<void> counted(BookQueue queue, bool Function(BookCounts) done) => when(
  queue.progress,
  () => queue.progress.value != null && done(queue.progress.value!),
);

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
    await counted(queue, (c) => c.read == 3);
    expect(bench.reads, ['new.epub', 'mid.pdf', 'old.pdf']);
    expect(bench.mostRunning, 1);
    final counts = queue.progress.value!;
    expect((counts.read, counts.total, counts.parts), (3, 3, 3));
    await queue.stop();
  });

  test('follows the index: a new file, a moved one, a deleted one', () async {
    bench.files = [_file('a.pdf'), _file('b.pdf', modified: 200)];
    final queue = bench.queue()..start();
    await counted(queue, (c) => c.read == 2);
    expect(bench.reads, ['b.pdf', 'a.pdf']);
    bench.files = [
      // a moved into a folder: its rows are kept, it is not read again.
      _file('Docs/a.pdf'),
      // b is gone; c is new.
      _file('c.epub', modified: 400),
    ];
    queue.changed();
    await when(bench.started, () => bench.started.value == 3);
    await counted(queue, (c) => c.read == 2 && c.total == 2);
    expect(bench.reads, ['b.pdf', 'a.pdf', 'c.epub']);
    await queue.stop();
  });

  test('a file that changes while it is read is read again, and what is '
      'there ends as the new file', () async {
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
    await when(bench.started, () => bench.started.value == 1);
    queue.changed();
    first.complete();
    await counted(queue, (c) => c.read == 1 && calls == 2);
    Future<int> hits(String word) async {
      final rows = await bench.db
          .customSelect(
            'SELECT rowid FROM parts_fts WHERE parts_fts MATCH ?',
            variables: [Variable<String>('"$word"')],
          )
          .get();
      return rows.length;
    }

    expect(await hits('old'), 0);
    expect(await hits('new'), 1);
    await queue.stop();
  });

  test('stopped, it answers without waiting for the read, which writes '
      'nothing when it lands', () async {
    bench.files = [_file('a.pdf'), _file('b.pdf', modified: 50)];
    final hang = Completer<BookExtract>();
    bench.script = (job, stopped) => hang.future;
    final queue = bench.queue()..start();
    await when(bench.started, () => bench.started.value == 1);
    // The read never ends, and the stop does.
    await queue.stop();
    expect(queue.stopped, isTrue);
    hang.complete(_text('too late'));
    expect((await bench.store.counts()).read, 0);
    expect(bench.reads, ['a.pdf'], reason: 'the second was never started');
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
    await when(bench.started, () => bench.started.value == 2);
    await first.stop();
    expect((await bench.store.counts()).read, 1);
    // The next open: a queue over the same rows.
    bench.script = null;
    bench.reads.clear();
    final second = bench.queue()..start();
    await counted(second, (c) => c.read == 3);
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
    await counted(first, (c) => c.read == 1 && c.failed == 1);
    await first.stop();
    // Three opens later it is still not read, and nothing else is.
    for (var i = 0; i < 3; i++) {
      bench.reads.clear();
      final again = bench.queue()..start();
      await counted(again, (c) => c.total == 2);
      await again.loopEnded;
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
    await counted(after, (c) => c.read == 2);
    expect(bench.reads, ['bad.pdf']);
    await after.stop();
  });

  test('a busy file is tried again by itself when its time is up, with '
      'nothing else to wake the queue', () async {
    bench.files = [_file('a.pdf')];
    var busy = true;
    bench.script = (job, stopped) async {
      if (busy) throw const BookBusy('locked');
      return _text('ok');
    };
    final queue = bench.queue(held: true)..start();
    // The loop ends with the file busy and nothing else waiting: it sets the
    // timer of the wait.
    await when(bench.timersMade, () => bench.timers.isNotEmpty);
    expect(bench.reads, ['a.pdf']);
    expect(bench.timers.last.wait, queue.backoff(1));
    expect((await bench.store.counts()).failed, 0);
    busy = false;
    bench.fireLast();
    await counted(queue, (c) => c.read == 1);
    expect(bench.reads, ['a.pdf', 'a.pdf']);
    await queue.stop();
  });

  test('a file busy for ever is asked about less and less often, up to a '
      'longest wait', () async {
    bench
      ..files = [_file('a.pdf')]
      ..script = (job, stopped) async => throw const BookBusy('offline');
    final queue = bench.queue(
      held: true,
      longestRetry: const Duration(minutes: 10),
    )..start();
    expect(queue.backoff(1), const Duration(minutes: 1));
    expect(queue.backoff(2), const Duration(minutes: 2));
    expect(queue.backoff(4), const Duration(minutes: 8));
    expect(queue.backoff(5), const Duration(minutes: 10));
    expect(queue.backoff(40), const Duration(minutes: 10));
    // What the queue asks for is that: each time busy, the wait doubles.
    for (var attempt = 1; attempt <= 5; attempt++) {
      await when(bench.timersMade, () => bench.timers.length == attempt);
      expect(bench.timers.last.wait, queue.backoff(attempt));
      bench.fireLast();
    }
    await when(bench.timersMade, () => bench.timers.length == 6);
    expect(bench.timers.last.wait, const Duration(minutes: 10));
    expect(bench.reads, hasLength(6));
    await queue.stop();
  });

  test('a file that changes is not made to wait out its back-off', () async {
    bench.files = [_file('a.pdf')];
    var busy = true;
    bench.script = (job, stopped) async {
      if (busy) throw const BookBusy('being downloaded');
      return _text('ok');
    };
    final queue = bench.queue(held: true, retry: const Duration(minutes: 5))
      ..start();
    await when(bench.timersMade, () => bench.timers.isNotEmpty);
    expect(bench.timers.last.wait, const Duration(minutes: 5));
    // The download ended: the index lists the file with its new size.
    busy = false;
    bench.files = [_file('a.pdf', size: 500, modified: 900)];
    queue.changed();
    // The timer now is the comparison's, not the five minutes' wait.
    await when(bench.timersMade, () => bench.timers.length == 2);
    expect(bench.timers.last.wait, lessThan(const Duration(minutes: 5)));
    bench.fireLast();
    await counted(queue, (c) => c.read == 1);
    expect(bench.reads, ['a.pdf', 'a.pdf']);
    await queue.stop();
  });

  test('a change that arrives while the loop is ending is not lost', () async {
    bench.files = [_file('a.pdf')];
    // The clock and the timers are held: the comparison a change asks for is
    // never due in the loop that is ending, which is the window.
    final queue = bench.queue(held: true);
    final ending = Completer<void>();
    // The last count of a loop is its last await: the test is resumed from
    // here before the loop returns, so the change lands while it is running.
    queue.progress.addListener(() {
      final counts = queue.progress.value;
      if (counts != null && counts.waiting == 0 && counts.read == 1) {
        if (!ending.isCompleted) ending.complete();
      }
    });
    queue.start();
    await ending.future;
    expect(queue.isIdle, isFalse, reason: 'the loop has not ended yet');
    bench.files = [_file('a.pdf'), _file('late.pdf', modified: 50)];
    queue.changed();
    // The loop ends, and sets the timer for what came in as it ended.
    await when(bench.timersMade, () => bench.timers.isNotEmpty);
    expect(bench.reads, ['a.pdf']);
    bench.fireLast();
    await counted(queue, (c) => c.read == 2);
    expect(bench.reads, ['a.pdf', 'late.pdf']);
    await queue.stop();
  });

  test('changes that keep coming do not put the comparison off', () async {
    bench.files = [_file('a.pdf')];
    const settle = Duration(seconds: 2);
    final queue = bench.queue(held: true, settle: settle)..start();
    await counted(queue, (c) => c.read == 1);
    await queue.loopEnded;
    bench
      ..clock = bench.clock.add(const Duration(minutes: 1))
      ..files = [_file('a.pdf'), _file('new.pdf')];
    queue.changed();
    expect(bench.timers.last.wait, settle);
    bench.clock = bench.clock.add(const Duration(milliseconds: 1500));
    queue.changed();
    expect(bench.timers.last.wait, const Duration(milliseconds: 500));
    bench.fireLast();
    await counted(queue, (c) => c.read == 2);
    await queue.stop();
  });

  test('a comparison that failed is made again, later each time, and at once '
      'when the index changes', () async {
    bench
      ..files = [_file('a.pdf')]
      ..shelfFails = true;
    final queue = bench.queue(held: true)..start();
    for (var attempt = 1; attempt <= 3; attempt++) {
      await when(bench.timersMade, () => bench.timers.length == attempt);
      expect(bench.timers.last.wait, queue.backoff(attempt));
      if (attempt < 3) bench.fireLast();
    }
    bench.shelfFails = false;
    queue.changed();
    // Not the wait of a failure: the moment a change takes.
    expect(bench.timers.last.wait, Duration.zero);
    bench.fireLast();
    await counted(queue, (c) => c.read == 1);
    expect(bench.reads, ['a.pdf']);
    await queue.stop();
  });

  test('a view that holds the file lets the read go when asked', () async {
    final holds = FileHolds();
    bench.files = [_file('a.pdf')];
    var interrupted = false;
    bench.script = (job, stopped) async {
      // The read ends between two pages, as the reader's does.
      while (!stopped()) {
        await Future<void>.delayed(Duration.zero);
      }
      interrupted = true;
      throw const BookBusy('held');
    };
    final queue = bench.queue(holds: holds)..start();
    await when(bench.started, () => bench.started.value == 1);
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
      await counted(first, (c) => c.read == 1);
      await counted(second, (c) => c.read == 2);
      expect(first.progress.value!.total, 1);
      expect(second.progress.value!.total, 2);
      await first.stop();
      await second.stop();
      expect(other.reads, ['x.pdf', 'y.pdf']);
    },
  );

  test('what is read is announced by its path, for a search to forget that '
      'book and no other', () async {
    bench.files = [_file('a.pdf', modified: 200), _file('b.pdf')];
    final queue = bench.queue();
    final written = <String>[];
    final sub = queue.written.listen(written.add);
    queue.start();
    await counted(queue, (c) => c.read == 2);
    await queue.loopEnded;
    expect(written, ['a.pdf', 'b.pdf']);
    await sub.cancel();
    await queue.stop();
  });
}
