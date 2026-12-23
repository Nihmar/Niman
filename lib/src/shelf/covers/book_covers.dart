/// The covers of the library's books (#1522).
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_directory.dart';
import 'package:niman/src/shelf/covers/cover_job.dart';
import 'package:niman/src/shelf/covers/cover_key.dart';
import 'package:niman/src/shelf/covers/cover_lookup.dart';
import 'package:niman/src/shelf/covers/cover_maker.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:path/path.dart' as p;

/// Gives a book its cover, made when it is first asked for and not before.
///
/// - A cover is looked for in the device's [BoundedFolderCache] first, by
///   what tells the file's content apart (its fingerprint, so a renamed book
///   keeps it); a book with none is kept by its path, size and modification
///   time. Nothing opens the file for a cover that is kept.
/// - One that is not is made, at most [concurrency] at a time and a comic in
///   a RAR or a 7z alone: the one asked for last goes first, since the tile
///   just drawn is the one on screen. A request cancelled before its cover
///   began costs nothing, and two requests for one book share the work.
/// - A book with no cover is kept as an empty file, so its file is not opened
///   at every scroll. A failure that may pass (the file busy, an I/O error,
///   pdfium not started) is not kept: the book is left alone for
///   [retryAfter], then asked again.
/// - The file is held ([FileHolds]) while it is read, so a rename or a
///   delete is not refused on Windows for it: the operation waits for the
///   read in hand to end and close the file, and the cover is made again
///   once the file is given back.
///
/// Every failure is a null: a cover is never worth an error.
final class BookCovers {
  /// The covers of the books of the library at [root] (absolute).
  ///
  /// [cacheDirectory] is looked up, and the folder made, when the first cover
  /// is kept; [maker] and [holds] are for tests.
  new({
    required this.root,
    this.cacheDirectory = coverCacheDirectory,
    this.maxBytes = coverCacheMaxBytes,
    this.concurrency = 2,
    this.retryAfter = const Duration(seconds: 30),
    CoverMaker? maker,
    FileHolds? holds,
  }) : _maker = maker ?? makeCover,
       _holds = holds ?? FileHolds.instance;

  /// The library's absolute path.
  final String root;

  /// Where the covers are kept.
  final Future<Directory> Function() cacheDirectory;

  /// What the folder may hold.
  final int maxBytes;

  /// How many covers are made at once.
  final int concurrency;

  /// How long a book whose cover failed is left alone.
  final Duration retryAfter;

  static const AppLogger _log = AppLogger(name: 'shelf-covers');

  final CoverMaker _maker;
  final FileHolds _holds;
  final Map<String, CoverJob> _jobs = {};
  final Map<String, DateTime> _failed = {};
  final List<CoverJob> _waiting = [];
  Future<BoundedFolderCache>? _cache;
  int _asks = 0;
  int _running = 0;
  bool _heavyRunning = false;
  bool _closed = false;

  /// How many books were looked for among the covers kept, have none there and
  /// wait for their turn to have one made.
  @visibleForTesting
  int get waiting => _waiting.length;

  /// The cover of [book].
  ///
  /// A book that gets its fingerprint while its cover waits to be made (a
  /// request for the same file, now with one) joins that work, whose result
  /// is kept under the fingerprint. Once the file is being read, it may be the
  /// file as it was before a change: the request waits for that work to end
  /// and then looks for itself, which finds the cover just made when the file
  /// is still the same one.
  CoverRequest request(ShelfBook book) {
    if (_closed) return CoverRequest.answered(null);
    final path = p.joinAll([root, ...p.url.split(book.path)]);
    final fingerprint = book.fingerprint;
    final byPath = 'p:$path';
    final shareKey = fingerprint == null ? byPath : 'f:$fingerprint';
    if (_leftAlone(shareKey) || (fingerprint != null && _leftAlone(byPath))) {
      return CoverRequest.answered(null);
    }
    var job = _jobs[shareKey];
    CoverJob? before;
    if (job == null && fingerprint != null) {
      final ofFile = _jobs[byPath];
      if (ofFile != null && ofFile.started) {
        before = ofFile;
      } else if (ofFile != null) {
        job = _jobs[shareKey] = ofFile..fingerprint = fingerprint;
      }
    }
    final fresh = job == null;
    job ??= _jobs[shareKey] = CoverJob(shareKey, book, path);
    final request = job.join(_abandon);
    job.asked = ++_asks;
    if (fresh) unawaited(_begin(job, before));
    return request;
  }

  bool _leftAlone(String shareKey) {
    final failed = _failed[shareKey];
    return failed != null && DateTime.now().difference(failed) < retryAfter;
  }

  /// Stops everything: the covers under way are given up and their files
  /// closed, and nothing is written after.
  void close() {
    if (_closed) return;
    _closed = true;
    for (final job in [..._jobs.values]) {
      job
        ..abort.raise()
        ..finish(null);
      if (!job.resumed.isCompleted) job.resumed.complete();
    }
    _jobs.clear();
    _waiting.clear();
  }

  Future<BoundedFolderCache> _cacheOf() => _cache ??= () async {
    return BoundedFolderCache(
      await cacheDirectory(),
      maxBytes: maxBytes,
      name: 'shelf-covers',
    );
  }();

  /// Looks for the cover of [job] once [before], the work on the same file
  /// that was under way when it was asked for, has ended.
  Future<void> _begin(CoverJob job, CoverJob? before) async {
    if (before != null) {
      await before.ended;
      if (_closed || job.isDone) return;
      if (_leftAlone('p:${job.path}')) return _end(job, null);
    }
    await _look(job);
  }

  /// Looks for the cover among those kept; a book without one waits to be
  /// made.
  Future<void> _look(CoverJob job) async {
    Uint8List? kept;
    try {
      final cache = await _cacheOf();
      CoverLookup? found;
      String? looked;
      // The book may get its fingerprint while the cache is read.
      do {
        looked = job.fingerprint;
        found = await lookUpCover(cache, job.path, looked);
      } while (!_closed && !job.isDone && looked != job.fingerprint);
      if (found == null) return _fail(job);
      job.key = found.key;
      kept = found.kept;
    } on Object catch (error) {
      // The folder cannot be read: the cover is made all the same.
      _log.warning('the covers kept could not be read: $error');
    }
    if (_closed || job.isDone) return;
    if (kept != null) {
      _end(job, kept.isEmpty ? null : kept);
      return;
    }
    if (job.key == null) return _fail(job);
    _waiting.add(job);
    _pump();
  }

  void _abandon(CoverJob job) {
    if (job.started) return;
    _waiting.remove(job);
    _forget(job);
    job.finish(null);
  }

  void _pump() {
    while (!_closed && _running < concurrency) {
      final job = _next();
      if (job == null) return;
      _waiting.remove(job);
      job.started = true;
      _running++;
      if (job.heavy) _heavyRunning = true;
      unawaited(_run(job));
    }
  }

  /// The cover asked for last of those that may begin now.
  CoverJob? _next() {
    CoverJob? next;
    for (final job in _waiting) {
      if (job.heavy && _heavyRunning) continue;
      if (next == null || job.asked > next.asked) next = job;
    }
    return next;
  }

  Future<void> _run(CoverJob job) async {
    final outcome = await _make(job);
    // The slot is free once the file is read: keeping the cover is no reason
    // for the next one to wait.
    _running--;
    if (job.heavy) _heavyRunning = false;
    _pump();
    if (_closed) return;
    final bytes = outcome.bytes;
    if (outcome.didFail) {
      _fail(job);
      return;
    }
    try {
      await (await _cacheOf()).write(_keyOf(job), bytes ?? Uint8List(0));
    } on Object catch (error) {
      _log.warning('a cover was not kept: $error');
    }
    if (_closed) return;
    _end(job, bytes);
  }

  /// Makes the cover with the file held: let go of for an operation on it,
  /// and begun again once it is given back.
  Future<CoverOutcome> _make(CoverJob job) async {
    final hold = _holds.hold(
      job.path,
      release: () {
        job.abort.raise();
        return job.attempt?.then((_) {}) ?? Future<void>.value();
      },
      resume: () {
        if (!job.resumed.isCompleted) job.resumed.complete();
      },
    );
    try {
      for (;;) {
        final abort = job.abort = CoverAbort();
        job.resumed = Completer<void>();
        final attempt = job.attempt = _attempt(job, abort);
        final outcome = await attempt;
        if (_closed || !(abort.isRaised && outcome.didFail)) return outcome;
        await job.resumed.future;
        if (_closed) return const CoverOutcome.failed();
      }
    } finally {
      hold.drop();
    }
  }

  Future<CoverOutcome> _attempt(CoverJob job, CoverAbort abort) async {
    try {
      return await _maker(
        CoverTask(path: job.path, kind: job.book.kind, abort: abort),
      );
    } on Object catch (error) {
      _log.warning('a cover failed: ${error.runtimeType}');
      return const CoverOutcome.failed();
    }
  }

  /// What the cover is kept under now: the fingerprint's when the book got
  /// one while it waited.
  String _keyOf(CoverJob job) {
    final fingerprint = job.fingerprint;
    return fingerprint == null ? job.key! : coverKeyOfFingerprint(fingerprint);
  }

  void _fail(CoverJob job) {
    final now = DateTime.now();
    _failed[job.shareKey] = now;
    _failed['p:${job.path}'] = now;
    _end(job, null);
  }

  void _end(CoverJob job, Uint8List? bytes) {
    job.finish(bytes);
    _forget(job);
  }

  void _forget(CoverJob job) =>
      _jobs.removeWhere((_, other) => identical(other, job));
}
