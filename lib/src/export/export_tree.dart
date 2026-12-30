/// Exporting a folder or the whole library as one zip (#24), one book
/// (#303) or one PDF (#1457).
///
/// The work runs on a background isolate, one entry at a time, streamed
/// into the zip: a library can be a million notes, and neither the file
/// list nor the pages are held in a list. Progress comes back over a port,
/// and cancelling kills the isolate and removes the half-written zip.
///
/// A PDF zip holds one PDF per note, at the note's own relative path —
/// the one that holds them all is `export_tree_pdf.dart`'s — printed by
/// the machine's browser engine, or by the system WebView
/// ([WebViewPdfPrinter], through the `niman/pdf` channel), which the isolate asks the UI isolate to call
/// ([TreeExportPrint]).
///
/// Links and pictures are resolved **inside the exported subtree**: a
/// target that is there becomes a relative link, one that is not stays as
/// the note wrote it (a wikilink becomes highlighted text). Resolving
/// against the tree rather than the link index keeps the whole export on
/// the isolate — the index lives on the UI isolate — and gives the
/// behavior the export wants anyway: what is not in the zip cannot be
/// linked to from it.
///
/// This file is the orchestration: the walk and the pages are
/// `export_tree_pages.dart`, a book's chapters `export_tree_book.dart`, the
/// printer `export_tree_printer.dart`.
library;

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/export/epub_book.dart';
import 'package:niman/src/export/epub_container.dart';
import 'package:niman/src/export/epub_web_pictures.dart';
import 'package:niman/src/export/export_tree_book.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/export_tree_pdf.dart';
import 'package:niman/src/export/export_tree_printer.dart';
import 'package:niman/src/export/export_tree_result.dart';
import 'package:niman/src/export/export_tree_whiteboards.dart';
import 'package:niman/src/export/export_tree_zip.dart';
import 'package:niman/src/export/files/convert_hold.dart';
import 'package:niman/src/export/files/convert_messages.dart'
    show ConvertHold, ConvertHoldNotice;
import 'package:niman/src/export/files/convert_stop.dart';
import 'package:niman/src/export/files/export_failure.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:path/path.dart' as p;

export 'package:niman/src/export/export_tree_pdf.dart' show TreeExportTooLarge;
export 'package:niman/src/export/export_tree_printer.dart'
    show TreeExportNoEngine;
export 'package:niman/src/export/export_tree_result.dart';
export 'package:niman/src/export/files/export_failure.dart' show ExportFailure;

const AppLogger _log = AppLogger(name: 'export');

/// What a folder or the library is exported as.
enum ExportTreeFormat {
  /// The subtree as it is on disk: the notes and their attachments.
  markdown,

  /// Every Markdown note as an HTML page; every other file copied as it is.
  html,

  /// Every Markdown note as a PDF page, printed by the browser engine.
  pdf,

  /// Every Markdown note as one chapter of a single EPUB book (#303).
  epub,

  /// Every Markdown note one after another in a single PDF (#1457).
  onePdf;

  /// Whether it goes through a printer.
  bool get isPrinted => this == pdf || this == onePdf;
}

/// How far a running export has got.
@immutable
final class ExportProgress {
  /// Creates a progress report.
  const new({required this.done, required this.total, required this.current});

  /// Entries written so far.
  final int done;

  /// Entries in the export.
  final int total;

  /// The entry just written, relative to the exported folder.
  final String current;

  /// How much of the work is done, 0..1.
  double get fraction => total <= 0 ? 1 : (done / total).clamp(0.0, 1.0);
}

/// The export was cancelled before it finished; the half-written zip is
/// gone, unless [zipLeftBehind] is true — a handle a killed isolate did
/// not let go, which happens on Windows when a cancel has to fall back to
/// killing.
final class ExportCancelled implements Exception {
  /// Creates the cancellation.
  const new({this.zipLeftBehind = false});

  /// Whether the half-written zip could not be removed.
  final bool zipLeftBehind;

  /// What a log line reads.
  @override
  String toString() => zipLeftBehind
      ? 'Export cancelled; the half-written zip could not be removed'
      : 'Export cancelled';
}

/// An EPUB was asked for from a folder with no notes in it.
///
/// EPUB 3 wants at least one `itemref` in the spine: a book with no
/// chapters is not a book, and writing the container anyway left a file
/// that no reader opens (E2).
final class TreeExportNoChapters implements Exception {
  /// Creates the failure.
  const new();

  /// What a log line reads.
  @override
  String toString() => 'A folder with no notes has no book to write';
}

/// One tree export, running on its own isolate.
final class TreeExport {
  new _(
    this._isolate,
    this._zipPath,
    this._format,
    this._events,
    this._errors,
    this._exits,
    this._whiteboards,
  ) : progress = ValueNotifier<ExportProgress?>(null);

  final Isolate _isolate;
  final String _zipPath;
  final ExportTreeFormat _format;
  final ReceivePort _events;
  final ReceivePort _errors;
  final ReceivePort _exits;
  final WhiteboardPictures? _whiteboards;

  /// How far it has got; null until the first entry is written.
  final ValueNotifier<ExportProgress?> progress;

  /// Where a pause has got to: [ConvertHold.waiting] is the isolate at rest
  /// between two entries.
  final ValueNotifier<ConvertHold> hold = ValueNotifier<ConvertHold>(
    ConvertHold.released,
  );

  bool _held = false;

  /// Whether the export is held between two entries.
  bool get isPaused => _held && !isOver;

  /// Holds the export before its next entry: the one in hand is finished, so
  /// the archive is never half written. A phone does this when the app leaves
  /// the screen. A print the pause cut short is tried again, not left out.
  void pause() {
    if (_held || isOver || _cancelled) return;
    _held = true;
    _cancelPort?.send(true);
  }

  /// Lets a held export go on.
  void resume() {
    if (!_held) return;
    _held = false;
    if (!isOver) _cancelPort?.send(false);
  }

  final Completer<TreeExportResult> _done = Completer<TreeExportResult>();
  bool _cancelled = false;
  bool _settling = false;

  /// Whether a cancel had to kill the isolate: it did not end within the
  /// grace a cancel gives it.
  @visibleForTesting
  bool get killed => _killed;
  bool _killed = false;

  /// What the isolate left out, as it said so; and how many files it wrote.
  final List<ExportFailure> _failures = <ExportFailure>[];
  int _written = 0;

  /// Whether the isolate wrote the whole archive before it went: a cancel
  /// that lands after this is too late, and must not delete the export.
  bool _completed = false;

  /// The isolate's cancellation mailbox, sent over the events port.
  SendPort? _cancelPort;

  /// Completes when the zip is written, with what it left out (#1547): a
  /// note that cannot be read, built or printed does not end a Markdown,
  /// HTML or PDF zip. Errors with the failure, with [ExportCancelled], or —
  /// when no file at all could be written — with [TreeExportNothingWritten].
  Future<TreeExportResult> get done => _done.future;

  /// Whether the export is over, however it ended: [progress] is disposed
  /// with it, and a dialog that is first built after that has nothing to
  /// listen to.
  bool get isOver => _done.isCompleted;

  /// Starts exporting [dir] (absolute) into [zipPath].
  ///
  /// [engine] is the PDF format's browser (Edge, Chromium): the printer a
  /// folder of pages goes through on the desktop. Android needs none — its
  /// WebView prints through the `niman/pdf` channel from the isolate — and
  /// where there is neither an engine nor a WebView there is nothing to
  /// print with: [TreeExportNoEngine], since the raster fallback paints on
  /// the UI isolate and cannot run here.
  ///
  /// [runner] runs the engine's process; null runs the real one, and a test
  /// hands in a top-level function of its own — a closure cannot cross the
  /// isolate boundary.
  ///
  /// [kanban] says the Kanban feature is on (#1170): a `type: kanban` note
  /// of the folder is then drawn as a board. [paper] is what a PDF zip's
  /// notes are printed on (#1285), and what an HTML page asks a printer
  /// for.
  ///
  /// [libraryPath] is where [dir] is in its library, relative to the
  /// library's root (the library's own folder name for the root itself): a
  /// book without an identifier of its own is named by it, so the same
  /// folder exported twice is one book (#1307). The folder's own name when
  /// null.
  ///
  /// With [paths] — library-relative, [dir] being the library's root (#1455)
  /// — it is those notes and folders that are exported, not all of [dir].
  ///
  /// [whiteboards] draws the ones the notes embed (#1615), on this isolate.
  static Future<TreeExport> start({
    required String dir,
    required String zipPath,
    required ExportTreeFormat format,
    required String language,
    String? engine,
    ProcessRunner? runner,
    bool kanban = false,
    PaperSize paper = PaperSize.a4,
    String? libraryPath,
    List<String>? paths,
    WhiteboardPictures? whiteboards,
  }) async {
    if (format.isPrinted && engine == null && !systemWebViewPrints) {
      throw const TreeExportNoEngine();
    }
    final events = ReceivePort();
    final errors = ReceivePort();
    final exits = ReceivePort();
    final isolate = await Isolate.spawn(
      inApart(_exportTree),
      (
        dir: dir,
        zipPath: zipPath,
        format: format,
        language: language,
        engine: engine,
        runner: runner,
        kanban: kanban,
        paper: paper,
        libraryPath: libraryPath ?? p.basename(dir),
        paths: paths,
        events: events.sendPort,
      ),
      onError: errors.sendPort,
      onExit: exits.sendPort,
    );
    final export = TreeExport._(
      isolate,
      zipPath,
      format,
      events,
      errors,
      exits,
      whiteboards,
    ).._listen();
    return export;
  }

  /// Exports [dir] and answers when it is written: [start] without the
  /// watching, for a caller that does not show progress.
  static Future<TreeExportResult> run({
    required String dir,
    required String zipPath,
    required ExportTreeFormat format,
    required String language,
    String? engine,
    ProcessRunner? runner,
    bool kanban = false,
    PaperSize paper = PaperSize.a4,
    String? libraryPath,
    List<String>? paths,
    WhiteboardPictures? whiteboards,
  }) async {
    final export = await start(
      dir: dir,
      zipPath: zipPath,
      format: format,
      language: language,
      engine: engine,
      runner: runner,
      kanban: kanban,
      paper: paper,
      libraryPath: libraryPath,
      paths: paths,
      whiteboards: whiteboards,
    );
    return await export.done;
  }

  void _listen() {
    final gauge = IsolateGauge.begin('export "${p.basename(_zipPath)}"');
    _events.listen((message) {
      if (message is ExportProgress) {
        progress.value = message;
      } else if (message is ConvertHoldNotice) {
        hold.value = message.state;
      } else if (message is SendPort) {
        // The isolate's cancellation mailbox: what lets a cancel close the
        // zip instead of killing the isolate with a file handle open.
        _cancelPort = message;
        // A pause asked for before the isolate was listening.
        if (_held) message.send(true);
      } else if (message is _TreeExportLog) {
        // Logged here, on the parent: the isolate's buffer goes with it.
        if (message.warning) {
          _log.warning(message.message);
        } else {
          _log.info(message.message);
        }
      } else if (message is TreeExportNoChapters ||
          message is TreeExportTooLarge) {
        // A typed failure the isolate asked to report without throwing:
        // only a message keeps the type across the boundary.
        unawaited(_settle(gauge, error: message));
      } else if (message is TreeExportPrint) {
        // The isolate's page, printed here: see [TreeExportPrint].
        unawaited(message.serve());
      } else if (message is TreeExportWhiteboard) {
        unawaited(message.serve(_whiteboards));
      } else if (message is ExportFailure) {
        _failures.add(message);
      } else if (message is _TreeExportDone) {
        // The whole archive is written; a cancel from here on is too late.
        _completed = true;
        _written = message.written;
      }
    });
    _errors.listen(
      (message) => unawaited(_settle(gauge, error: _errorOf(message))),
    );
    _exits.listen((_) => unawaited(_settle(gauge)));
  }

  Future<void> _settle(int gauge, {Object? error}) async {
    if (_settling) return;
    _settling = true;
    IsolateGauge.finishJob(gauge, error: error);
    // The isolate is done (or gone): the ports have nothing left to say,
    // and a cancelled export's zip is removed before `done` answers.
    _events.close();
    _errors.close();
    _exits.close();
    if (_cancelled && !_completed) {
      final removed = await _removeZip();
      _done.completeError(ExportCancelled(zipLeftBehind: !removed));
    } else if (error != null) {
      // A failed export is not an export: the half-written archive goes the
      // way a cancelled one does, after the isolate has closed it. Left on
      // disk it reads as a whole book (or zip) with chapters missing, while
      // the snackbar says the export failed.
      await _removeZip();
      _done.completeError(error);
    } else if (_failures.isNotEmpty && _written == 0) {
      // Everything it was asked for failed: an archive with nothing in it is
      // not an export.
      await _removeZip();
      _done.completeError(TreeExportNothingWritten(_failures));
    } else {
      _done.complete(TreeExportResult(written: _written, failures: _failures));
    }
    progress.dispose();
    hold.dispose();
  }

  /// Removes the half-written zip; false when it is still there.
  Future<bool> _removeZip() async {
    try {
      await File(_zipPath).delete();
      return true;
    } on FileSystemException {
      // Never written, or held open by the isolate Windows has not let go
      // of yet.
      return !await File(_zipPath).exists();
    }
  }

  /// Cancels the export.
  ///
  /// The isolate is asked to stop and close its zip first — killing it
  /// would leave the file handle open, and Windows refuses to delete a
  /// file that is still held (M4). A run stuck in a print that cannot be
  /// interrupted is killed after a short grace instead; [done] errors with
  /// [ExportCancelled].
  Future<void> cancel() async {
    if (_done.isCompleted) return;
    _cancelled = true;
    if (_format.isPrinted && systemWebViewPrints) {
      // The platform print is on the main thread and the isolate waits on
      // it: stopping it is what frees the bridge for the next export (M7).
      unawaited(WebViewPdfPrinter.cancel());
    }
    final mailbox = _cancelPort;
    if (mailbox != null) {
      mailbox.send(null);
      try {
        await _done.future.timeout(const Duration(seconds: 3));
        return;
      } on TimeoutException {
        // A print that will not come back: kill rather than hold the
        // export open.
      } on Object {
        // The export failed on its own: nothing left to stop.
        return;
      }
    }
    _killed = true;
    _isolate.kill(priority: Isolate.immediate);
    await _done.future.then<void>((_) {}, onError: (Object _) {});
  }
}

/// The error an isolate's error port reported: `[error, stackTrace]`.
Object _errorOf(Object? message) {
  if (message is List && message.isNotEmpty) return message.first as Object;
  return message!;
}

/// A log line the isolate saw and the parent is to write (#303, E3): the
/// isolate's own [AppLog] buffer dies with it, so the line would leave no
/// trace.
final class _TreeExportLog {
  /// Creates the line; [warning] is the severity it is logged at.
  const new(this.message, {this.warning = false});

  /// The line the parent logs.
  final String message;

  /// Whether it is a warning, rather than information.
  final bool warning;
}

/// The isolate wrote the whole archive and is about to go: a cancel that
/// lands from here on is too late, and must not delete a finished export.
final class _TreeExportDone {
  /// Creates the notice: the archive holds [written] files.
  const new(this.written);

  /// The files written, the folders not counted.
  final int written;
}

/// The request the export isolate is spawned with.
typedef TreeExportRequest = ({
  String dir,
  String zipPath,
  ExportTreeFormat format,
  String language,
  String? engine,
  ProcessRunner? runner,
  bool kanban,
  PaperSize paper,
  String libraryPath,
  List<String>? paths,
  SendPort events,
});

Future<void> _exportTree(TreeExportRequest request) async {
  final selection = request.paths;
  final tree = selection == null
      ? ExportTreePages.walk(request.dir)
      : ExportTreePages.walkSelection(request.dir, selection);
  // A book needs a chapter: EPUB 3's spine must hold at least one itemref,
  // and a folder of attachments is not a book (E2). Asked before the
  // container is created, so there is no file to sweep afterwards; the
  // failure travels as a message because an exception thrown here would
  // reach the parent as its own text, not as the type a caller can catch.
  final onePdf = request.format == ExportTreeFormat.onePdf;
  if ((onePdf || request.format == ExportTreeFormat.epub) &&
      tree.notes.isEmpty) {
    request.events.send(const TreeExportNoChapters());
    return;
  }
  // The cancellation mailbox: the parent asks the export to stop, and the
  // encoder is closed on the way out instead of being torn off by a kill.
  final cancel = ReceivePort();
  // A page in the middle of a print is not waited for: the engine's process
  // is killed, and the entry in hand ends at once (#1548).
  final stop = ConvertStop();
  listenForHold(cancel, stop, request.events);
  request.events.send(cancel.sendPort);
  if (onePdf) {
    try {
      final written =
          await ExportTreePdf(
            tree: tree,
            title: p.basename(request.dir),
            language: request.language,
            engine: request.engine,
            runner: request.runner,
            kanban: request.kanban,
            paper: request.paper,
            events: request.events,
            stop: stop,
          ).write(
            request.zipPath,
            (done, total, current) => request.events.send(
              ExportProgress(done: done, total: total, current: current),
            ),
          );
      if (written != null) request.events.send(_TreeExportDone(written));
    } on TreeExportTooLarge catch (error) {
      request.events.send(error);
    } on Object catch (error) {
      if (failureKind(error) != ExportFailureKind.print) rethrow;
      // The print failed: told as one, where an error of the isolate would
      // reach the report as words with no kind.
      request.events.send(ExportFailure.of(p.basename(request.dir), error));
    } finally {
      stop.close();
      cancel.close();
    }
    return;
  }
  // The EPUB is a zip with a package to end it: the book closes what the
  // encoder would, and the plain formats have no book. Its metadata and
  // cover are the `index.md` note's frontmatter (#303).
  final front = request.format == ExportTreeFormat.epub
      ? ExportTreeBook.frontmatter(tree)
      : null;
  for (final warning in front?.warnings ?? const <String>[]) {
    request.events.send(_TreeExportLog(warning, warning: true));
  }
  final metadata = front?.metadata ?? const EpubMetadata();
  final coverTarget = metadata.cover;
  final cover = coverTarget == null
      ? null
      : ExportTreePages.fileIn(coverTarget, '.', tree.files);
  if (coverTarget != null && cover == null) {
    request.events.send(
      _TreeExportLog(
        'the book\'s cover "$coverTarget" is not in the folder: '
        'the book opens on its first chapter',
        warning: true,
      ),
    );
  }
  final book = request.format == ExportTreeFormat.epub
      ? await EpubBook.start(
          container: EpubFileContainer(request.zipPath),
          title: p.basename(request.dir),
          language: request.language,
          libraryPath: request.libraryPath,
          metadata: metadata,
          cover: cover == null ? null : p.join(tree.root, cover),
        )
      : null;
  final encoder = book == null
      ? (ZipFileEncoder()..create(request.zipPath))
      : null;
  // A book's pictures from the web, downloaded here (#1309).
  final web = book == null
      ? null
      : EpubWebPictures(isCancelled: () => stop.requested);
  // The PDF format's scratch: one page and one PDF at a time, reused.
  final scratch = request.format == ExportTreeFormat.pdf
      ? Directory.systemTemp.createTempSync('niman-tree-pdf-')
      : null;
  // Whether the loop broke on a cancel: a cancel that lands after the last
  // entry is too late, and the archive it wrote is the whole export.
  var stopped = false;
  var written = 0;
  try {
    // A book carries its chapters and the pictures they cite, not the
    // tree: a folder's attachments and its empty folders never enter the
    // container, and its progress counts chapters (E10). Its chapters are
    // the notes in reading order, `index.md` first (#1308): the tree's
    // order, but for that one page.
    final entries = book == null ? tree.entries : ExportTreeBook.chapters(tree);
    final total = entries.length;
    var formulaCount = 0;
    var sourceCount = 0;
    var done = 0;
    for (final entry in entries) {
      // Between entries, where the zip is never half-written: a pause holds the
      // run here, and a stop ends it.
      await holdWhilePaused(stop, request.events);
      if (stop.requested) {
        stopped = true;
        break;
      }
      // Every format keeps the tree's folders, empty ones included: a
      // folder in the Markdown zip and not in the HTML one is a support
      // question waiting to happen (L8).
      if (entry.isDir) {
        encoder?.addArchiveFile(ArchiveFile.directory(entry.rel));
      } else if (book != null) {
        final ({int formulas, int sources}) drawn;
        try {
          drawn = await ExportTreeBook.addChapter(
            book,
            tree,
            entry,
            web: web!,
            events: request.events,
            kanban: request.kanban,
          );
        } on EpubPicturesStopped {
          // A stop heard while a picture came: the same as one heard
          // between entries.
          stopped = true;
          break;
        }
        formulaCount += drawn.formulas;
        sourceCount += drawn.sources;
      } else if (request.format == ExportTreeFormat.markdown ||
          !ExportTreePages.isNote(entry.rel)) {
        if (await ExportTreeZip.addFile(encoder!, entry, request.events)) {
          written++;
        }
      } else if (await ExportTreeZip.addPage(
        encoder!,
        entry,
        (
          tree: tree,
          language: request.language,
          pdf: request.format == ExportTreeFormat.pdf,
          kanban: request.kanban,
          paper: request.paper,
          scratch: scratch,
          engine: request.engine,
          runner: request.runner,
        ),
        request.events,
        stop: stop,
      )) {
        written++;
      }
      done++;
      if (done % 8 == 0 || done == total) {
        request.events.send(
          ExportProgress(done: done, total: total, current: entry.rel),
        );
      }
    }
    if (book != null) {
      await book.close();
      if (formulaCount > 0 || sourceCount > 0) {
        // An ad-hoc diagnostic (#303): what the container's pages did with
        // the formulas.
        request.events.send(
          _TreeExportLog(
            'epub "${p.basename(request.zipPath)}": $formulaCount formulas '
            'drawn, $sourceCount left as source',
          ),
        );
      }
    } else {
      await encoder!.close();
    }
  } on Object {
    // The encoder (or the book's) holds an open file; close it before the
    // error goes on.
    try {
      if (book != null) {
        await book.close();
      } else {
        await encoder!.close();
      }
    } on Object {
      // The first failure is the one worth reporting.
    }
    rethrow;
  } finally {
    stop.close();
    cancel.close();
    web?.close();
    try {
      scratch?.deleteSync(recursive: true);
    } on FileSystemException {
      // A temp directory left behind is not the export's failure.
    }
  }
  if (!stopped) {
    // A cancel that arrives from here on is too late to stop anything; the
    // parent must not delete the archive it just finished.
    request.events.send(_TreeExportDone(written));
  }
}
