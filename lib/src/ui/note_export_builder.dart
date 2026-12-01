/// A note made into the file an export writes (#24, split out of
/// `shell_export_flow.dart`): its Markdown bytes, one HTML page, a PDF or an
/// EPUB — the work behind its progress dialog, and the questions a format
/// asks before it starts.
///
/// The note is a fact it is handed: its text and bytes come from readers,
/// and nothing here knows the library session, so a note that lives
/// anywhere on disk is built the same way.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/export/epub_note.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_pdf.dart';
import 'package:niman/src/export/export_progress_host.dart';
import 'package:niman/src/export/export_working_dialog.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_export_progress_dialog.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/ui/kinds/slides/slide_split.dart';
import 'package:niman/src/ui/strings.dart';

/// A note built: the file to write, whether a PDF has text to select, and
/// why a found engine could not print when it could not.
typedef BuiltNoteExport = ({
  ExportPayload payload,
  bool selectable,
  String? engineFailure,
});

/// Builds notes into export files.
final class NoteExportBuilder {
  /// Builds with [pdfPrinter] and [epubExport].
  const new({required this.pdfPrinter, required this.epubExport});

  /// Prints a page to PDF with a browser engine, when there is one.
  final PdfPrinter pdfPrinter;

  /// Builds a note's EPUB.
  final EpubNoteExport epubExport;

  /// Builds the note at [path] — library-relative, or relative to [root]
  /// where it lives outside a library — as [format].
  ///
  /// [readText] and [readBytes] read the note as it stands; [title] is what
  /// its page is called, [theme] what the drawing fallback of a PDF draws
  /// with, read while the context was certainly valid, and [paper] the
  /// paper PDFs and pages are made for. [todoBlocks] answers the lists the
  /// note's `todo` fences are for its text (#1152), [linkSource] the links
  /// to resolve, and [kanban] says the Kanban feature is on (#1170).
  /// [slides] makes a PDF of a slides note's slides (#534): one 16:9 sheet
  /// a slide.
  ///
  /// Null when the user declined a step or stopped the work: the dialog
  /// closed itself, and a stop says nothing.
  Future<BuiltNoteExport?> build(
    BuildContext context, {
    required ExportFormat format,
    required String path,
    required String title,
    required String root,
    required Future<String> Function() readText,
    required Future<Uint8List> Function() readBytes,
    required MarkdownTheme theme,
    required PaperSize paper,
    required Future<PrintedTodoBlocks> Function(String text) todoBlocks,
    LinkSource? linkSource,
    bool kanban = false,
    bool slides = false,
  }) async {
    switch (format) {
      case ExportFormat.markdown:
        // The file's own bytes: `readNote` would hand back a leniently
        // decoded text, and re-encoding that is not the file on disk.
        return (
          payload: exportMarkdown(path: path, bytes: await readBytes()),
          selectable: true,
          engineFailure: null,
        );
      case ExportFormat.pdf:
        return await _pdf(
          context,
          path: path,
          title: title,
          root: root,
          readText: readText,
          theme: theme,
          paper: paper,
          todoBlocks: todoBlocks,
          linkSource: linkSource,
          kanban: kanban,
          slides: slides,
        );
      case ExportFormat.epub:
        return await _epub(
          context,
          path: path,
          title: title,
          root: root,
          readText: readText,
          todoBlocks: todoBlocks,
          linkSource: linkSource,
          kanban: kanban,
        );
      case ExportFormat.html:
        final text = await readText();
        return (
          payload: await exportNote(
            text: text,
            title: title,
            path: path,
            root: root,
            language: AppLanguages.resolved.id,
            format: ExportFileFormat.html,
            linkSource: linkSource,
            todoBlocks: await todoBlocks(text),
            kanban: kanban,
            // The page asks a printer for the paper the PDFs are made on.
            paper: paper,
          ),
          selectable: true,
          engineFailure: null,
        );
    }
  }

  Future<BuiltNoteExport?> _pdf(
    BuildContext context, {
    required String path,
    required String title,
    required String root,
    required Future<String> Function() readText,
    required MarkdownTheme theme,
    required PaperSize paper,
    required Future<PrintedTodoBlocks> Function(String text) todoBlocks,
    required LinkSource? linkSource,
    required bool kanban,
    required bool slides,
  }) async {
    // The machine prints the page with a browser engine, or draws it here
    // when it has none. Which of the two it will be is settled before the
    // note is read: a picture of the pages is not what everyone asked for —
    // no text to select or search, and minutes of drawing on a long note —
    // and finding out when the file is written is too late (#63).
    if (!await pdfPrinter.canPrint) {
      if (!context.mounted) return null;
      if (!await _confirmPdfPicture(context)) return null;
    }
    // The raster fallback draws with the note's own typography, so a cache
    // of its own goes with it.
    final cache = MathCache();
    // A browser print reports no progress and the drawing fallback can take
    // minutes on a novel: the dialog says the export is running and offers
    // the one way to stop it.
    final progress = ValueNotifier<PdfExportProgress?>(null);
    final done = Completer<void>();
    var cancelled = false;
    if (context.mounted) {
      showExportProgress(
        context,
        done: done.future,
        build: (context, {required modal}) => PdfExportProgressDialog(
          title: title,
          progress: progress,
          done: done.future,
          closeOnDone: modal,
          onCancel: () {
            cancelled = true;
            // The system WebView's print is the one engine that can be
            // stopped mid-flight; a desktop process is left to its own
            // timeout, and the flag aborts before anything is written or
            // drawn.
            if (systemWebViewPrints) {
              unawaited(WebViewPdfPrinter.cancel());
            }
          },
        ),
      );
    }
    try {
      // Read behind the dialog, as the EPUB branch does: a big note is not
      // instant, and a gap between the chooser closing and the dialog
      // opening reads as a stall (#63).
      final text = await readText();
      final printed = await exportNotePdf(
        text: text,
        title: title,
        path: path,
        root: root,
        language: AppLanguages.resolved.id,
        linkSource: linkSource,
        todoBlocks: await todoBlocks(text),
        printer: pdfPrinter,
        theme: theme,
        mathCache: cache,
        onProgress: (report) => progress.value = report,
        isCancelled: () => cancelled,
        slides: slides
            ? [for (final slide in splitSlides(text)) slide.markdown]
            : null,
        kanban: kanban,
        paper: paper,
      );
      return (
        payload: printed.payload,
        selectable: printed.selectable,
        engineFailure: printed.engineFailure,
      );
    } on PdfExportCancelled {
      // The dialog closed itself; a cancel says nothing.
      return null;
    } finally {
      if (!done.isCompleted) done.complete();
      progress.dispose();
      cache.dispose();
    }
  }

  Future<BuiltNoteExport?> _epub(
    BuildContext context, {
    required String path,
    required String title,
    required String root,
    required Future<String> Function() readText,
    required Future<PrintedTodoBlocks> Function(String text) todoBlocks,
    required LinkSource? linkSource,
    required bool kanban,
  }) async {
    // The book carries its pictures itself; the body is the same exported
    // page the other formats draw (#303). Building it — typesetting,
    // copying the pictures, writing the zip — is the slow part, and on a
    // phone it is seconds: the dialog says the app is working, where a PDF
    // has its own.
    final done = Completer<void>();
    var cancelled = false;
    if (context.mounted) {
      showExportProgress(
        context,
        done: done.future,
        build: (context, {required modal}) => ExportWorkingDialog(
          title: title,
          done: done.future,
          closeOnDone: modal,
          onCancel: () => cancelled = true,
        ),
      );
    }
    try {
      final text = await readText();
      return (
        payload: await epubExport(
          text: text,
          title: title,
          path: path,
          root: root,
          language: AppLanguages.resolved.id,
          linkSource: linkSource,
          todoBlocks: await todoBlocks(text),
          isCancelled: () => cancelled,
          kanban: kanban,
        ),
        selectable: true,
        engineFailure: null,
      );
    } on EpubExportCancelled {
      // The dialog closed itself; a cancel says nothing.
      return null;
    } finally {
      if (!done.isCompleted) done.complete();
    }
  }

  /// Asks whether a PDF should be drawn when this machine has no browser
  /// engine to print the page with (#63): what is written is a picture of
  /// the pages, with no text to select or search, and a long note is
  /// minutes of drawing it. True when the user lets it go on — false stops
  /// the export before the note is even read.
  Future<bool> _confirmPdfPicture(BuildContext context) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('export-pdf-picture-dialog'),
        title: Text(AppStrings.exportPdfNoEngineTitle),
        content: Text(AppStrings.exportPdfNoEngine),
        actions: [
          TextButton(
            key: const Key('export-pdf-picture-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppStrings.actionCancel),
          ),
          FilledButton(
            key: const Key('export-pdf-picture-anyway'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppStrings.exportAnyway),
          ),
        ],
      ),
    );
    return go ?? false;
  }
}
