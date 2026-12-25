/// One note made into the file a single export writes (#1548), with no screen
/// in the way: a note read, and made the file a single export writes, for a
/// run that has its own progress and its own Stop.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:niman/src/convert/convert_todo_sources.dart';
import 'package:niman/src/convert/page_epub_export.dart';
import 'package:niman/src/export/epub_note.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_pdf.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:niman/src/links/held_pictures.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/ui/kinds/slides/slide_split.dart';
import 'package:path/path.dart' as p;

/// A note built: the file to write, whether a PDF has text to select, and why
/// a found engine could not print when it could not.
typedef ConvertBuilt = ({
  ExportPayload payload,
  bool selectable,
  String? engineFailure,
});

/// Builds notes into files.
final class NoteFileBuilder {
  /// Builds with [pdfPrinter] and [epubExport]; [theme] draws the PDF a
  /// machine with no print engine gets.
  const new({
    required this.pdfPrinter,
    required this.epubExport,
    required this.language,
    required this.paper,
    required this.kanban,
    this.theme,
    this.linkSource,
    this.whiteboards,
    this.todoBlocks,
    this.pageEpub,
  });

  /// Prints a page to PDF with an engine, when there is one.
  final PdfPrinter pdfPrinter;

  /// Builds a note's EPUB.
  final EpubNoteExport epubExport;

  /// What the drawn PDF is drawn with; null where nothing is drawn.
  final MarkdownTheme? theme;

  /// The language of the page's text.
  final String language;

  /// The paper PDFs and pages are made for.
  final PaperSize paper;

  /// Whether the Kanban feature is on.
  final bool kanban;

  /// The links an export resolves.
  final LinkSource? linkSource;

  /// Draws the whiteboards the notes embed (#1615); null leaves the words of
  /// the embed.
  final WhiteboardPictures? whiteboards;

  /// What the tasks say a `todo` fence is.
  final ConvertTodoSources? todoBlocks;

  /// Builds a web page directly into an EPUB in one worker; null keeps the
  /// generic note-then-EPUB path.
  final PageEpubExport? pageEpub;

  /// Builds the note at [path] — library-relative, or relative to [root] — as
  /// [format]. [readText] and [readBytes] read it as it stands.
  ///
  /// [isCancelled] is asked between the stages; null comes back when it
  /// answers true. [onPdfProgress] hears the drawing of a PDF. [slides] makes a
  /// PDF of a slides note's slides (#534): one 16:9 sheet a slide.
  ///
  /// [held] are the pictures of a note that is on no disk, for an EPUB or a
  /// PDF: [root] is then not looked in. The build spends them.
  Future<ConvertBuilt?> build({
    required ExportFormat format,
    required String path,
    required String root,
    required Future<String> Function() readText,
    required Future<Uint8List> Function() readBytes,
    required bool Function() isCancelled,
    PdfProgressListener? onPdfProgress,
    bool slides = false,
    HeldPictures? held,
  }) async {
    final title = p.basenameWithoutExtension(path);
    if (format == ExportFormat.markdown) {
      return (
        payload: exportMarkdown(path: path, bytes: await readBytes()),
        selectable: true,
        engineFailure: null,
      );
    }
    final text = await readText();
    if (isCancelled()) return null;
    final todo = await _todo(text, path);
    switch (format) {
      case ExportFormat.markdown:
        return null;
      case ExportFormat.html:
        return (
          payload: await exportNote(
            text: text,
            title: title,
            path: path,
            root: root,
            language: language,
            format: ExportFileFormat.html,
            linkSource: linkSource,
            whiteboards: whiteboards,
            todoBlocks: todo,
            kanban: kanban,
            paper: paper,
          ),
          selectable: true,
          engineFailure: null,
        );
      case ExportFormat.epub:
        try {
          return (
            payload: await epubExport(
              text: text,
              title: title,
              path: path,
              root: root,
              language: language,
              linkSource: linkSource,
              whiteboards: whiteboards,
              todoBlocks: todo,
              isCancelled: isCancelled,
              kanban: kanban,
              held: held,
            ),
            selectable: true,
            engineFailure: null,
          );
        } on EpubExportCancelled {
          return null;
        }
      case ExportFormat.pdf:
        final cache = MathCache();
        try {
          final printed = await exportNotePdf(
            text: text,
            title: title,
            path: path,
            root: root,
            language: language,
            linkSource: linkSource,
            whiteboards: whiteboards,
            todoBlocks: todo,
            printer: pdfPrinter,
            theme: theme,
            mathCache: cache,
            onProgress: onPdfProgress,
            isCancelled: isCancelled,
            slides: slides
                ? [for (final slide in splitSlides(text)) slide.markdown]
                : null,
            kanban: kanban,
            paper: paper,
            held: held,
          );
          return (
            payload: printed.payload,
            selectable: printed.selectable,
            engineFailure: printed.engineFailure,
          );
        } on PdfExportCancelled {
          return null;
        } finally {
          cache.dispose();
        }
    }
  }

  Future<PrintedTodoBlocks> _todo(String text, String path) {
    final ask = todoBlocks;
    final sources = ExportSources.todoBlockSources(text);
    if (ask == null || sources.isEmpty) {
      return Future.value(const <String, PrintedTodoBlock>{});
    }
    return ask(sources, path);
  }
}
