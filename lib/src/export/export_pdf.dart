/// One note exported as a PDF (#63): the page printed by the machine's
/// browser engine, or drawn here when it has none.
///
/// The engine wants a file to read (`file:///…`) and writes a file, so
/// the page and the PDF live in a scratch directory for the run and are
/// removed afterwards — the one part of an export that is not in memory, and
/// only where an engine prints. When no engine answers, the note is drawn by
/// [rasterPdf] — a picture of the pages, which is the price of a machine
/// without a browser — and the caller says so.
library;

import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/export_board.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/held_print_page.dart';
import 'package:niman/src/export/note_html_source.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_raster.dart';
import 'package:niman/src/export/picture_mime.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:niman/src/links/held_pictures.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'export');

/// No engine is on this machine, and the note could not be drawn either.
final class NoPdfEngine implements Exception {
  /// Creates the failure.
  const new();

  @override
  String toString() => 'No PDF engine was found';
}

/// A note's printed PDF: the file, whether its text can be selected (a
/// browser printed it) or it is a picture of the pages, and — when the
/// engine was found and failed — why, so the caller can say it rather than
/// hand over pictures in silence (device report, 2026-09-29). Null when the
/// engine printed, and when there was no engine at all: that case the
/// caller asked about before the export.
typedef PdfExport = ({
  ExportPayload payload,
  bool selectable,
  String? engineFailure,
});

/// Hears what a running [exportNotePdf] is doing.
typedef PdfProgressListener = void Function(PdfExportProgress progress);

/// Prints the note at [path] (relative to [root]) into a PDF.
///
/// [printer] defaults to the desktop engine search; [theme] and
/// [mathCache] are what the raster fallback draws with — without them a
/// machine with no engine has no PDF at all.
///
/// [onProgress] reports the engine print and, when the engine will not
/// answer, the pages the fallback draws; [isCancelled] is asked at stage
/// boundaries and between drawn pages, and answers with
/// [PdfExportCancelled] rather than a file.
///
/// [paper] is the sheet the note is printed on (#1285), A4 unless another
/// is picked; a board lies on its side when its columns fit one row of it.
/// [slides], a slides note's slides as Markdown (#534), prints them one
/// 16:9 sheet each instead, whatever the paper. [kanban] says the Kanban
/// feature is on (#1170): a board is then drawn as one.
///
/// [todoBlocks] are the lists the note's `todo` fences are at this moment
/// (#1152), printed in place of their source whichever way the page is made.
///
/// [held] are the pictures of a note that is on no disk (a web page made a
/// PDF, #1548): they are its only ones, and [root] and [linkSource] are not
/// looked in. The export spends them. An engine is given one page with them
/// inside; drawn here, no file is written at all.
Future<PdfExport> exportNotePdf({
  required String text,
  required String title,
  required String path,
  required String root,
  required String language,
  LinkSource? linkSource,
  WhiteboardPictures? whiteboards,
  PdfPrinter? printer,
  MarkdownTheme? theme,
  MathCache? mathCache,
  Directory? scratch,
  HeldPictures? held,
  PdfProgressListener? onProgress,
  bool Function()? isCancelled,
  List<String>? slides,
  PrintedTodoBlocks todoBlocks = const <String, PrintedTodoBlock>{},
  bool kanban = false,
  PaperSize paper = PaperSize.a4,
}) async {
  final chosen = printer ?? ProcessPdfPrinter();
  final notePath = p.join(root, path);
  // Where each picture the note shows is in [held], by its target.
  final heldPaths = held == null
      ? null
      : await ExportSources.imagePaths(
          text: text,
          notePath: notePath,
          root: root,
          held: held,
        );
  Map<String, Uint8List>? drawable(Map<String, Uint8List>? bytes) =>
      heldPaths == null || bytes == null
      ? null
      : {
          for (final entry in heldPaths.entries)
            if (pictureMime(p.extension(entry.value).toLowerCase()) != null)
              entry.key: bytes[entry.value]!,
        };
  Future<PdfExport> draw({
    required String? engineFailure,
    required Map<String, Uint8List>? images,
  }) => _draw(
    engineFailure: engineFailure,
    images: images,
    path: path,
    text: text,
    root: root,
    linkSource: linkSource,
    whiteboards: whiteboards,
    theme: theme,
    mathCache: mathCache,
    // The note is drawn page by page, whether there was no engine or it
    // failed, and the dialog's cancel must be heard either way (P2).
    onProgress: onProgress,
    isCancelled: isCancelled,
    slides: slides,
    todoBlocks: todoBlocks,
    kanban: kanban,
    paper: paper,
  );
  // Nothing to print with: the note is drawn, and its page — the reads,
  // the parse, the highlighting — is never built.
  if (!await chosen.canPrint) {
    return await draw(engineFailure: null, images: drawable(held?.take()));
  }
  final marks = heldPaths == null ? null : HeldPictureMarks(heldPaths.values);
  final source = marks == null
      ? await ExportSources.forPrint(
          text: text,
          title: title,
          notePath: notePath,
          root: root,
          linkSource: linkSource,
          whiteboards: whiteboards,
          todoBlocks: todoBlocks,
          kanban: kanban,
        )
      : NoteHtmlSource(
          text: text,
          title: title,
          images: {
            for (final entry in heldPaths!.entries)
              entry.key: marks.of(entry.value),
          },
          todoBlocks: todoBlocks,
          kanban: kanban,
        );
  // The sheet follows the page: slides on their own, a board on the sheet
  // its columns fit, any other note on A4 (#1170).
  final page = slides == null
      ? await ExportSources.printable(source, language: language, paper: paper)
      : (
          html: await ExportSources.slidesPage(
            source,
            slides,
            language: language,
          ),
          paper: PdfPaper.slides,
        );
  final dir = scratch ?? await Directory.systemTemp.createTemp('niman-pdf-');
  try {
    final htmlPath = p.join(dir.path, 'page.html');
    final pdfPath = p.join(dir.path, 'page.pdf');
    // Kept for the drawing an engine that fails falls back to.
    final bytes = held == null || marks == null
        ? null
        : await _writeHeldPage(marks, page.html, htmlPath, held);
    if (bytes == null) await File(htmlPath).writeAsString(page.html);
    onProgress?.call(const PdfExportProgress(stage: PdfExportStage.printing));
    final outcome = await chosen.print(htmlPath, pdfPath, paper: page.paper);
    // A cancel during the print cannot stop a running engine, but its
    // answer is not the user's: nothing is written.
    if (isCancelled?.call() ?? false) throw const PdfExportCancelled();
    switch (outcome) {
      case PdfPrinted():
        return (
          payload: _payload(path, await File(pdfPath).readAsBytes()),
          selectable: true,
          engineFailure: null,
        );
      case PdfNoEngine():
        _log.warning('no PDF engine: drawing the note instead');
        return await draw(engineFailure: null, images: drawable(bytes));
      case PdfFailed(:final message):
        _log.warning('the PDF engine failed ($message): drawing the note');
        // The engine was there and could not print: the caller says so
        // rather than handing over a picture of the pages in silence.
        return await draw(engineFailure: message, images: drawable(bytes));
    }
  } finally {
    if (scratch == null) {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // The scratch is a temp directory: a failed sweep is not the
        // export's failure.
      }
    }
  }
}

/// Writes [page], made with [marks], to [file] with the pictures of [held] in
/// it, off the UI isolate, and answers them: they come back as they went,
/// without a copy.
Future<Map<String, Uint8List>> _writeHeldPage(
  HeldPictureMarks marks,
  String page,
  String file,
  HeldPictures held,
) => Isolate.run(() {
  final bytes = held.take();
  marks.writePage(page, file, bytes);
  return bytes;
});

/// The raster fallback: the note drawn as page pictures, or the failure of
/// a machine that has neither an engine nor a theme to draw with. [images] are
/// the note's pictures when they are in memory; null reads them.
Future<PdfExport> _draw({
  required Map<String, Uint8List>? images,
  required String path,
  required String text,
  required String root,
  required LinkSource? linkSource,
  required WhiteboardPictures? whiteboards,
  required MarkdownTheme? theme,
  required MathCache? mathCache,
  required String? engineFailure,
  PdfProgressListener? onProgress,
  bool Function()? isCancelled,
  List<String>? slides,
  PrintedTodoBlocks todoBlocks = const <String, PrintedTodoBlock>{},
  bool kanban = false,
  PaperSize paper = PaperSize.a4,
}) async {
  if (theme == null || mathCache == null) throw const NoPdfEngine();
  // The pictures are read here, off the UI isolate, and drawn by the
  // raster pass: there is no browser to embed them, and without them the
  // note would print with its pictures silently missing (H3).
  final pictures =
      images ??
      await ExportSources.imageBytes(
        text: text,
        notePath: p.join(root, path),
        root: root,
        linkSource: linkSource,
        whiteboards: whiteboards,
      );
  void Function(int done, int total)? drawn(PdfProgressListener? listener) =>
      listener == null
      ? null
      : (done, total) => listener(
          PdfExportProgress(
            stage: PdfExportStage.drawing,
            done: done,
            total: total,
          ),
        );
  final bytes = slides == null
      ? await rasterPdf(
          text: text,
          theme: theme,
          mathCache: mathCache,
          images: pictures,
          onProgress: drawn(onProgress),
          isCancelled: isCancelled,
          todoBlocks: todoBlocks,
          board: exportedBoard(text, kanban: kanban),
          paper: paper,
        )
      : await rasterSlidesPdf(
          slides: slides,
          theme: theme,
          mathCache: mathCache,
          images: pictures,
          onProgress: drawn(onProgress),
          isCancelled: isCancelled,
          todoBlocks: todoBlocks,
        );
  return (
    payload: _payload(path, bytes),
    selectable: false,
    engineFailure: engineFailure,
  );
}

ExportPayload _payload(String path, Uint8List bytes) => (
  name: '${p.basenameWithoutExtension(path)}.pdf',
  bytes: bytes,
  mimeType: 'application/pdf',
);
