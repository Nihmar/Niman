/// The queue the pictures of files are made in (#1522, #1580).
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_job.dart';
import 'package:niman/src/shelf/covers/cover_key.dart';
import 'package:niman/src/shelf/covers/cover_lookup.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/covers/cover_subject.dart';

/// Gives a file its picture (the cover of a book, the thumbnail of an
/// attachment), made when it is first asked for and not before.
///
/// - A picture is looked for in the device's [BoundedFolderCache] first, by
///   what tells the file's content apart (its fingerprint, so a renamed file
///   keeps it); a file with none is kept by its path, size and modification
///   time. Nothing opens the file for a picture that is kept.
/// - One that is not is made, at most [concurrency] at a time and a heavy one
///   ([CoverSubject.heavy]) alone among those: the one asked for last goes
///   first, since the tile just drawn is the one on screen. A request
///   cancelled before its picture began costs nothing, and two requests for
///   one file share the work.
/// - A file with no picture is kept as an empty one, so it is not opened at
///   every scroll. A failure that may pass (the file busy, an I/O error) is
///   not kept: the file is left alone for [retryAfter], then asked again.
/// - The file is held ([FileHolds]) while it is read, so a rename or a
///   delete is not refused on Windows for it: the operation waits for the
///   read in hand to end and close the file, and the picture is made again
///   once the file is given back.
///
/// Every failure is a null: a picture is never worth an error.
final class CoverQueue {
  /// A queue whose pictures are kept in [cacheDirectory], looked up, and the
  /// folder made, when the first one is asked for; [name] is what the log
  /// lines are called.
  new({
    required this.name,
    required this.cacheDirectory,
    required this.maxBytes,
    this.concurrency = 2,
    this.retryAfter = const Duration(seconds: 30),
    FileHolds? holds,
  }) : _holds = holds ?? FileHolds.instance,
       _log = AppLogger(name: name);

  /// What the log lines are called.
  final String name;

  /// Where the pictures are kept.
  final Future<Directory> Function() cacheDirectory;

  /// What the folder may hold.
  final int maxBytes;

  /// How many pictures are made at once.
  final int concurrency;

  /// How long a file whose picture failed is left alone.
  final Duration retryAfter;

  final AppLogger _log;
  final FileHolds _holds;
  final Map<String, CoverJob> _jobs = {};
  final Map<String, DateTime> _failed = {};
  final List<CoverJob> _waiting = [];
  Future<BoundedFolderCache>? _cache;
  int _asks = 0;
  int _running = 0;
  bool _heavyRunning = false;
  bool _closed = false;

  /// How many files were looked for among the pictures kept, have none there
  /// and wait for their turn to have one made.
  int get waiting => _waiting.length;

  /// The picture of [subject].
  ///
  /// A file that gets its fingerprint while its picture waits to be made (a
  /// request for the same file, now with one) joins that work, whose result
  /// is kept under the fingerprint. Once the file is being read, it may be the
  /// file as it was before a change: the request waits for that work to end
  /// and then looks for itself, which finds the picture just made when the
  /// file is still the same one.
  CoverRequest request(CoverSubject subject) {
    if (_closed) return CoverRequest.answered(null);
    final fingerprint = subject.fingerprint;
    final fileKey = subject.fileKey;
    final shareKey = subject.shareKey;
    if (_leftAlone(shareKey) || _leftAlone(fileKey)) {
      return CoverRequest.answered(null);
    }
    var job = _jobs[shareKey];
    CoverJob? before;
    if (job == null && fingerprint != null) {
      final ofFile = _jobs[fileKey];
      if (ofFile != null && ofFile.started) {
        before = ofFile;
      } else if (ofFile != null) {
        job = _jobs[shareKey] = ofFile..fingerprint = fingerprint;
      }
    }
    final fresh = job == null;
    job ??= _jobs[shareKey] = CoverJob(subject);
    final request = job.join(_abandon);
    job.asked = ++_asks;
    if (fresh) unawaited(_begin(job, before));
    return request;
  }

  bool _leftAlone(String shareKey) {
    final failed = _failed[shareKey];
    if (failed == null) return false;
    if (DateTime.now().difference(failed) < retryAfter) return true;
    _failed.remove(shareKey);
    return false;
  }

  /// Stops everything: the pictures under way are given up and their files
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
      name: name,
    );
  }();

  /// Looks for the picture of [job] once [before], the work on the same file
  /// that was under way when it was asked for, has ended.
  Future<void> _begin(CoverJob job, CoverJob? before) async {
    if (before != null) {
      await before.ended;
      if (_closed || job.isDone) return;
      if (_leftAlone(job.subject.fileKey)) return _end(job, null);
    }
    await _look(job);
  }

  /// Looks for the picture among those kept; one that is not there waits to
  /// be made.
  Future<void> _look(CoverJob job) async {
    Uint8List? kept;
    try {
      final cache = await _cacheOf();
      CoverLookup? found;
      String? looked;
      // The file may get its fingerprint while the cache is read.
      do {
        looked = job.fingerprint;
        found = await lookUpCover(cache, job.path, looked);
      } while (!_closed && !job.isDone && looked != job.fingerprint);
      if (found == null) return _fail(job);
      job.key = found.key;
      kept = found.kept;
    } on Object catch (error) {
      // The folder cannot be read: the picture is made all the same.
      _log.warning('what is kept could not be read: $error');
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

  /// The picture asked for last of those that may begin now.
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
    // The slot is free once the file is read: keeping the picture is no reason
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
      _log.warning('a picture was not kept: $error');
    }
    if (_closed) return;
    _end(job, bytes);
  }

  /// Makes the picture with the file held: let go of for an operation on it,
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
      return await job.subject.make(abort);
    } on Object catch (error) {
      _log.warning('a picture failed: ${error.runtimeType}');
      return const CoverOutcome.failed();
    }
  }

  /// What the picture is kept under now: the fingerprint's when the file got
  /// one while it waited.
  String _keyOf(CoverJob job) {
    final fingerprint = job.fingerprint;
    return fingerprint == null ? job.key! : coverKeyOfFingerprint(fingerprint);
  }

  void _fail(CoverJob job) {
    final now = DateTime.now();
    _failed[job.shareKey] = now;
    _failed[job.subject.fileKey] = now;
    _end(job, null);
  }

  void _end(CoverJob job, Uint8List? bytes) {
    job.finish(bytes);
    _forget(job);
  }

  void _forget(CoverJob job) =>
      _jobs.removeWhere((_, other) => identical(other, job));
}
