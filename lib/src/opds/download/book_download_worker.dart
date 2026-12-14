/// The isolate that downloads one book (#1521).
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:niman/src/library/book_into_library.dart';
import 'package:niman/src/opds/download/book_download_job.dart';
import 'package:niman/src/opds/download/disk_full.dart';
import 'package:niman/src/opds/download/download_cancelled.dart';
import 'package:niman/src/opds/opds_credentials.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_transport.dart';
import 'package:path/path.dart' as p;

/// The entry point of the isolate: `[job, port]`. It answers on `port` — first
/// its own command port, then progress, and last one message of
/// [DownloadMessage] — and ends.
Future<void> bookDownloadMain(List<Object?> start) async {
  final job = start[0]! as BookDownloadJob;
  final toMain = start[1]! as SendPort;
  final commands = ReceivePort();
  final worker = _Worker(job, toMain);
  commands.listen((command) {
    if (command == DownloadMessage.cancel) worker.cancel();
  });
  toMain.send(commands.sendPort);
  final answer = await worker.run();
  commands.close();
  Isolate.exit(toMain, answer);
}

/// One download: the network on one side, the library's folder on the other.
final class _Worker {
  new(this._job, this._toMain);

  static const Duration _progressEvery = Duration(milliseconds: 100);

  final BookDownloadJob _job;
  final SendPort _toMain;

  final Completer<void> _cancelled = Completer<void>();
  void Function()? _stopBody;

  /// The folders this download made, outermost first: taken away again, if
  /// they are still empty, when it ends without a book.
  final List<Directory> _made = [];

  /// The write in flight: nothing closes the file under it.
  Future<void>? _writing;

  void cancel() {
    if (_cancelled.isCompleted) return;
    _cancelled.complete();
    _stopBody?.call();
  }

  Future<List<Object?>> run() async {
    final temp = File(_job.tempPath);
    RandomAccessFile? file;
    final transport = OpdsTransport(
      catalog: Uri.parse(_job.catalogUrl),
      credentials: _job.username == null
          ? null
          : OpdsCredentials(
              username: _job.username!,
              password: _job.password ?? '',
            ),
      trustedFingerprint: _job.trustedFingerprint,
      timeout: Duration(milliseconds: _job.timeoutMs),
      maxBytes: _job.maxBytes,
    );
    try {
      final stream = await _unlessCancelled(
        transport.stream(Uri.parse(_job.url), accept: _job.accept),
      );
      final type = (stream.contentType ?? '').toLowerCase();
      if (type == 'text/html' || type == 'application/xhtml+xml') {
        await stream.body.listen(null).cancel();
        throw const OpdsProtocolFailure(
          'the address answered with a web page, not a book',
        );
      }
      final total = stream.contentLength;
      if (total != null && total > _job.maxBytes) {
        await stream.body.listen(null).cancel();
        throw OpdsProtocolFailure(
          'the book is larger than ${_job.maxBytes} bytes',
        );
      }
      final directory = await _makeFolder();
      file = await temp.open(mode: FileMode.write);
      final received = await _receive(stream.body, file, total);
      if (total != null && received != total) {
        throw const OpdsNetworkFailure('the book arrived incomplete');
      }
      await file.flush();
      await file.close();
      file = null;
      final placed = await placeBookFile(
        directory: directory,
        folder: _job.folder,
        fileName: _job.fileName,
        temp: temp,
      );
      return [DownloadMessage.done, placed.path, placed.reused];
    } on Object catch (error) {
      await _writing?.catchError((Object _) {});
      await _closeQuietly(file);
      await _discard(temp);
      return _answerFor(error);
    } finally {
      transport.close();
    }
  }

  List<Object?> _answerFor(Object error) {
    return switch (error) {
      DownloadCancelled() => [DownloadMessage.cancelled],
      OpdsFailure() => encodeFailure(error),
      FileSystemException() => encodeFailure(
        OpdsStorageFailure(
          'the book could not be written: '
          '${error.osError?.message ?? error.message}',
          diskFull: isDiskFull(error),
        ),
      ),
      _ => encodeFailure(
        OpdsProtocolFailure('the download failed: ${error.runtimeType}'),
      ),
    };
  }

  /// [work], or a [DownloadCancelled] as soon as the download is cancelled.
  Future<T> _unlessCancelled<T>(Future<T> work) {
    final ended = Completer<T>();
    unawaited(
      work.then(
        (value) {
          if (!ended.isCompleted) ended.complete(value);
        },
        onError: (Object error, StackTrace stack) {
          if (!ended.isCompleted) ended.completeError(error, stack);
        },
      ),
    );
    unawaited(
      _cancelled.future.then((_) {
        if (!ended.isCompleted) ended.completeError(const DownloadCancelled());
      }),
    );
    return ended.future;
  }

  /// The folder the book goes in, made when it is not there; the folders it
  /// had to make are remembered.
  Future<Directory> _makeFolder() async {
    var path = _job.libraryRoot;
    for (final part in _job.folder.split('/')) {
      if (part.isEmpty) continue;
      path = p.join(path, part);
      final directory = Directory(path);
      if (!await directory.exists()) {
        await directory.create();
        _made.add(directory);
      }
    }
    return Directory(path);
  }

  /// Writes [body] to [file], pausing it for each write so that a slow disk
  /// holds the network back instead of piling the bytes up. Answers how many
  /// bytes came.
  Future<int> _receive(
    Stream<List<int>> body,
    RandomAccessFile file,
    int? total,
  ) {
    final finished = Completer<int>();
    var received = 0;
    var lastSent = DateTime.fromMillisecondsSinceEpoch(0);
    Timer? later;
    void report() {
      later = null;
      lastSent = DateTime.now();
      _toMain.send([DownloadMessage.progress, received, total ?? -1]);
    }

    // At most a few a second; a quiet connection still gets its last word.
    void reportSoon() {
      if (later != null) return;
      final wait = _progressEvery - DateTime.now().difference(lastSent);
      if (wait <= Duration.zero) {
        report();
      } else {
        later = Timer(wait, report);
      }
    }

    late final StreamSubscription<List<int>> subscription;
    void fail(Object error, [StackTrace? stack]) {
      if (finished.isCompleted) return;
      finished.completeError(error, stack);
      unawaited(subscription.cancel());
    }

    subscription = body.listen(
      (chunk) {
        subscription.pause();
        final writing = file.writeFrom(chunk);
        _writing = writing;
        unawaited(
          writing.then((_) {
            received += chunk.length;
            reportSoon();
            if (!finished.isCompleted) subscription.resume();
          }, onError: fail),
        );
      },
      onError: fail,
      onDone: () {
        if (!finished.isCompleted) finished.complete(received);
      },
      cancelOnError: true,
    );
    _stopBody = () => fail(const DownloadCancelled());
    if (_cancelled.isCompleted) _stopBody!();
    return finished.future.then((count) {
      later?.cancel();
      _toMain.send([DownloadMessage.progress, count, total ?? -1]);
      return count;
    });
  }

  static Future<void> _closeQuietly(RandomAccessFile? file) async {
    try {
      await file?.close();
    } on FileSystemException {
      // Already closed, or the disk failed: the failure told is the first.
    }
  }

  /// Removes the partial file and the folders this download made, as far as
  /// they are empty.
  Future<void> _discard(File temp) async {
    try {
      if (await temp.exists()) await temp.delete();
    } on FileSystemException {
      // Gone, or held by something else: nothing more to do about it here.
    }
    for (final directory in _made.reversed) {
      try {
        await directory.delete();
      } on FileSystemException {
        // Not empty, or not there: not ours to remove.
      }
    }
  }
}
