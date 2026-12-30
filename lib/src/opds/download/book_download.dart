/// One download of a book into the library (#1521).
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/opds/download/book_download_job.dart';
import 'package:niman/src/opds/download/book_download_worker.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/opds/download/download_cancelled.dart';
import 'package:niman/src/opds/download/download_progress.dart';
import 'package:niman/src/opds/download/downloaded_book.dart';
import 'package:niman/src/opds/opds_failure.dart';

/// A book being taken from a catalog into the library, on a background
/// isolate: the bytes go to a hidden file in the book's folder and the file is
/// renamed in when it is whole, so the watcher and the sync see one complete
/// book.
///
/// It starts as soon as it is made. [progress] follows it, [cancel] stops it,
/// [result] says how it ended: with the [DownloadedBook], or by throwing an
/// [OpdsFailure] — [OpdsAuthFailure], [OpdsCertificateFailure],
/// [OpdsNetworkFailure] (a server error has a `status` of 500 or more),
/// [OpdsStorageFailure] for a full disk or a folder that cannot be written —
/// or a [DownloadCancelled]. However it ends, no partial file is left, and no
/// folder that only it made.
final class BookDownload {
  /// A download of the entry [entryId] of the catalog [catalogId]: `prepare`
  /// decides where it goes and with what account, and the book's origin is
  /// recorded in [origins] once it is in.
  ///
  /// Made by `BookDownloads.start`; nothing else needs to make one.
  new({
    required this.catalogId,
    required this.entryId,
    required this.title,
    required this.origins,
    required this._prepare,
  }) {
    _result.future.ignore();
    unawaited(_run());
  }

  /// The catalog's id.
  final String catalogId;

  /// The OPDS entry's id.
  final String entryId;

  /// The entry's title, for a list of what is being downloaded.
  final String title;

  /// Where the book's origin is recorded.
  final BookOrigins origins;

  final Future<BookDownloadJob> Function() _prepare;
  final ValueNotifier<DownloadProgress> _progress = ValueNotifier(
    DownloadProgress.none,
  );
  final Completer<DownloadedBook> _result = Completer<DownloadedBook>();

  SendPort? _commands;
  Isolate? _isolate;
  String? _tempPath;
  bool _cancelled = false;
  Future<void> _recording = Future<void>.value();

  static const AppLogger _log = AppLogger(name: 'opds-download');

  /// How far it has got.
  ValueListenable<DownloadProgress> get progress => _progress;

  /// How it ended: the book, or an [OpdsFailure] or [DownloadCancelled]
  /// thrown. Nothing is reported as unhandled when nobody listens.
  Future<DownloadedBook> get result => _result.future;

  /// Whether it has ended, one way or another.
  bool get isFinished => _result.isCompleted;

  /// Stops it. The partial file is gone when [result] completes, with a
  /// [DownloadCancelled]; a download that was already whole is a download.
  void cancel() {
    if (_cancelled || isFinished) return;
    _cancelled = true;
    _sendCancel();
  }

  /// Tells the isolate, once there is one to tell: a download cancelled
  /// before that is stopped when its isolate says hello.
  void _sendCancel() {
    final commands = _commands;
    if (commands == null) return;
    commands.send(DownloadMessage.cancel);
    // The isolate answers at once; one that does not is stopped.
    Timer(const Duration(seconds: 5), _abandon);
  }

  Future<void> _run() async {
    try {
      final job = await _prepare();
      if (_cancelled) return _finish(error: const DownloadCancelled());
      _tempPath = job.tempPath;
      await _work(job);
    } on Object catch (error) {
      if (error is OpdsFailure || error is DownloadCancelled) {
        _finish(error: error);
      } else {
        _log.warning('a download did not start: ${error.runtimeType}');
        _finish(
          error: OpdsProtocolFailure(
            'the download did not start: ${error.runtimeType}',
          ),
        );
      }
    }
  }

  Future<void> _work(BookDownloadJob job) async {
    final inbox = ReceivePort();
    final exited = ReceivePort();
    final ended = Completer<void>();
    inbox.listen((message) {
      if (message is SendPort) {
        _commands = message;
        if (_cancelled) _sendCancel();
      } else if (message is List<Object?>) {
        _onMessage(message, job);
        if (message.first != DownloadMessage.progress && !ended.isCompleted) {
          ended.complete();
        }
      }
    });
    exited.listen((_) {
      if (!ended.isCompleted) ended.complete();
    });
    try {
      _isolate = await Isolate.spawn(inApart(bookDownloadMain), [
        job,
        inbox.sendPort,
      ], onExit: exited.sendPort);
      await ended.future;
      await _recording;
    } finally {
      inbox.close();
      exited.close();
      _isolate = null;
    }
    if (!isFinished) {
      // The isolate went without a word.
      await _removeTemp();
      _finish(
        error: _cancelled
            ? const DownloadCancelled()
            : const OpdsProtocolFailure('the download stopped'),
      );
    }
  }

  void _onMessage(List<Object?> message, BookDownloadJob job) {
    switch (message.first) {
      case DownloadMessage.progress:
        final total = message[2]! as int;
        _progress.value = DownloadProgress(
          message[1]! as int,
          total < 0 ? null : total,
        );
      case DownloadMessage.done:
        _recording = _completed(message[1]! as String, message[2] == true, job);
      case DownloadMessage.cancelled:
        _finish(error: const DownloadCancelled());
      default:
        _finish(error: decodeFailure(message));
    }
  }

  Future<void> _completed(String path, bool reused, BookDownloadJob job) async {
    final origin = BookOrigin(
      catalogId: catalogId,
      entryId: entryId,
      url: job.url,
      at: DateTime.now().toUtc(),
    );
    try {
      await origins.record(path, origin);
    } on Object catch (error) {
      // The book is in the library; only the note of where it came from is
      // missing.
      _log.warning('could not record where $path came from: $error');
    }
    _finish(
      book: DownloadedBook(path: path, reused: reused, origin: origin),
    );
  }

  /// Stops an isolate that did not answer a cancel, and cleans up after it.
  void _abandon() {
    if (isFinished) return;
    _isolate?.kill(priority: Isolate.immediate);
    unawaited(
      _removeTemp().whenComplete(
        () => _finish(error: const DownloadCancelled()),
      ),
    );
  }

  Future<void> _removeTemp() async {
    final path = _tempPath;
    if (path == null) return;
    try {
      await File(path).delete();
    } on FileSystemException {
      // Never made, or already gone.
    }
  }

  void _finish({DownloadedBook? book, Object? error}) {
    if (_result.isCompleted) return;
    if (book != null) {
      _result.complete(book);
    } else {
      _result.completeError(error!);
    }
  }
}
