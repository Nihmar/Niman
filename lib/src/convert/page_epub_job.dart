/// Builds a web page into an EPUB file in one background worker: the page is
/// converted into its note in memory, the note's pictures and metadata are
/// resolved there, and the book is built in memory on the same isolate. Only
/// progress and the finished bytes cross to the UI isolate.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:meta/meta.dart';
import 'package:niman/src/convert/convert_fence_sources.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/export/epub_book.dart';
import 'package:niman/src/export/epub_note_writer.dart';
import 'package:niman/src/export/epub_web_pictures.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_memory_job.dart';
import 'package:path/path.dart' as p;

/// Builds [page] as an EPUB file on a background isolate, answering its
/// payload — named from the note the page becomes — or null when cancelled.
Future<ExportPayload?> exportPageEpub({
  required HtmlPageRequest page,
  required String language,
  required bool kanban,
  required bool Function() isCancelled,
  required ConvertFenceSources? fences,
  required void Function(String what, double? part) onProgress,
  @visibleForTesting SendPort? probe,
}) async {
  if (isCancelled()) return null;
  final gauge = IsolateGauge.begin(
    'convert "${p.basename(page.source)}" to an EPUB',
  );
  Object? ended;
  final events = ReceivePort();
  final errors = ReceivePort();
  final exits = ReceivePort();
  final answer = Completer<({NoteEpubWritten written, String path})>();
  SendPort? control;

  void settle(Object error) {
    if (!answer.isCompleted) answer.completeError(error);
  }

  events.listen((message) {
    switch (message) {
      case ('ready', final SendPort port):
        control = port;
        if (isCancelled()) port.send('stop');
      case ('progress', final int done, final int total, final String what):
        onProgress(what, total > 0 ? done / total / 2 : null);
      case (
        'todo',
        final List<Object?> sources,
        final String note,
        final SendPort reply,
      ):
        unawaited(() async {
          var blocks = const <String, PrintedFence>{};
          final ask = fences;
          if (ask != null && sources.isNotEmpty) {
            try {
              blocks = await ask(sources.cast<String>(), note);
            } on Object catch (error) {
              // The worker waits for an answer: a failure must travel back
              // as one, or the export would hang until it is stopped.
              reply.send('$error');
              return;
            }
          }
          reply.send(blocks);
        }());
      case ('done', final NoteEpubWritten written, final String path):
        if (!answer.isCompleted) {
          answer.complete((written: written, path: path));
        }
      case ('stopped',):
        settle(const EpubExportCancelled());
      case ('refused', final String reason, final String detail):
        settle(HtmlRefused(HtmlRefusal.values.byName(reason), detail));
      case ('failed', final String error):
        settle(EpubExportFailed(error));
    }
  });
  void died(Object? message) {
    if (answer.isCompleted) return;
    if (isCancelled()) {
      answer.completeError(const EpubExportCancelled());
      return;
    }
    final text = message is List && message.isNotEmpty
        ? '${message.first}'
        : 'the page writer ended without a book';
    answer.completeError(EpubExportFailed(text));
  }

  errors.listen(died);
  exits.listen(died);
  final stop = Timer.periodic(const Duration(milliseconds: 100), (_) {
    if (isCancelled()) control?.send('stop');
  });
  final Isolate isolate;
  try {
    isolate = await Isolate.spawn(
      inApart(_convertPageEpubEntry),
      (
        page: page,
        language: language,
        kanban: kanban,
        events: events.sendPort,
        probe: probe,
      ),
      onError: errors.sendPort,
      onExit: exits.sendPort,
    );
  } on Object catch (error) {
    stop.cancel();
    events.close();
    errors.close();
    exits.close();
    IsolateGauge.finishJob(gauge, error: error);
    rethrow;
  }
  try {
    final result = await answer.future;
    if (isCancelled()) throw const EpubExportCancelled();
    final path = result.path;
    return (
      name: '${p.basenameWithoutExtension(path)}.epub',
      bytes: result.written.bytes.materialize().asUint8List(),
      mimeType: 'application/epub+zip',
    );
  } on Object catch (error) {
    ended = error;
    rethrow;
  } finally {
    stop.cancel();
    isolate.kill();
    events.close();
    errors.close();
    exits.close();
    IsolateGauge.finishJob(gauge, error: ended);
  }
}

typedef _PageEpubJob = ({
  HtmlPageRequest page,
  String language,
  bool kanban,
  SendPort events,
  SendPort? probe,
});

/// The worker's entry: converts the page to its note in memory, then builds
/// that note into its EPUB, all on this isolate.
Future<void> _convertPageEpubEntry(_PageEpubJob job) async {
  final events = job.events;
  job.probe?.send(Isolate.current.controlPort);
  final control = ReceivePort();
  var stopped = false;
  control.listen((message) {
    if (message == 'stop') stopped = true;
  });
  events.send(('ready', control.sendPort));
  try {
    final note = await convertHtmlInMemory(
      job.page,
      stopped: () => stopped,
      progress: (progress) => events.send((
        'progress',
        progress.done,
        progress.total,
        progress.what,
      )),
    );
    if (stopped) throw const HtmlConvertStopped();
    final sources = ExportSources.fenceSources(note.text);
    var todo = const <String, PrintedFence>{};
    if (sources.isNotEmpty) {
      final reply = ReceivePort();
      events.send(('todo', sources, note.path, reply.sendPort));
      final answer = await reply.first;
      reply.close();
      if (answer is! Map) {
        throw EpubExportFailed('the todo blocks could not be read: $answer');
      }
      todo = {
        for (final entry in answer.entries)
          '${entry.key}': entry.value as PrintedFence,
      };
    }
    if (stopped) throw const HtmlConvertStopped();
    final title = p.basenameWithoutExtension(note.path);
    final coverTarget = epubMetadataOf(note.text).cover;
    final cover = coverTarget == null
        ? null
        : await ExportSources.picturePath(
            target: coverTarget,
            notePath: note.path,
            root: '',
            held: note.pictures,
          );
    final pictures = await ExportSources.imagePaths(
      text: note.text,
      notePath: note.path,
      root: '',
      held: note.pictures,
    );
    if (stopped) throw const HtmlConvertStopped();
    final written = await writeNoteEpubInMemory((
      text: note.text,
      title: title,
      libraryPath: note.path,
      language: job.language,
      cover: cover,
      pictures: pictures,
      held: note.pictures,
      fences: todo,
      kanban: job.kanban,
    ), () => stopped);
    events.send(('done', written, note.path));
  } on HtmlConvertStopped {
    events.send(('stopped',));
  } on HtmlRefused catch (refused) {
    events.send(('refused', refused.reason.name, refused.detail));
  } on EpubExportCancelled {
    events.send(('stopped',));
  } on EpubPicturesStopped {
    events.send(('stopped',));
  } on EpubExportFailed catch (failed) {
    events.send(('failed', failed.message));
  } on Object catch (error) {
    events.send(('failed', '$error'));
  } finally {
    control.close();
  }
}
