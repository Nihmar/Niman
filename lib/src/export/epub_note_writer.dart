/// A note's EPUB container, written on a background isolate (#1305).
///
/// Writing the zip is the slow part of a note's export: every picture is
/// opened and read, and the page is typeset. On a phone with fifty photos that
/// is seconds, and none of it belongs on the UI isolate (AGENTS.md: no disk
/// I/O there). What the UI isolate keeps is what only it can do — resolving
/// the pictures' paths, where the link index is — and it hands the writer
/// plain strings and maps.
///
/// The book is made in memory, since it is handed on as bytes for the save:
/// no file is written here.
///
/// The writer is cooperative about a stop, as the folder export is: the
/// parent asks, the isolate looks between its stages — before the book,
/// between the pictures, after the page is built — and answers with
/// [EpubExportCancelled] rather than a book.
library;

import 'dart:async';
import 'dart:isolate';

import 'package:meta/meta.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/export/epub_book.dart';
import 'package:niman/src/export/epub_container.dart';
import 'package:niman/src/export/epub_note_chapters.dart';
import 'package:niman/src/export/epub_web_pictures.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/note_html.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/links/held_pictures.dart';

/// The folder the book's chapters sit in, in the container.
const String _chapterDir = 'OEBPS/text';

/// The user stopped a note's EPUB export: no file is written.
final class EpubExportCancelled implements Exception {
  /// Creates the cancellation.
  const new();

  /// What a log line reads.
  @override
  String toString() => 'EPUB export cancelled';
}

/// The writer failed: what an isolate can say of an error, which is its
/// text.
final class EpubExportFailed implements Exception {
  /// Creates the failure with [message], the isolate's own error text.
  const new(this.message);

  /// What went wrong, as the isolate saw it.
  final String message;

  /// What a log line reads.
  @override
  String toString() => 'EPUB export failed: $message';
}

/// What the writer is asked: everything resolved already, plain strings,
/// lists and records.
///
/// `pictures` are the absolute paths of the pictures the note shows, by the
/// target as the note writes it; `cover` the cover's path, or null. With
/// `held`, they are paths in it instead, and nothing is read from the disk.
/// `libraryPath` names the book (`EpubBook.start`).
typedef NoteEpubJob = ({
  String text,
  String title,
  String libraryPath,
  String language,
  String? cover,
  Map<String, String> pictures,
  HeldPictures? held,
  PrintedFences fences,
  bool kanban,
});

/// The job and the ports it is answered on: `events` carries the answer
/// back, `probe` is a port the writer tells which isolate it runs on, for a
/// test.
typedef NoteEpubRequest = ({NoteEpubJob job, SendPort events, SendPort? probe});

/// The book the writer wrote: its bytes (handed over, not copied), and what
/// its page did with the formulas — an ad-hoc diagnostic (#303).
final class NoteEpubWritten {
  /// The written book.
  const new(this.bytes, {required this.formulas, required this.sources});

  /// The container's bytes.
  final TransferableTypedData bytes;

  /// How many formulas the chapter drew as SVG.
  final int formulas;

  /// How many it left as source.
  final int sources;
}

/// Writes [job]'s container on a background isolate, and answers the book.
///
/// [isCancelled] is asked every tenth of a second while the writer works;
/// when it answers true the writer stops at its next stage and this throws
/// [EpubExportCancelled]. [probe] is the test's way to see which isolate the
/// container is written on.
Future<NoteEpubWritten> writeNoteEpubInBackground(
  NoteEpubJob job, {
  bool Function()? isCancelled,
  SendPort? probe,
}) async {
  final events = ReceivePort();
  final errors = ReceivePort();
  final exits = ReceivePort();
  final answer = Completer<NoteEpubWritten>();
  SendPort? mailbox;
  events.listen((message) {
    if (message is SendPort) {
      mailbox = message;
    } else if (message is NoteEpubWritten) {
      if (!answer.isCompleted) answer.complete(message);
    } else if (message is EpubExportCancelled) {
      if (!answer.isCompleted) answer.completeError(message);
    } else if (message is EpubExportFailed) {
      if (!answer.isCompleted) answer.completeError(message);
    }
  });
  void died(Object? message) {
    if (answer.isCompleted) return;
    final text = message is List && message.isNotEmpty
        ? '${message.first}'
        : 'the writer ended without a book';
    answer.completeError(EpubExportFailed(text));
  }

  errors.listen(died);
  exits.listen(died);
  final stop = Timer.periodic(const Duration(milliseconds: 100), (_) {
    if (isCancelled?.call() ?? false) mailbox?.send(null);
  });
  final isolate = await Isolate.spawn(
    inApart(writeNoteEpub),
    (job: job, events: events.sendPort, probe: probe),
    onError: errors.sendPort,
    onExit: exits.sendPort,
  );
  try {
    return await answer.future;
  } finally {
    stop.cancel();
    isolate.kill();
    events.close();
    errors.close();
    exits.close();
  }
}

/// The isolate's entry: the container of [request], answered on its
/// `events`.
@visibleForTesting
Future<void> writeNoteEpub(NoteEpubRequest request) async {
  request.probe?.send(Isolate.current.controlPort);
  final cancel = ReceivePort();
  var cancelled = false;
  cancel.listen((_) => cancelled = true);
  request.events.send(cancel.sendPort);
  try {
    request.events.send(
      await writeNoteEpubInMemory(request.job, () => cancelled),
    );
  } on EpubExportCancelled {
    request.events.send(const EpubExportCancelled());
  } on EpubPicturesStopped {
    request.events.send(const EpubExportCancelled());
  } on Object catch (error) {
    request.events.send(EpubExportFailed('$error'));
  } finally {
    cancel.close();
  }
}

/// Writes [job]'s container in memory on the isolate that calls this.
///
/// The shared body of the note export's worker and the page-to-EPUB worker:
/// the caller already is off the UI isolate, so it runs there without
/// spawning another one.
Future<NoteEpubWritten> writeNoteEpubInMemory(
  NoteEpubJob job,
  bool Function() isCancelled,
) async {
  final container = EpubMemoryContainer();
  final drawn = await _writeBook(job, container, isCancelled);
  return NoteEpubWritten(
    container.take(),
    formulas: drawn.formulas,
    sources: drawn.sources,
  );
}

/// Writes [job]'s container to [file], on the isolate that calls this, and
/// says what the page did with the formulas.
///
/// For a run that already is on an isolate and has the file's place — the
/// conversion of many notes — and calls this rather than spawning another.
/// [isCancelled] is asked between the stages; a stop throws
/// [EpubExportCancelled], and the file is left as far as it got.
Future<({int formulas, int sources})> writeNoteEpubFile(
  NoteEpubJob job,
  String file,
  bool Function() isCancelled,
) async {
  if (isCancelled()) throw const EpubExportCancelled();
  return await _writeBook(job, EpubFileContainer(file), isCancelled);
}

Future<({int formulas, int sources})> _writeBook(
  NoteEpubJob job,
  EpubContainer container,
  bool Function() isCancelled,
) async {
  void check() {
    if (isCancelled()) throw const EpubExportCancelled();
  }

  check();
  final held = job.held?.take();
  final book = await EpubBook.start(
    container: container,
    title: job.title,
    language: job.language,
    libraryPath: job.libraryPath,
    metadata: epubMetadataOf(job.text),
    cover: job.cover,
    coverBytes: held?[job.cover],
  );
  var formulas = 0;
  var sources = 0;
  // The pictures of the web the note shows, downloaded as the PDF's engine
  // fetches them (#1309): off the UI isolate, here, a stop heard between
  // and during the downloads.
  final web = EpubWebPictures(isCancelled: isCancelled);
  try {
    final images = <String, String>{};
    for (final entry in job.pictures.entries) {
      // The picture copies are asynchronous: a stop that arrived while one
      // was being written is seen here.
      check();
      final href = held == null
          ? await book.imageHref(_chapterDir, entry.value)
          : book.imageBytesHref(_chapterDir, entry.value, held[entry.value]!);
      if (href != null) images[entry.key] = href;
    }
    images.addAll(
      await web.carry(
        book,
        _chapterDir,
        ExportSources.pictureTargets(job.text)
            .where((target) => !images.containsKey(target)),
      ),
    );
    check();
    final html = NoteHtml(
      NoteHtmlSource(
        text: job.text,
        title: job.title,
        images: images,
        fences: job.fences,
        kanban: job.kanban,
        epub: true,
      ),
    );
    final body = html.body();
    check();
    formulas = _count(body, '<svg');
    sources = _count(body, 'class="math-source"');
    // The book of a project (#1594) says itself where its chapters are.
    final manuscript = parseFrontmatter(job.text)?.type == 'manuscript';
    for (final part in splitEpubNoteChapters(
      body,
      title: job.title,
      manuscript: manuscript,
    )) {
      book.addChapter(
        href: '$_chapterDir/${part.file}',
        title: part.title,
        body: part.body,
        fontFaces: html.fontFaces,
        hasSvg: html.usesSvg && part.body.contains('<svg'),
        hasBoard: html.boardSheet != null,
        // A folder of the contents, whose name holds no separator.
        folder: part.part.replaceAll('/', '\u2215'),
        opensFolder: part.opens,
      );
    }
  } finally {
    web.close();
    await book.close();
  }
  check();
  return (formulas: formulas, sources: sources);
}

/// How many times [needle] appears in [text]; a diagnostic count, not a
/// parser.
int _count(String text, String needle) {
  var count = 0;
  var at = 0;
  while (true) {
    final found = text.indexOf(needle, at);
    if (found < 0) return count;
    count++;
    at = found + needle.length;
  }
}
