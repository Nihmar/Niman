/// A web page converted into an EPUB or a PDF (#1293), from the question
/// `html_convert_dialog.dart` asks: the page is converted into a note in a
/// scratch folder outside the library, the note is made into the file the
/// way a note's own export makes it (`note_export_builder.dart`), and the
/// file goes where the user chose (`export_delivery.dart`) — outside the
/// app, or into a folder of the library.
///
/// The scratch folder is removed whatever happens: a stop, a failure, a
/// save dialog dismissed. Nothing of the page's conversion stays behind
/// but the file.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/export/export_folder.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/import/html/html_conversion.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/ui/convert_progress_dialog.dart';
import 'package:niman/src/ui/convert_words.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/html_convert_dialog.dart';
import 'package:niman/src/ui/html_convert_target.dart';
import 'package:niman/src/ui/note_export_builder.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The conversion of web pages into EPUB and PDF files, for one library
/// session.
final class HtmlExportFlow {
  /// Converts for [session]'s library, through [seams]; [reveal] shows a
  /// folder in the tree.
  const new({required this.session, required this.seams, required this.reveal});

  /// The library.
  final LibrarySession session;

  /// The printer, the book builder and the dialogs the files go through.
  final ExportSeams seams;

  /// Shows a folder in the tree.
  final void Function(String folder) reveal;

  static const AppLogger _log = AppLogger(name: 'html');

  /// Converts the pages at [sources], absolute paths, one after the other,
  /// into what [choice] says — an EPUB or a PDF each, written where its
  /// destination says. A stop of one stops the ones after it. [name] is
  /// given for a single page only.
  Future<void> run(
    BuildContext context,
    List<String> sources,
    HtmlConvertChoice choice, {
    String? name,
  }) async {
    final root = session.root;
    final ops = session.ops;
    final destination = choice.destination;
    if (root == null || ops == null || destination == null) return;
    // Read while the context is certainly valid: the pages are converted
    // one at a time, and each waits.
    final theme = markdownThemeOf(context, scaler: noteTextScalerOf(context));
    final attachments = await ops.attachmentsFolder;
    final linkType = await session.librarySettings.linkType;
    final delivery = ExportDelivery(
      saveExportFile: seams.saveExportFile,
      pickExportFolder: seams.pickExportFolder,
      wide: seams.wide,
      reveal: reveal,
      openRoot: () => session.root,
      wrote: (root, path) => session.wrote(root: root, files: [path]),
    );
    final builder = NoteExportBuilder(
      pdfPrinter: seams.pdfPrinter,
      epubExport: seams.epubExport,
    );
    final format = choice.target == HtmlConvertTarget.epub
        ? ExportFormat.epub
        : ExportFormat.pdf;
    for (final source in sources) {
      if (!context.mounted) return;
      final scratch = await Directory.systemTemp.createTemp('niman-html-');
      if (!context.mounted) {
        await _discard(scratch);
        return;
      }
      try {
        final goOn = await _one(
          context,
          source,
          name: sources.length == 1 ? name : null,
          scratch: scratch.path,
          root: root,
          attachments: attachments,
          linkType: linkType,
          choice: choice,
          format: format,
          theme: theme,
          builder: builder,
          delivery: delivery,
        );
        if (!goOn) return;
      } finally {
        await _discard(scratch);
      }
    }
  }

  /// Converts [source] into a note of [scratch], makes the note [format]
  /// and delivers it; false when the user stopped, which the pages after it
  /// are not converted after.
  Future<bool> _one(
    BuildContext context,
    String source, {
    required String? name,
    required String scratch,
    required String root,
    required String attachments,
    required LinkType linkType,
    required HtmlConvertChoice choice,
    required ExportFormat format,
    required MarkdownTheme theme,
    required NoteExportBuilder builder,
    required ExportDelivery delivery,
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final shown = htmlDisplayName(source, name);
    final conversion = await HtmlConversion.start(
      source: source,
      name: name,
      libraryRoot: scratch,
      parent: '',
      attachments: attachments,
      linkType: linkType,
      book: choice.book,
      words: convertWords(),
    );
    if (!context.mounted) {
      await conversion.cancel();
      return false;
    }
    ConvertProgressDialog.show(
      context,
      progress: conversion.progress,
      done: conversion.done,
      cancel: conversion.cancel,
      reading: AppStrings.htmlConvertReading,
      // Not "to Markdown": it is not.
      title: AppStrings.convertStart,
      key: const Key('html-convert-progress'),
      cancelKey: const Key('html-convert-cancel-progress'),
    );
    final HtmlConverted converted;
    try {
      converted = await conversion.done;
    } on HtmlConvertCancelled {
      _log.info('convert "$shown" to a file: cancelled');
      return false;
    } on Object catch (error) {
      _log.warning('convert "$shown" to a file failed: $error');
      messenger?.showSnackBar(
        SnackBar(content: Text(htmlConvertProblem(error, source, name: name))),
      );
      return true;
    }
    if (!context.mounted) return false;
    final note = File(p.joinAll([scratch, ...converted.open.split('/')]));
    final paper = await session.appSettings.pdfPaper;
    if (!context.mounted) return false;
    final BuiltNoteExport? built;
    try {
      built = await builder.build(
        context,
        format: format,
        path: converted.open,
        title: p.basenameWithoutExtension(converted.open),
        root: scratch,
        readText: () async =>
            utf8.decode(await note.readAsBytes(), allowMalformed: true),
        readBytes: note.readAsBytes,
        theme: theme,
        paper: paper,
        todoBlocks: (_) async => const {},
      );
    } on Object catch (error) {
      _log.warning('convert "$shown" to a file failed: $error');
      if (context.mounted) delivery.showFailed(context, error);
      return true;
    }
    // Declined or stopped on the builder's own dialog: said by it.
    if (built == null || !context.mounted) return false;
    final start = exportStartFolder(
      await session.librarySettings.exportFolder,
      root,
    );
    if (!context.mounted) return false;
    await delivery.deliverNote(
      context,
      built,
      choice.destination!,
      root: root,
      initialDirectory: start,
    );
    return true;
  }

  Future<void> _discard(Directory scratch) async {
    try {
      await scratch.delete(recursive: true);
    } on FileSystemException catch (error) {
      // A scratch folder that outlives us costs disk, not the conversion.
      _log.warning('scratch folder not removed: $error');
    }
  }
}
