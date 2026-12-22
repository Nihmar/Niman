/// The queue that reads what the books of the Shelf say about themselves
/// into the index (#1522): one file at a time, newest first, in the
/// background.
///
/// It does nothing until the Shelf asks for it (`want`): a user who never
/// opens the Shelf pays nothing, and no file kept only in the cloud is
/// fetched for them. From then on it reads the files that wait until none
/// does, and wakes up again when the index changes, at most once in
/// `settle`. A file that was busy is tried again later, after a wait that
/// grows each time it is busy, even when nothing else waits. It stops at once
/// (`stop`): the file being read is not waited for and nothing is written
/// after.
///
/// The queue belongs to one library's index and holds its own progress.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_file_reader.dart';
import 'package:niman/src/shelf/book_read_failure.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:niman/src/shelf/shelf_timer.dart';
import 'package:path/path.dart' as p;

/// Runs a write of the Shelf's on the index, which is not closed before it
/// has ended; does nothing once the index is closing.
typedef ShelfBookWrites = Future<void> Function(Future<void> Function() write);

/// Reads the books of one library into [store].
final class ShelfBookQueue {
  /// A queue over [store] for the library at [root] (absolute), reading with
  /// [read]; [holds] is where the files it opens are told to the views that
  /// rename or delete files.
  ///
  /// A file that was busy waits [retryAfter], then twice that, and so on up
  /// to [retryAtMost]. [onWritten] hears of every row that was written.
  new({
    required this.store,
    required this.root,
    this.read = readBookFile,
    this.beside = alone,
    FileHolds? holds,
    this.settle = const Duration(seconds: 2),
    this.retryAfter = const Duration(seconds: 30),
    this.retryAtMost = const Duration(minutes: 30),
    this.onWritten,
    this._timer = Timer.new,
    DateTime Function()? now,
  }) : _holds = holds ?? FileHolds.instance,
       _now = now ?? DateTime.now;

  /// The index's books.
  final ShelfBookStore store;

  /// The library's root, absolute.
  final String root;

  /// Runs the writes.
  final ShelfBookWrites beside;

  /// Runs a write on an index that no one closes under it.
  static Future<void> alone(Future<void> Function() write) => write();

  /// Reads one file.
  final ShelfBookRead read;

  /// How long after a change of the index the queue looks again, at the
  /// soonest: a change per saved note is one look.
  final Duration settle;

  /// How long a file busy once waits.
  final Duration retryAfter;

  /// The most a file busy again and again waits.
  final Duration retryAtMost;

  /// Told when a row was written, or a file settled as unreadable.
  final void Function()? onWritten;

  final FileHolds _holds;
  final ShelfTimer _timer;
  final DateTime Function() _now;

  static const AppLogger _log = AppLogger(name: 'shelf');

  bool _wanted = false;
  bool _stopped = false;
  bool _running = false;
  bool _dirty = false;
  Timer? _settleTimer;
  Timer? _retryTimer;
  Future<void> _pass = Future<void>.value();
  final Completer<void> _stop = Completer<void>();

  /// The files that were busy, by row id: when each is tried again, and how
  /// many times in a row it was busy.
  final Map<int, ({DateTime until, int times})> _busy = {};

  /// When [_skipped] was last asked: a file due by then was to be had.
  DateTime _looked = DateTime.fromMillisecondsSinceEpoch(0);

  /// Whether the Shelf asked for the queue.
  bool get wanted => _wanted;

  /// Whether the queue was stopped.
  bool get stopped => _stopped;

  /// The pass under way, or the last one: completes when the files that wait
  /// have been read.
  @visibleForTesting
  Future<void> get pass => _pass;

  /// The Shelf is on its way to being shown: starts reading what waits. The
  /// first call is the one that counts.
  void want() {
    if (_wanted || _stopped) return;
    _wanted = true;
    _start();
  }

  /// The library's index changed: files may wait that did not. The queue
  /// looks again a moment from now, once for a run of changes. Nothing before
  /// [want].
  void changed() {
    if (!_wanted || _stopped) return;
    // A pass under way looks again before it ends, whatever comes in
    // meanwhile.
    _dirty = true;
    if (_running || _settleTimer != null) return;
    _settleTimer = _timer(settle, () {
      _settleTimer = null;
      _start();
    });
  }

  /// Stops reading, now: the file being read is not waited for, what its
  /// reader makes is dropped, and nothing is written from here on.
  void stop() {
    if (_stopped) return;
    _stopped = true;
    _settleTimer?.cancel();
    _settleTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _stop.complete();
  }

  void _start() {
    if (_stopped || _running) return;
    _running = true;
    _settleTimer?.cancel();
    _settleTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _pass = _run();
  }

  Future<void> _run() async {
    try {
      do {
        _dirty = false;
        while (!_stopped) {
          final job = await store.next(skip: _skipped());
          if (job == null || _stopped) break;
          await _readOne(job);
          if (_stopped) break;
          // A turn of the event loop between two files: the UI's frames go
          // first.
          await Future<void>.delayed(Duration.zero);
        }
        // A change that came in while the loop was ending is looked at now,
        // not lost: there is no await between this test and the end.
      } while (_dirty && !_stopped);
    } on Object catch (error) {
      // A closed index ends the pass; the next change starts it again.
      if (!_stopped) _log.warning('the pass ended: $error');
    } finally {
      _running = false;
      if (!_stopped) _retryLater();
    }
  }

  /// The ids of the files whose wait is not over.
  Set<int> _skipped() {
    final now = _looked = _now();
    return {
      for (final MapEntry(:key, :value) in _busy.entries)
        if (value.until.isAfter(now)) key,
    };
  }

  /// Sets the timer for the busy files that are still to be tried: the pass
  /// is over and nothing else may wake the queue, but they must be.
  void _retryLater() {
    // A file that was due at the pass's last look and was not found waiting
    // is gone, or is read. One that came due since was not looked for yet.
    _busy.removeWhere((_, busy) => !busy.until.isAfter(_looked));
    if (_busy.isEmpty) return;
    final soonest = _busy.values
        .map((busy) => busy.until)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    _retryTimer?.cancel();
    final wait = soonest.difference(_now());
    _retryTimer = _timer(wait.isNegative ? Duration.zero : wait, () {
      _retryTimer = null;
      _start();
    });
  }

  Future<void> _readOne(ShelfBookJob job) async {
    final path = p.joinAll([root, ...job.path.split('/')]);
    final closed = Completer<void>();
    // A view that renames or deletes the file waits for the read to be over:
    // Windows refuses to move a file another handle holds.
    final hold = _holds.hold(path, release: () => closed.future);
    final reading = _attempt(job, path);
    unawaited(
      reading.then<void>((_) {}, onError: (Object _) {}).whenComplete(() {
        hold.drop();
        closed.complete();
      }),
    );
    final BookDetails? details;
    try {
      details = await Future.any<BookDetails?>([
        reading,
        _stop.future.then<BookDetails?>((_) => null),
      ]);
    } on BookUnreadable catch (error) {
      if (_stopped) return;
      _log.warning('${job.path}: cannot be read (${error.why})');
      _busy.remove(job.id);
      await _record(job, () => store.fail(job));
      return;
    } on Object catch (error) {
      if (_stopped) return;
      _log.debug('${job.path}: busy ($error)');
      _later(job);
      return;
    }
    if (details == null || _stopped) return;
    _busy.remove(job.id);
    if (!await _record(job, () => store.write(job, details!))) {
      _log.debug('${job.path}: changed while it was read');
    }
  }

  Future<BookDetails> _attempt(ShelfBookJob job, String path) async {
    try {
      return await read(job.kind, path);
    } on BookReadFailure {
      rethrow;
    } on Object catch (error) {
      // Not a verdict on the file: something this does not know of.
      throw BookBusy('$error');
    }
  }

  /// Runs [write]; an error of the index's costs this file a turn, not the
  /// queue. True when a row was written.
  Future<bool> _record(ShelfBookJob job, Future<bool> Function() write) async {
    try {
      var written = false;
      await beside(() async => written = await write());
      if (written && !_stopped) onWritten?.call();
      return written;
    } on Object catch (error) {
      if (_stopped) return false;
      _log.warning('${job.path}: not written ($error)');
      _later(job);
      return false;
    }
  }

  /// [job]'s file was busy: it is left alone for a while, longer each time.
  void _later(ShelfBookJob job) {
    final times = (_busy[job.id]?.times ?? 0) + 1;
    var wait = retryAfter;
    for (var i = 1; i < times && wait < retryAtMost; i++) {
      wait *= 2;
    }
    if (wait > retryAtMost) wait = retryAtMost;
    _busy[job.id] = (until: _now().add(wait), times: times);
  }
}
