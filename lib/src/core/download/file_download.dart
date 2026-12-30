import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:niman/src/core/download/download_files.dart';
import 'package:niman/src/core/run_apart.dart';

/// A download running in its own isolate: a transcription model, the OCR
/// engine, an OCR language.
///
/// The weights are 75 MB to 3 GB. Streaming them on the UI isolate would
/// push every chunk through the heap the frames are built from, so the
/// HTTP read and the file write both happen in a spawned isolate, which
/// reports progress back a few times a second.
///
/// The file is written as `<target>.part` and renamed to [target] only
/// when the byte count matches the announced size, and the SHA-256 the
/// catalog pins when it pins one: a finished name is always a whole,
/// genuine file ([DownloadFiles] relies on it). A failure keeps the
/// partial file, and the next download of the same target resumes it
/// with an HTTP `Range` request: Android freezes an app that leaves the
/// foreground, which drops the connection, and starting a 466 MB model
/// over each time would never finish.
///
/// The isolate owns the partial file, so it is the one to end: [cancel]
/// and [stop] ask it to stop, and it closes the file (and removes it, for
/// a cancel) before it exits. Killing it from outside would leave its
/// handle open for a while, which Windows refuses to delete, and let it
/// write once more after the delete.
final class FileDownload {
  new _(this._isolate, this._port, this._exit, this.target, this._stopTimeout);

  /// Starts downloading [uri] into [target], resuming a partial file.
  ///
  /// [onHeaders] gets the file's full size (null when the server sends
  /// none), the time to the first response and the byte offset it
  /// resumed from; [onProgress] the bytes on disk so far, throttled to
  /// about [progressInterval]. With [sha256] the finished file must hash
  /// to it, or it is deleted and the download fails for good. An isolate
  /// that does not answer a stop within [stopTimeout] is killed.
  static Future<FileDownload> start({
    required Uri uri,
    required String target,
    required void Function(int received) onProgress,
    String? sha256,
    void Function(int? total, int elapsedMs, int resumedFrom)? onHeaders,
    Duration progressInterval = const Duration(milliseconds: 250),
    Duration stallTimeout = const Duration(seconds: 30),
    Duration stopTimeout = const Duration(seconds: 5),
  }) => _launch<_Request>(
    entry: _run,
    message: (port) => _Request(
      port,
      uri.toString(),
      target,
      progressInterval.inMilliseconds,
      stallTimeout.inMilliseconds,
      sha256,
    ),
    target: target,
    onProgress: onProgress,
    onHeaders: onHeaders,
    stopTimeout: stopTimeout,
  );

  /// Runs [entry] in place of the download, to try the fallback that
  /// kills an isolate that does not answer a stop.
  @visibleForTesting
  static Future<FileDownload> startForTest({
    required void Function((SendPort, String)) entry,
    required String target,
    required Duration stopTimeout,
  }) => _launch<(SendPort, String)>(
    entry: entry,
    message: (port) => (port, target),
    target: target,
    onProgress: (_) {},
    stopTimeout: stopTimeout,
  );

  static Future<FileDownload> _launch<M>({
    required void Function(M) entry,
    required M Function(SendPort) message,
    required String target,
    required void Function(int received) onProgress,
    required Duration stopTimeout,
    void Function(int? total, int elapsedMs, int resumedFrom)? onHeaders,
  }) async {
    final port = ReceivePort();
    final exit = ReceivePort();
    final isolate = await Isolate.spawn(
      inApart(entry),
      message(port.sendPort),
      onExit: exit.sendPort,
      debugName: 'file-download',
    );
    final download = FileDownload._(isolate, port, exit, target, stopTimeout);
    // A cancel before anyone awaits [done] must not surface as an
    // unhandled error; later listeners still receive it.
    download._done.future.ignore();
    port.listen((message) {
      switch (message) {
        case ('control', final SendPort control):
          download._control = control;
          if (download._discard case final discard?) {
            control.send(('stop', discard));
          }
        case ('headers', final int? total, final int ms, final int from):
          onHeaders?.call(total, ms, from);
        case ('progress', final int received):
          onProgress(received);
        case ('done', final int bytes):
          download._finish(bytes: bytes);
        case ('cancelled', final bool removed):
          download
            .._cleaned = removed
            .._finish(error: const DownloadCancelled());
        case ('error', final String reason, final bool transient):
          download._finish(
            error: DownloadException(reason, transient: transient),
          );
      }
    });
    exit.listen((_) => unawaited(download._exited()));
    return download;
  }

  final Isolate _isolate;
  final ReceivePort _port;
  final ReceivePort _exit;
  final Duration _stopTimeout;

  /// Where the finished file lands.
  final String target;

  final Completer<int> _done = Completer<int>();
  final Completer<void> _gone = Completer<void>();
  SendPort? _control;

  /// Null until a stop is asked for, then whether to remove the partial
  /// file.
  bool? _discard;

  /// Whether the isolate did what was asked of the partial file itself.
  bool _cleaned = false;
  Timer? _fallback;

  /// Completes with the file's size once it is in place; fails with
  /// [DownloadException], or [DownloadCancelled] after [cancel].
  Future<int> get done => _done.future;

  /// Stops the download and removes its partial file: unlike a failure, a
  /// cancel means the bytes are not wanted. Completes once the isolate is
  /// gone, so nothing holds the file and nothing writes to it any more.
  Future<void> cancel() => _end(discard: true);

  /// Stops the download and keeps its partial file for a later resume
  /// (the app shutting down). Completes once the isolate is gone and has
  /// let go of the file.
  Future<void> stop() => _end(discard: false);

  Future<void> _end({required bool discard}) {
    if (_done.isCompleted) return _gone.future;
    // A cancel after a stop upgrades it: the isolate honours either.
    if (_discard == null || (discard && _discard == false)) {
      _discard = discard;
      _control?.send(('stop', discard));
      _fallback ??= Timer(_stopTimeout, () {
        // It did not answer: stuck somewhere that never yields. A kill
        // cannot be refused, and its exit is what is waited for. A handle
        // it held then stays open, which is why it is not the first
        // resort.
        _isolate.kill(priority: Isolate.immediate);
      });
    }
    return _gone.future;
  }

  Future<void> _exited() async {
    _fallback?.cancel();
    // Killed before it could clean up; its handles died with it.
    if ((_discard ?? false) && !_cleaned) {
      await DownloadFiles.deletePart(target);
    }
    _exit.close();
    _finish(
      error: _discard != null
          ? const DownloadCancelled()
          : const DownloadException(
              'download stopped unexpectedly',
              transient: true,
            ),
    );
    _gone.complete();
  }

  void _finish({int? bytes, Object? error}) {
    if (_done.isCompleted) return;
    _port.close();
    if (error != null) {
      _done.completeError(error);
    } else {
      _done.complete(bytes);
    }
  }
}

/// A download that failed; [reason] is short and safe to log.
final class DownloadException implements Exception {
  /// Creates the failure with [reason].
  const new(this.reason, {this.transient = false});

  /// What went wrong.
  final String reason;

  /// Whether trying again may work: the network, a timeout, a server
  /// error, a connection cut short. The partial file is kept for it.
  final bool transient;

  @override
  String toString() =>
      'DownloadException: $reason${transient ? ' (transient)' : ''}';
}

/// A download stopped by [FileDownload.cancel].
final class DownloadCancelled implements Exception {
  /// Creates the cancellation.
  const new();

  @override
  String toString() => 'DownloadCancelled';
}

final class _Request {
  const new(
    this.port,
    this.uri,
    this.target,
    this.progressMs,
    this.stallMs,
    this.sha256,
  );

  final SendPort port;
  final String uri;
  final String target;
  final int progressMs;
  final int stallMs;
  final String? sha256;
}

/// The stop the parent asked for, seen from the download isolate.
final class _StopSignal {
  final Completer<void> _asked = Completer<void>();

  /// Whether the partial file goes too.
  bool discard = false;

  /// Records a stop; a later one that discards upgrades an earlier one.
  void ask({required bool discard}) {
    this.discard = this.discard || discard;
    if (!_asked.isCompleted) _asked.complete();
  }

  /// Throws [_Stopped] once a stop was asked for.
  void check() {
    if (_asked.isCompleted) throw const _Stopped();
  }

  /// [work]'s result, or [_Stopped] as soon as a stop is asked for: a
  /// stalled connection must not hold the stop for its whole timeout.
  Future<T> guard<T>(Future<T> work) {
    check();
    return Future.any<T>([
      work,
      _asked.future.then<T>((_) => throw const _Stopped()),
    ]);
  }
}

final class _Stopped implements Exception {
  const new();
}

Future<void> _run(_Request request) async {
  final port = request.port;
  final stall = Duration(milliseconds: request.stallMs);
  final clock = Stopwatch()..start();
  final client = HttpClient()..connectionTimeout = stall;
  final part = File('${request.target}${DownloadFiles.partSuffix}');
  final control = ReceivePort();
  final stop = _StopSignal();
  control.listen((message) {
    if (message case ('stop', final bool discard)) {
      stop.ask(discard: discard);
    }
  });
  port.send(('control', control.sendPort));
  RandomAccessFile? out;
  try {
    final existing = part.existsSync() ? part.lengthSync() : 0;
    final httpRequest = await stop.guard(client.getUrl(Uri.parse(request.uri)));
    if (existing > 0) {
      httpRequest.headers.set(HttpHeaders.rangeHeader, 'bytes=$existing-');
    }
    final response = await stop.guard(httpRequest.close().timeout(stall));
    final status = response.statusCode;
    final int from;
    final int? total;
    if (existing > 0 && status == HttpStatus.partialContent) {
      from = existing;
      total =
          _totalOf(response.headers.value(HttpHeaders.contentRangeHeader)) ??
          (response.contentLength < 0
              ? null
              : existing + response.contentLength);
    } else if (status == HttpStatus.ok) {
      // No range support, or nothing to resume: start over.
      from = 0;
      total = response.contentLength < 0 ? null : response.contentLength;
    } else {
      if (status == HttpStatus.requestedRangeNotSatisfiable) {
        // The partial file does not fit the file any more.
        part.deleteSync();
      }
      await stop.guard(response.drain<void>());
      port.send((
        'error',
        'HTTP $status',
        status >= 500 ||
            status == HttpStatus.requestTimeout ||
            status == HttpStatus.tooManyRequests ||
            status == HttpStatus.requestedRangeNotSatisfiable,
      ));
      return;
    }
    port.send(('headers', total, clock.elapsedMilliseconds, from));
    part.parent.createSync(recursive: true);
    final file = out = part.openSync(
      mode: from > 0 ? FileMode.append : FileMode.write,
    );
    var received = from;
    var lastReport = 0;
    final chunks = StreamIterator(
      response.timeout(
        stall,
        onTimeout: (events) => events.addError(
          TimeoutException('no data for ${request.stallMs} ms'),
        ),
      ),
    );
    try {
      while (await stop.guard(chunks.moveNext())) {
        final chunk = chunks.current;
        await file.writeFrom(chunk);
        received += chunk.length;
        final now = clock.elapsedMilliseconds;
        if (now - lastReport >= request.progressMs) {
          lastReport = now;
          port.send(('progress', received));
        }
      }
    } finally {
      // Hangs up on the server when the loop ends early.
      await chunks.cancel();
    }
    await file.close();
    out = null;
    port.send(('progress', received));
    if (total != null && received < total) {
      port.send(('error', 'incomplete: $received of $total bytes', true));
      return;
    }
    if (total != null && received > total) {
      part.deleteSync();
      port.send(('error', 'too long: $received of $total bytes', true));
      return;
    }
    final expected = request.sha256;
    if (expected != null) {
      final actual = await _hashPart(part, stop);
      if (actual != expected) {
        // Not a resume candidate: the bytes on disk are the wrong ones.
        part.deleteSync();
        port.send(('error', 'sha256 mismatch: got $actual', false));
        return;
      }
    }
    stop.check();
    await part.rename(request.target);
    port.send(('done', received));
  } on _Stopped {
    await _closeQuietly(out);
    var removed = !stop.discard;
    if (stop.discard) {
      try {
        if (part.existsSync()) part.deleteSync();
        removed = true;
      } on FileSystemException {
        // The parent tries again once this isolate is gone.
      }
    }
    port.send(('cancelled', removed));
  } on Object catch (error) {
    await _closeQuietly(out);
    // The partial file stays: the next attempt resumes from it. Progress
    // is throttled, so report what actually reached the disk.
    try {
      if (part.existsSync()) port.send(('progress', part.lengthSync()));
    } on FileSystemException {
      // The size is only for the page; the resume reads it again.
    }
    port.send((
      'error',
      _short(error),
      error is SocketException ||
          error is HttpException ||
          error is TimeoutException,
    ));
  } finally {
    client.close(force: true);
    control.close();
  }
}

/// The SHA-256 of [file], read in chunks that yield, so a stop is heard
/// between them and the file is let go of before the isolate ends: a kill
/// in the middle would leave the handle open on Windows.
Future<String> _hashPart(File file, _StopSignal stop) async {
  final digest = _DigestBox();
  final sink = sha256.startChunkedConversion(digest);
  final chunks = StreamIterator(file.openRead());
  try {
    while (await stop.guard(chunks.moveNext())) {
      sink.add(chunks.current);
    }
  } finally {
    await chunks.cancel();
  }
  sink.close();
  return digest.value.toString();
}

final class _DigestBox implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}

Future<void> _closeQuietly(RandomAccessFile? file) async {
  try {
    await file?.close();
  } on Object {
    // The write already failed; the reason reported is what matters.
  }
}

/// The full size from a `Content-Range: bytes 100-199/1234` header.
int? _totalOf(String? contentRange) {
  if (contentRange == null) return null;
  final slash = contentRange.lastIndexOf('/');
  if (slash < 0) return null;
  return int.tryParse(contentRange.substring(slash + 1).trim());
}

/// The failure without stack or URL noise, for the page and the log.
String _short(Object error) => switch (error) {
  SocketException(:final message, :final osError) =>
    'network: ${osError?.message ?? message}',
  HttpException(:final message) => 'http: $message',
  TimeoutException(:final message) => 'timeout: ${message ?? ''}',
  FileSystemException(:final message, :final osError) =>
    'disk: ${osError?.message ?? message}',
  _ => error.toString(),
};
