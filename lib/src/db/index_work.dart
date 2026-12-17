/// What runs on an index, and how it ends before the index closes.
library;

import 'dart:async';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/db/read_cancel.dart';

/// The writes of one index, one after the other, and the long passes that
/// make them a step at a time (a scan, the stems made again).
///
/// The database under them may close only once they have ended ([close]). A
/// transaction cut by the close still runs its next statement: in drift's
/// in-process executor that statement is prepared between the close of the
/// cached ones and the close of the connection, nothing disposes of it, and
/// the connection — the file, its journal, its lock — stays open for as long
/// as the process lives.
final class IndexWork {
  static const _log = AppLogger(name: 'indexer');

  Future<void> _chain = Future<void>.value();

  /// The passes running, each completing without an error.
  final Set<Future<void>> _passes = {};

  /// The reads and the walks to cut short when the index closes.
  final Set<ReadCancel> _cancels = {};
  final Set<DirWalker> _walks = {};

  bool _stopping = false;
  bool _closed = false;

  Future<void>? _closing;

  /// Whether [close] was asked for: a pass takes no further step, and one
  /// asked for now does not start.
  bool get stopping => _stopping;

  /// Runs [fn] serially with every other write; throws a [StateError] once
  /// the work has ended.
  Future<T> step<T>(Future<T> Function() fn) {
    final next = _chain.then((_) {
      if (_closed) throw StateError('The index is closed');
      return fn();
    });
    _chain = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  /// Runs [run], which takes its steps one by one and gives up between two
  /// of them when [stopping] says so. [close] waits for it.
  Future<void> pass(Future<void> Function() run) {
    if (_stopping) return Future<void>.value();
    final running = run();
    late final Future<void> ended;
    ended = running
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() => _passes.remove(ended));
    _passes.add(ended);
    return running;
  }

  /// Runs [read] with a cancel of its own, which [close] calls.
  ///
  /// One per read rather than one for the index: what listens to a cancel is
  /// kept as long as the cancel is, and a scan of a million notes would keep
  /// every batch it read.
  Future<T> cancellable<T>(Future<T> Function(ReadCancel cancel) read) async {
    final cancel = ReadCancel();
    if (_stopping) cancel.cancel();
    _cancels.add(cancel);
    try {
      return await read(cancel);
    } finally {
      _cancels.remove(cancel);
    }
  }

  /// Starts a walk of [root] that [close] ends: its next listing is null.
  Future<DirWalker> walk(String root) => DirWalker.start(root, open: _walks);

  /// Ends the work: the passes stop between two steps, the writes already
  /// asked for are made, and whatever is asked for after them is refused.
  /// Waits up to [wait] for a step that is long to end.
  Future<void> close({Duration wait = const Duration(seconds: 10)}) =>
      _closing ??= _close(wait);

  Future<void> _close(Duration wait) async {
    _stopping = true;
    for (final cancel in _cancels.toList()) {
      cancel.cancel();
    }
    for (final walk in _walks.toList()) {
      unawaited(walk.close());
    }
    try {
      await _drain().timeout(wait);
    } on TimeoutException {
      _log.warning('close: the index still writes after ${wait.inSeconds}s');
      _closed = true;
    }
  }

  Future<void> _drain() async {
    while (!_closed) {
      final tail = _chain;
      await Future.wait([tail, ..._passes]);
      // Nothing was asked for while it waited. Refused from this turn on, so
      // no write slips in before the database closes.
      if (_passes.isEmpty && identical(tail, _chain)) _closed = true;
    }
  }
}
