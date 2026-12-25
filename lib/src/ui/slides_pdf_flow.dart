/// A slides note saved as a PDF (#534): one 16:9 sheet a slide, its text as
/// large as the slide's — the one export that is not a Convert, and keeps its
/// own entry in the note's menu. Asked where it goes, built by
/// `NoteFileBuilder` behind its progress, and written where the user chose.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_todo_sources.dart';
import 'package:niman/src/convert/note_file_builder.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/export/export_folder.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_progress_host.dart';
import 'package:niman/src/export/pdf_export_progress_dialog.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/slide_page.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/ui/convert/convert_questions.dart';
import 'package:niman/src/ui/convert/convert_ui.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/export_destination.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/library_folder_tile.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_row_tile.dart' show displayNameOf;
import 'package:niman/src/ui/whiteboard/whiteboard_export_pictures.dart';
import 'package:path/path.dart' as p;

/// Saves a slides note as a PDF.
final class SlidesPdfFlow {
  /// Saves from [session]'s library through [seams]. [guard] serializes
  /// mutating flows and [saveOpen] writes the open notes' edits first;
  /// [reveal] shows a folder in the tree; [todoBlocks] says what a `todo`
  /// fence is, as the conversion's does.
  new({
    required this.session,
    required this.seams,
    required this.guard,
    required this.saveOpen,
    required this.linkSource,
    required this.todoBlocks,
    required this.reveal,
  });

  /// The library.
  final LibrarySession session;

  /// The printer and the system's dialogs.
  final ExportSeams seams;

  /// Serializes mutating flows, reporting errors.
  final Future<void> Function(Future<void> Function() action) guard;

  /// Writes every open note's unsaved edits.
  final Future<void> Function() saveOpen;

  /// The library's link source.
  final LinkSource? Function() linkSource;

  /// The lists a note's `todo` fences are right now.
  final ConvertTodoSources? todoBlocks;

  /// Shows a folder of the library in the tree.
  final void Function(String folder) reveal;

  /// Saves the slides of the note at library-relative [path] as a PDF.
  Future<void> run(BuildContext context, String path) async {
    final root = session.root;
    final ops = session.ops;
    if (root == null || ops == null) return;
    // The theme is read while the context is certainly valid: the dialog and
    // the export itself both wait.
    final theme = markdownThemeOf(
      context,
      scaler: const TextScaler.linear(slideTextScale),
    );
    final ui = ConvertUi(context);
    final note = await ops.find(path);
    final title = note == null ? p.basename(path) : displayNameOf(note);
    final parent = p.posix.dirname(path);
    final destination = await ui.over(
      (context) => showExportDestinationDialog(
        context,
        what: AppStrings.exportDestinationWhat(
          AppStrings.exportFormatPdf,
          title,
        ),
        folder: parent == '.' ? '' : parent,
        pickFolder: (current) async => await ui.over<String?>(
          (context) => pickLibraryFolder(
            context,
            session,
            current: current,
            title: AppStrings.convertInto,
          ),
        ),
      ),
    );
    if (destination == null) return;
    await guard(() async {
      await saveOpen();
      // What is still to say is said over the app's own screen when the one
      // it was asked from is gone.
      final built = await ui.over(
        (context) => _build(context, path, title, root, theme),
      );
      if (built == null) return;
      final delivery = ExportDelivery(
        saveExportFile: seams.saveExportFile,
        pickExportFolder: seams.pickExportFolder,
        wide: seams.wide,
        reveal: reveal,
        openRoot: () => session.root,
        wrote: (root, path) => session.wrote(root: root, files: [path]),
      );
      final start = exportStartFolder(
        await session.librarySettings.exportFolder,
        root,
      );
      await ui.over(
        (context) => delivery.deliverNote(
          context,
          built,
          destination,
          root: root,
          initialDirectory: start,
        ),
      );
    });
  }

  /// Builds the PDF behind its progress; null when the user declined the
  /// picture or stopped it.
  Future<ConvertBuilt?> _build(
    BuildContext context,
    String path,
    String title,
    String root,
    MarkdownTheme theme,
  ) async {
    final ops = session.ops!;
    // The machine prints the page with an engine, or draws it here: asked
    // before the note is read, since a picture of the pages has no text to
    // select and takes minutes on a long note.
    if (!await seams.pdfPrinter.canPrint) {
      if (!context.mounted || !await confirmPdfPicture(context)) return null;
    }
    if (!context.mounted) return null;
    final progress = ValueNotifier<PdfExportProgress?>(null);
    final done = Completer<void>();
    var cancelled = false;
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
          if (systemWebViewPrints) unawaited(WebViewPdfPrinter.cancel());
        },
      ),
    );
    final links = linkSource();
    final whiteboards = whiteboardPicturesOf(session, root: root, links: links);
    try {
      return await NoteFileBuilder(
        pdfPrinter: seams.pdfPrinter,
        epubExport: seams.epubExport,
        theme: theme,
        language: AppLanguages.resolved.id,
        paper: await session.appSettings.pdfPaper,
        kanban: session.librarySettings.features.value.isOn(
          LibraryFeature.kindKanban,
        ),
        linkSource: links,
        whiteboards: whiteboards,
        todoBlocks: todoBlocks,
      ).build(
        format: ExportFormat.pdf,
        path: path,
        root: root,
        readText: () => ops.readNote(path),
        readBytes: () async =>
            Uint8List.fromList(await ops.readNoteBytes(path)),
        isCancelled: () => cancelled,
        onPdfProgress: (report) => progress.value = report,
        slides: true,
      );
    } finally {
      await whiteboards?.dispose();
      // The notifier is left to the collector: a modal dialog not built yet
      // would listen to one that is gone.
      if (!done.isCompleted) done.complete();
    }
  }
}
