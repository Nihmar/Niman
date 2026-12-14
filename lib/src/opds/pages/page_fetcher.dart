/// Which page a comic read online fetches next (#1526).
library;

import 'dart:async';

/// A few fetches at a time, the page being read first.
///
/// What is asked for waits in a queue, and the next to go is the one on a
/// page the reader is on ([focus]), nearest the first of them, else the one
/// asked for last: after a fast run of turns the page the reader lands on
/// does not queue behind the ones skipped. When the reader moves on, what
/// was asked for before, has not begun and is now far from them is parked,
/// not fetched: a jump to page 200 does not spend the connections on what was
/// asked for around page 10. A parked page is not given up — whatever still
/// waits for it keeps waiting — and goes back in the queue when the reader
/// comes near it again.
/// What has begun is left to end: it is kept for the next time.
final class PageFetcher {
  /// A fetcher that runs [concurrency] jobs at once; a page is parked when it
  /// is more than [behind] pages before the reader or [ahead] after.
  new({this.concurrency = 3, this.behind = 6, this.ahead = 10});

  /// How many jobs run at once.
  final int concurrency;

  /// How many pages behind the reader are still wanted.
  final int behind;

  /// How many pages ahead of the reader are still wanted.
  final int ahead;

  final List<_Job<Object?>> _queued = [];
  final List<_Job<Object?>> _parked = [];
  ({int first, int last})? _focus;
  int _running = 0;
  bool _closed = false;

  /// How many jobs wait to begin.
  int get waiting => _queued.length;

  /// How many jobs wait far from the reader.
  int get parked => _parked.length;

  /// How many jobs are running.
  int get running => _running;

  /// Queues [job], which fetches page [page] (from 0); its answer is the
  /// result. Fails with a [StateError] once the fetcher is closed.
  Future<T> run<T>(int page, Future<T> Function() job) {
    if (_closed) return Future.error(StateError('closed'));
    final entry = _Job<T>(page, job);
    // Asked for now, so wanted now, wherever the reader is: a grid of the
    // pages is asked for far from the page being read.
    _queued.add(entry);
    _pump();
    return entry.done.future;
  }

  /// The reader is on pages [first] to [last] (from 0).
  void focus(int first, int last) {
    if (_closed) return;
    _focus = (first: first, last: last);
    final back = [
      for (final job in _parked)
        if (!_far(job.page)) job,
    ];
    final away = [
      for (final job in _queued)
        if (_far(job.page)) job,
    ];
    _parked.removeWhere(back.contains);
    _queued
      ..removeWhere(away.contains)
      ..addAll(back);
    _parked.addAll(away);
    _pump();
  }

  /// Fails every job that has not begun; the ones running end by themselves.
  void close() {
    if (_closed) return;
    _closed = true;
    for (final job in [..._queued, ..._parked]) {
      job.fail(StateError('closed'));
    }
    _queued.clear();
    _parked.clear();
  }

  bool _far(int page) {
    final focus = _focus;
    if (focus == null) return false;
    return page < focus.first - behind || page > focus.last + ahead;
  }

  _Job<Object?> _next() {
    final focus = _focus;
    _Job<Object?>? best;
    if (focus != null) {
      for (final job in _queued) {
        if (job.page < focus.first || job.page > focus.last) continue;
        if (best == null || job.page - focus.first < best.page - focus.first) {
          best = job;
        }
      }
    }
    best ??= _queued.last;
    _queued.remove(best);
    return best;
  }

  void _pump() {
    while (!_closed && _running < concurrency && _queued.isNotEmpty) {
      final job = _next();
      _running++;
      unawaited(
        job.start().whenComplete(() {
          _running--;
          _pump();
        }),
      );
    }
  }
}

final class _Job<T> {
  new(this.page, this._run);

  final int page;
  final Future<T> Function() _run;
  final Completer<T> done = Completer<T>();

  Future<void> start() async {
    try {
      final value = await _run();
      if (!done.isCompleted) done.complete(value);
    } on Object catch (error, stack) {
      if (!done.isCompleted) done.completeError(error, stack);
    }
  }

  void fail(Object error) {
    if (!done.isCompleted) done.completeError(error);
  }
}
