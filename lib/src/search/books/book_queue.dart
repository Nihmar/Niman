/// The queue that reads the shelf into the books' index (#1510): one file at
/// a time, newest first, in the background.
///
/// It makes the rows say what the library's index says (`BookStore.reconcile`),
/// reads the newest file waiting, writes what it read if the row is still as
/// the read began, and goes on until none is left. It follows the index's
/// changes: a signal marks the shelf to be compared again before the next
/// file, at most once in a settling time. It stops at once: the file being
/// read is let go of between two pages, an EPUB's isolate is not waited for
/// and what it makes is dropped.
///
/// The queue belongs to one library's books and holds its own progress: no
/// other queue, library or screen shares it.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/search/books/book_reader.dart'
    show BookBusy, BookUnreadable;
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

/// Reads one file into the parts of the index (`BookReader.read`).
typedef BookRead = Future<BookExtract> Function(
  BookJob job,
  Set<StemLanguage> library, {
  bool Function()? stopped,
});

/// Reads the shelf of one library into [store].
final class BookQueue {
  /// A queue over [store] reading with [read]; [shelf] lists the files the
  /// library's index has, [languages] the library's stem languages when a
  /// file is read, [holds] the files views hold open.
  new({
    required this.store,
    required this.read,
    required this.shelf,
    required this.languages,
    required this.root,
    FileHolds? holds,
    this.settle = const Duration(seconds: 2),
    this.retry = const Duration(minutes: 1),
    this.longestRetry = const Duration(hours: 1),
    DateTime Function()? now,
    Timer Function(Duration wait, void Function() fire)? timer,
  }) : _holds = holds ?? FileHolds.instance,
       _now = now ?? DateTime.now,
       _timerOf = timer ?? Timer.new;

  /// The books' index.
  final BookStore store;

  /// Reads one file.
  final BookRead read;

  /// The shelf as the library's index has it.
  final Future<List<ShelfFile>> Function() shelf;

  /// The languages of the library: what the stems of a file are made in.
  final Set<StemLanguage> Function() languages;

  /// The library's root, absolute.
  final String root;

  /// How long after a change of the index the shelf is compared again at the
  /// soonest.
  final Duration settle;

  /// How long a file that was busy waits before it is tried again; each time
  /// it is busy again the wait doubles, up to [longestRetry]: a file that is
  /// busy for ever (a cloud file that is offline) is asked about once an hour
  /// in the end, not once a minute.
  final Duration retry;

  /// The longest wait between two tries of a busy file.
  final Duration longestRetry;

  final FileHolds _holds;
  final DateTime Function() _now;

  /// Makes the timer that wakes the queue (a test holds it).
  final Timer Function(Duration wait, void Function() fire) _timerOf;

  static const AppLogger _log = AppLogger(name: 'books');

  /// What the queue has done, or null before it has looked.
  ValueListenable<BookCounts?> get progress => _progress;
  final ValueNotifier<BookCounts?> _progress = ValueNotifier(null);

  bool _stopped = false;
  bool _dirty = true;
  Future<void>? _loop;
  Timer? _timer;
  final Completer<void> _stop = Completer<void>();

  /// The files that were busy, and when they may be tried again.
  final Map<int, DateTime> _busy = {};

  /// How many times in a row each of them was busy.
  final Map<int, int> _tries = {};

  /// What a file busy for the [tries]-th time in a row waits.
  Duration backoff(int tries) {
    var wait = retry;
    for (var i = 1; i < tries && wait < longestRetry; i++) {
      wait *= 2;
    }
    return wait < longestRetry ? wait : longestRetry;
  }

  /// When the first change not compared yet came: the wait counts from it, or
  /// a library that keeps changing would put the comparison off for ever.
  DateTime? _dirtySince;

  /// How many times in a row the loop itself failed, and when it is tried
  /// again at the soonest.
  int _failures = 0;
  DateTime? _failedUntil;

  /// When the shelf was last compared, and how long that took.
  DateTime? _compared;
  Duration _took = Duration.zero;

  /// Whether nothing is being read and nothing is scheduled.
  bool get isIdle => _loop == null && _timer == null;

  /// Completes when the loop that is running, if one is, has ended: a test
  /// waits on it instead of on the clock.
  Future<void> get loopEnded => _loop ?? Future<void>.value();

  /// Whether the queue was stopped.
  bool get stopped => _stopped;

  /// Starts reading: compares the shelf and goes through what waits.
  void start() => _kick();

  /// The files the queue has read or recorded, by their library-relative
  /// path: what a search that shows them reads again.
  Stream<String> get written => _written.stream;
  final StreamController<String> _written =
      StreamController<String>.broadcast();

  /// The library's index changed, or its languages: the shelf is compared
  /// again before the next file, a moment from now at the soonest.
  void changed() {
    if (_stopped) return;
    _dirty = true;
    _dirtySince ??= _now();
    _failedUntil = null;
    // A loop that is running looks at it before its next file, and when it
    // ends it sets the timer for what it left.
    if (_loop == null) _schedule();
  }

  void _kick() {
    if (_stopped || _loop != null) return;
    _loop = _run().whenComplete(() {
      _loop = null;
      // What came in while the loop was ending, and the files that wait for
      // their time, are not lost: a timer wakes the queue for them.
      _schedule();
    });
  }

  /// Sets the one timer to the next thing the queue is waiting for: the
  /// comparison of a shelf that changed, or the end of a busy file's wait.
  void _schedule() {
    if (_stopped) return;
    final now = _now();
    DateTime? at;
    if (_dirty) {
      final last = _compared;
      final gap = _gap;
      at = last == null || now.difference(last) >= gap
          ? (_dirtySince ?? now).add(settle)
          : last.add(gap);
    }
    for (final until in _busy.values) {
      if (at == null || until.isBefore(at)) at = until;
    }
    if (at == null) return;
    if (_failedUntil case final failed? when at.isBefore(failed)) at = failed;
    final wait = at.difference(now);
    _timer?.cancel();
    _timer = _timerOf(wait.isNegative ? Duration.zero : wait, () {
      _timer = null;
      _kick();
    });
  }

  /// What the last comparison cost, ten times over, or [settle]: the least
  /// time between two comparisons.
  Duration get _gap => _took * 10 > settle ? _took * 10 : settle;

  /// Stops reading. The file being read is let go of between two of its pages
  /// and what an EPUB's isolate makes is dropped; the answer is when the loop
  /// has ended, which is soon, not when the isolate has.
  Future<void> stop() async {
    _stopped = true;
    _timer?.cancel();
    _timer = null;
    if (!_stop.isCompleted) _stop.complete();
    await _loop;
  }

  Future<void> _run() async {
    _failedUntil = null;
    try {
      while (!_stopped) {
        if (_dirty && !await _compare()) return;
        final now = _now();
        _busy.removeWhere((_, until) => !until.isAfter(now));
        final job = await store.next(skip: _busy.keys.toSet());
        if (job == null || _stopped) {
          await _count();
          _failures = 0;
          return;
        }
        await _readOne(job);
        await _count();
        // The loop gives the isolate its turn between two files.
        await Future<void>.delayed(Duration.zero);
      }
    } on Object catch (error) {
      // A closed index ends the queue. Anything else is tried again, from the
      // comparison, later each time, or when the index changes.
      if (_stopped) return;
      _log.warning('the queue stopped: $error');
      _dirty = true;
      _failedUntil = _now().add(backoff(++_failures));
    }
  }

  /// Compares the shelf with the rows, at most once in [settle]; false when
  /// the queue was stopped meanwhile.
  Future<bool> _compare() async {
    final last = _compared;
    // Paced by what the last comparison cost, as the library's own walks are:
    // listing the shelf reads a row of the index for every book.
    if (last != null && _now().difference(last) < _gap) {
      // Compared a moment ago: the change is looked at when that moment is
      // over, not before each file; the timer of the loop's end sees to it.
      return true;
    }
    _dirty = false;
    _dirtySince = null;
    final clock = Stopwatch()..start();
    final files = await shelf();
    if (_stopped) return false;
    final change = await store.reconcile(files, library: languages());
    _compared = _now();
    _took = clock.elapsed;
    if (change.any) {
      _log.info(
        'shelf: ${change.added} new, ${change.changed} changed, '
        '${change.moved} moved, ${change.removed} gone, '
        '${change.restemmed} to stem again',
      );
      // What was busy may have been moved or changed: tried again at once, and
      // what was learnt of it is old.
      for (final id in change.touched) {
        _busy.remove(id);
        _tries.remove(id);
      }
    }
    await _count();
    return !_stopped;
  }

  Future<void> _count() async {
    if (_stopped) return;
    _progress.value = await store.counts();
  }

  Future<void> _readOne(BookJob job) async {
    final abs = p.join(root, job.path);
    var released = false;
    Future<Object?>? reading;
    // A view that is to rename or delete the file asks it let go of: the read
    // ends between two pages, and the file is tried again later.
    final hold = _holds.hold(
      abs,
      release: () async {
        released = true;
        await reading;
      },
    );
    try {
      final attempt = read(
        job,
        languages(),
        stopped: () => _stopped || released,
      );
      reading = attempt.then<Object?>((_) => null, onError: (Object _) => null);
      final extract = await Future.any([
        attempt,
        _stop.future.then<BookExtract?>((_) => null),
      ]);
      if (extract == null || _stopped) {
        // The read goes on without us; what it makes is dropped.
        unawaited(attempt.then<void>((_) {}, onError: (Object _) {}));
        return;
      }
      if (await store.write(job, extract)) {
        _tries.remove(job.id);
        if (!_written.isClosed) _written.add(job.path);
      } else {
        _log.debug('${job.path}: changed while it was read');
      }
    } on BookBusy catch (busy) {
      _log.debug('${job.path}: busy (${busy.why})');
      _waitFor(job);
    } on BookUnreadable catch (bad) {
      _log.warning('${job.path}: cannot be read (${bad.why})');
      if (await store.settle(job, BookState.failed) && !_written.isClosed) {
        _written.add(job.path);
      }
    } on Object catch (error) {
      // Something this loop does not know: the file waits, the others go on.
      if (_stopped) return;
      _log.warning('${job.path}: not read ($error)');
      _waitFor(job);
    } finally {
      hold.drop();
    }
  }

  /// The file [job] could not be read now: it waits, longer each time.
  void _waitFor(BookJob job) {
    final tries = _tries[job.id] = (_tries[job.id] ?? 0) + 1;
    _busy[job.id] = _now().add(backoff(tries));
  }

  /// Releases the progress notifier and the stream of what was written.
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    unawaited(_written.close());
  }
}
