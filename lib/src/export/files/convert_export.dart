/// A conversion of several notes into one file each, running on its own
/// isolate (#1547): the handle the UI side holds.
///
/// The files are loose — beside their notes or in a new folder — not a zip or
/// a book. The isolate says what it does one fact at a time and this side
/// keeps the account: what is written, what failed, what a kill would leave
/// behind. A stop keeps the finished files.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_tree.dart';
import 'package:niman/src/export/export_tree_printer.dart' show TreeExportPrint;
import 'package:niman/src/export/files/convert_job.dart';
import 'package:niman/src/export/files/convert_messages.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:niman/src/export/files/convert_request.dart';
import 'package:niman/src/export/files/convert_result.dart';
import 'package:niman/src/export/files/convert_writer.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/export/pdf_webview.dart';

const AppLogger _log = AppLogger(name: 'convert');

/// What the index is told of the files written: a batch of them, absolute.
///
/// A file in a folder the index has no row for is fine: the index upserts the
/// note and makes the folder's rows (`indexer.applyEvents`), so a caller that
/// passes `LibrarySession.wrote(root: …, files: files)` for each batch needs
/// to tell it nothing else — a new folder included. Only the files are
/// handed over: the hidden temp names of a write in progress never are.
typedef ConvertWritten = Future<void> Function(List<String> files);

/// One conversion, running.
final class ConvertExport {
  new _(
    this._isolate,
    this._request,
    this._events,
    this._errors,
    this._exits,
    this._resolve,
    this._onWritten,
    this._batchSize,
    this._batchEvery,
  ) : progress = ValueNotifier<ExportProgress?>(null);

  final Isolate _isolate;
  final ConvertRequest _request;
  final ReceivePort _events;
  final ReceivePort _errors;
  final ReceivePort _exits;
  final ConvertResolver? _resolve;
  final ConvertWritten? _onWritten;
  final int _batchSize;
  final Duration _batchEvery;

  /// How far it has got; null until the first note is done.
  final ValueNotifier<ExportProgress?> progress;

  /// Where a pause has got to: [ConvertHold.waiting] is the isolate at rest
  /// between two notes, which is when the app may be left.
  final ValueNotifier<ConvertHold> hold = ValueNotifier<ConvertHold>(
    ConvertHold.released,
  );

  /// Whether a stop had to kill the isolate: it did not end within the grace
  /// a stop gives it, so a print that cannot be interrupted was in hand.
  @visibleForTesting
  bool get killed => _killed;
  bool _killed = false;

  final Completer<ConvertResult> _done = Completer<ConvertResult>();
  bool _cancelled = false;
  bool _settling = false;
  bool _held = false;
  SendPort? _cancelPort;

  ConvertPlan _plan = const ConvertPlan(entries: <ConvertPlanEntry>[]);
  final List<String> _written = <String>[];
  final Set<String> _writtenNotes = <String>{};
  final List<ExportFailure> _failures = <ExportFailure>[];
  ConvertEnd? _end;
  Object? _abort;

  /// What a kill would leave: the hidden file being written, the folder the
  /// PDF pages are printed in, and the folders the run made.
  String? _temp;
  String? _scratch;
  final List<String> _made = <String>[];

  List<String> _batch = <String>[];
  Timer? _batchTimer;
  Future<void> _telling = Future<void>.value();

  /// Completes when the run is over: with what it did, and what it left
  /// out. A stop completes it too, with `stopped` — the files already
  /// written are kept.
  ///
  /// Errors with [ConvertNoNotes] when there was nothing to convert, and
  /// with [ConvertAborted] — carrying what was written before — when a print
  /// engine that was there is gone, or the isolate dies on its own.
  Future<ConvertResult> get done => _done.future;

  /// Whether the run is over, however it ended.
  bool get isOver => _done.isCompleted;

  /// Starts converting by [request].
  ///
  /// [resolve] answers what the isolate cannot know — where a note's
  /// pictures are, what its `todo` fences list (`convertResolver`); without
  /// one a picture stays as the note wrote it. [onWritten] is told of the
  /// files written, a batch at a time ([ConvertWritten]): every
  /// [batchSize] files, or [batchEvery] after the first of a batch, and
  /// once more at the end, before [done] answers.
  ///
  /// With no print engine at all — PDF with neither [ConvertRequest.engine]
  /// nor a system WebView — it throws [TreeExportNoEngine], as the folder's
  /// export does: the drawn fallback paints on the UI isolate and cannot run
  /// here.
  static Future<ConvertExport> start(
    ConvertRequest request, {
    ConvertResolver? resolve,
    ConvertWritten? onWritten,
    int batchSize = 32,
    Duration batchEvery = const Duration(seconds: 2),
  }) async {
    if (request.format == ExportFormat.pdf &&
        request.engine == null &&
        !systemWebViewPrints) {
      throw const TreeExportNoEngine();
    }
    final events = ReceivePort();
    final errors = ReceivePort();
    final exits = ReceivePort();
    final isolate = await Isolate.spawn(
      inApart(convertJob),
      (request: request, events: events.sendPort),
      onError: errors.sendPort,
      onExit: exits.sendPort,
    );
    return ConvertExport._(
      isolate,
      request,
      events,
      errors,
      exits,
      resolve,
      onWritten,
      batchSize,
      batchEvery,
    ).._listen();
  }

  void _listen() {
    final gauge = IsolateGauge.begin('convert ${_request.format.name}');
    _events.listen((message) {
      switch (message) {
        case SendPort():
          _cancelPort = message;
          // A pause asked for before the isolate was listening.
          if (_held) message.send(true);
        case ConvertPlanned():
          _plan = message.plan;
        case ConvertWrote():
          _written.add(message.path);
          _writtenNotes.add(message.note);
          _tell(message.path);
        case ExportFailure():
          _failures.add(message);
        case ExportProgress():
          progress.value = message;
        case ConvertHoldNotice():
          hold.value = message.state;
        case ConvertMadeFolder():
          _made.add(message.path);
        case ConvertTemp():
          _temp = message.path;
        case ConvertScratch():
          _scratch = message.path;
        case ConvertAsk():
          unawaited(_answer(message));
        case ConvertEnded():
          _end = message.end;
          unawaited(_settle(gauge));
        case ConvertNoNotes():
          unawaited(_settle(gauge, error: message));
        case TreeExportNoEngine():
          _abort = message;
          unawaited(_settle(gauge));
        case TreeExportPrint():
          // The isolate's page, printed here: see [TreeExportPrint].
          unawaited(message.serve());
        default:
          break;
      }
    });
    _errors.listen((message) {
      _abort = message is List && message.isNotEmpty ? message.first : message;
      unawaited(_settle(gauge));
    });
    _exits.listen((_) => unawaited(_settle(gauge)));
  }

  /// The UI side's answer to a question of the isolate.
  Future<void> _answer(ConvertAsk ask) async {
    ConvertAnswer answer;
    try {
      final resolve = _resolve;
      answer = resolve == null ? const ConvertAnswer() : await resolve(ask);
    } on Object catch (error) {
      answer = ConvertAnswer.failed(failureReason(error));
    }
    ask.reply.send(answer);
  }

  /// Keeps [path] for the index: handed over when [_batchSize] are waiting,
  /// or [_batchEvery] after the first.
  void _tell(String path) {
    if (_onWritten == null) return;
    _batch.add(path);
    if (_batch.length >= _batchSize) {
      _flush();
    } else {
      _batchTimer ??= Timer(_batchEvery, _flush);
    }
  }

  void _flush() {
    _batchTimer?.cancel();
    _batchTimer = null;
    final files = _batch;
    final tell = _onWritten;
    if (files.isEmpty || tell == null) return;
    _batch = <String>[];
    // One at a time, in order: an index told of a batch while it applies
    // the last one only queues them.
    _telling = _telling.then((_) async {
      try {
        await tell(files);
      } on Object catch (error) {
        // What was written is on disk: the next walk finds it.
        _log.warning('the index was not told of ${files.length} files: $error');
      }
    });
  }

  Future<void> _settle(int gauge, {Object? error}) async {
    if (_settling) return;
    _settling = true;
    IsolateGauge.finishJob(gauge, error: error ?? _abort);
    _events.close();
    _errors.close();
    _exits.close();
    if (_end == null) {
      // The isolate did not get to say it was over: a kill, or a death. What
      // it was holding is cleaned up here.
      await _cleanUp();
    }
    _flush();
    await _telling;
    final end = _end ?? ConvertEnd.cancelled;
    final result = ConvertResult(
      written: _written,
      failures: _failures,
      unfinished: _unfinished(),
      end: end,
      plan: _plan,
    );
    if (error != null) {
      _done.completeError(error);
    } else if (_end == null && !_cancelled) {
      // It ended with no word and nobody asked: a death, or the engine going
      // — what it wrote is not lost.
      _done.completeError(
        ConvertAborted(
          _abort ?? StateError('the conversion ended without a word'),
          result,
        ),
      );
    } else {
      _done.complete(result);
    }
    progress.dispose();
    hold.dispose();
  }

  /// The notes the run was to convert and neither wrote nor failed.
  List<String> _unfinished() {
    final failed = {for (final failure in _failures) failure.path};
    final only = _request.only;
    return [
      for (final entry in _plan.entries)
        if ((only == null || only.contains(entry.note)) &&
            !_writtenNotes.contains(entry.note) &&
            !failed.contains(entry.note))
          entry.note,
    ];
  }

  /// Removes what a killed isolate left: the half-written temp, the scratch
  /// folder and the folders it made that hold nothing.
  Future<void> _cleanUp() async {
    final temp = _temp;
    if (temp != null) {
      try {
        await File(temp).delete();
      } on FileSystemException {
        // Never created, or already renamed in.
      }
    }
    final scratch = _scratch;
    if (scratch != null) {
      try {
        await Directory(scratch).delete(recursive: true);
      } on FileSystemException {
        // A temp folder left behind is not the run's failure.
      }
    }
    await removeEmptyFolders(_made);
  }

  /// Whether the run is held between two notes.
  bool get isPaused => _held && !isOver;

  /// Holds the run before the next note: the one in hand is finished first,
  /// so nothing is half-written. A phone does this when the app leaves the
  /// screen, where the system takes the work away.
  void pause() {
    if (_held || isOver || _cancelled) return;
    _held = true;
    _cancelPort?.send(true);
  }

  /// Lets a held run go on with the next note.
  void resume() {
    if (!_held) return;
    _held = false;
    if (!isOver) _cancelPort?.send(false);
  }

  /// Stops the run, keeping the files already written.
  ///
  /// The isolate is asked to stop between two notes — nothing is then
  /// half-written — and given a short grace; a run stuck in a print that
  /// cannot be interrupted is killed instead, and the temp file of the note
  /// in hand is removed here. [done] completes with `stopped`.
  Future<void> cancel() async {
    if (_done.isCompleted || _cancelled) return;
    _cancelled = true;
    if (_request.format == ExportFormat.pdf && systemWebViewPrints) {
      // The platform print is on the main thread and the isolate waits on
      // it: stopping it is what frees the bridge for the next export.
      unawaited(WebViewPdfPrinter.cancel());
    }
    final mailbox = _cancelPort;
    if (mailbox != null) {
      mailbox.send(null);
      try {
        await _done.future.timeout(const Duration(seconds: 3));
        return;
      } on TimeoutException {
        // A print that will not come back: kill rather than hold the run
        // open.
      } on Object {
        // It ended on its own: nothing left to stop.
        return;
      }
    }
    _killed = true;
    _isolate.kill(priority: Isolate.immediate);
    await _done.future.then<void>((_) {}, onError: (Object _) {});
  }
}
