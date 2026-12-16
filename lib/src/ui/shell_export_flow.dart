/// Exporting from the shell (#24, split out of `shell.dart` for #710): a
/// note as Markdown, HTML, PDF or EPUB, a folder or the library as one zip
/// or book — the format asked, the destination picked, the work behind its
/// progress dialog, and where the file landed said.
///
/// Nothing here touches the shell's state: the note to export is a fact it
/// is handed, and what it needs of the shell — its guard, its unsaved
/// edits, whether the window is wide — are narrow callbacks.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/export_folder.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_progress_dialog.dart';
import 'package:niman/src/export/export_progress_host.dart';
import 'package:niman/src/export/export_tree.dart';
import 'package:niman/src/export/export_tree_book.dart';
import 'package:niman/src/export/pdf_printer.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/export/slide_page.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/export_destination.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/library_folder_tile.dart';
import 'package:niman/src/ui/note_export_builder.dart';
import 'package:niman/src/ui/settings_exports.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree.dart';
import 'package:path/path.dart' as p;

/// Runs the shell's exports.
final class ShellExportFlow {
  /// Creates the flow over [controller]'s library.
  new({
    required this.controller,
    required this.guard,
    required this.saveOpen,
    required this.saveExportFile,
    required this.pickExportFolder,
    required this.pdfPrinter,
    required this.pdfEngineLookup,
    required this.epubMetadataProblem,
    required this.epubExport,
    required this.linkSource,
    required this.todoBlocks,
    required this.wide,
    required this.shownNote,
    required this.reveal,
  });

  /// The open library's session.
  final LibrarySession controller;

  /// Serializes mutating flows, reporting errors.
  final Future<void> Function(Future<void> Function() action) guard;

  /// Writes every open note's unsaved edits: what is exported is the note
  /// as it stands.
  final Future<void> Function() saveOpen;

  /// Saves one exported file where the user picks.
  final SaveExportFile saveExportFile;

  /// Picks the folder a folder's export is written into.
  final PickExportFolder pickExportFolder;

  /// Prints a page to PDF with a browser engine, when there is one.
  final PdfPrinter pdfPrinter;

  /// Looks for the desktop's browser engine; null when there is none.
  final Future<String?> Function() pdfEngineLookup;

  /// Why a folder's book would carry no metadata, or null.
  final EpubMetadataLookup epubMetadataProblem;

  /// Builds a note's EPUB.
  final EpubNoteExport epubExport;

  /// The library's link source, for the links an export resolves.
  final LinkSource? Function() linkSource;

  /// The lists a note's `todo` fences are right now (#1152), by the key of
  /// their source: asked of the tasks, on this isolate, for the note at
  /// library-relative `path` whose text is `text` — an export reads nothing.
  final Future<PrintedTodoBlocks> Function(String path, String text) todoBlocks;

  /// Whether the window is wide: a dialog asks there, a sheet on a phone.
  final bool Function() wide;

  /// The text note on screen, or null: a picture, a PDF or a book shown
  /// instead has nothing to export.
  final String? Function() shownNote;

  /// Shows a folder of the library in the tree, by library-relative path.
  final void Function(String folder) reveal;

  /// What a note's file goes through, for the flows that make one too.
  ExportSeams get seams => ExportSeams(
    pdfPrinter: pdfPrinter,
    epubExport: epubExport,
    saveExportFile: saveExportFile,
    pickExportFolder: pickExportFolder,
    wide: wide,
  );

  late final NoteExportBuilder _builder = NoteExportBuilder(
    pdfPrinter: pdfPrinter,
    epubExport: epubExport,
  );

  late final ExportDelivery _delivery = ExportDelivery(
    saveExportFile: saveExportFile,
    pickExportFolder: pickExportFolder,
    wide: wide,
    reveal: reveal,
    openRoot: () => controller.root,
    wrote: (root, path) => controller.wrote(root: root, files: [path]),
  );

  /// Whether the Kanban feature is on (#1170): a board is exported as one.
  bool get _kanban =>
      controller.librarySettings.features.value.isOn(LibraryFeature.kindKanban);

  /// Exports the note at [path] as a file (#24): asks which format and
  /// where it goes — outside the app or into the library — reads the note
  /// (the buffer's edits first) and writes it there.
  ///
  /// [slidesPdf] exports a slides note's slides (#534): a PDF, one 16:9
  /// sheet a slide, its text as large as the slide's, no format to ask.
  Future<void> runNoteExport(
    BuildContext context,
    String path, {
    bool slidesPdf = false,
    Rect? anchor,
  }) async {
    // The theme is read while the context is certainly valid: the dialog
    // and the export itself both wait.
    final theme = markdownThemeOf(
      context,
      scaler: slidesPdf
          ? const TextScaler.linear(slideTextScale)
          : noteTextScalerOf(context),
    );
    final format = slidesPdf
        ? ExportFormat.pdf
        : await _chooseExportFormat(context, anchor: anchor);
    if (format == null || !context.mounted) return;
    final ops = controller.ops;
    final root = controller.root;
    if (ops == null || root == null) return;
    final note = await ops.find(path);
    final title = note == null ? p.basename(path) : displayNameOf(note);
    if (!context.mounted) return;
    final destination = await showExportDestinationDialog(
      context,
      what: AppStrings.exportDestinationWhat(_exportFormatName(format), title),
      // The note's own folder: a file beside what it was made from.
      folder: _parentOf(path),
      pickFolder: (current) => pickLibraryFolder(
        context,
        controller,
        current: current,
        title: AppStrings.convertInto,
      ),
    );
    if (destination == null || !context.mounted) return;
    await guard(() async {
      // What is exported is the note as it stands, not as it was last
      // written: the editors' pending edits land first.
      await saveOpen();
      if (!context.mounted) return;
      final paper = await controller.appSettings.pdfPaper;
      if (!context.mounted) return;
      final built = await _builder.build(
        context,
        format: format,
        path: path,
        title: title,
        root: root,
        readText: () => ops.readNote(path),
        readBytes: () => ops.readNoteBytes(path),
        theme: theme,
        paper: paper,
        todoBlocks: (text) => todoBlocks(path, text),
        linkSource: linkSource(),
        kanban: _kanban,
        slides: slidesPdf,
      );
      if (built == null) return;
      final start = exportStartFolder(
        await controller.librarySettings.exportFolder,
        root,
      );
      if (!context.mounted) return;
      await _delivery.deliverNote(
        context,
        built,
        destination,
        root: root,
        // Where the library says the dialog opens (#1286).
        initialDirectory: start,
      );
    });
  }

  /// The library-relative folder holding [path]: '' for the top.
  static String _parentOf(String path) {
    final parent = p.posix.dirname(path);
    return parent == '.' ? '' : parent;
  }

  /// Exports the note showing, from the palette (#24).
  Future<void> runShownNoteExport(BuildContext context) async {
    final path = shownNote();
    if (path == null) return;
    await runNoteExport(context, path);
  }

  /// Exports the folder of a tree row, from its menu, with the chooser
  /// anchored at [anchor].
  Future<void> runRowFolderExport(
    BuildContext context,
    String dir,
    Rect? anchor,
  ) => runFolderExport(context, dir, library: false, anchor: anchor);

  /// The exports Settings → Export starts (#1411): the note showing and
  /// the library.
  SettingsExports get settingsExports => SettingsExports(
    shownNote: shownNote,
    exportNote: runShownNoteExport,
    exportLibrary: (context) => runFolderExport(context, '', library: true),
  );

  /// Asks which format to export in: the wide window's dialog, the phone's
  /// sheet — a pointer's menu, from [anchor], in a narrow window.
  Future<ExportFormat?> _chooseExportFormat(
    BuildContext context, {
    Rect? anchor,
  }) {
    // The rows close the route they sit in: the caller's own navigator may
    // be a nested one (the settings window's), not the dialog's.
    List<Widget> formats(BuildContext context) => [
      for (final format in ExportFormat.values)
        ListTile(
          key: Key('export-format-${format.name}'),
          title: Text(_exportFormatName(format)),
          onTap: () => Navigator.of(context).pop(format),
        ),
    ];
    if (wide()) {
      return showDialog<ExportFormat>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('export-dialog'),
          title: Text(AppStrings.exportTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: formats(context),
          ),
        ),
      );
    }
    return showActionSheet<ExportFormat>(
      context,
      title: AppStrings.exportTitle,
      sheetKey: const Key('export-sheet'),
      anchor: anchor,
      items: formats,
    );
  }

  static String _exportFormatName(ExportFormat format) => switch (format) {
    ExportFormat.markdown => AppStrings.exportFormatMarkdown,
    ExportFormat.html => AppStrings.exportFormatHtml,
    ExportFormat.pdf => AppStrings.exportFormatPdf,
    ExportFormat.epub => AppStrings.exportFormatEpub,
  };

  /// Exports the folder at library-relative [dir] ('' = the library root)
  /// as one zip or book (#24): asks the format and where it goes — outside
  /// the app or into the library — runs the export behind its progress
  /// dialog, and says where the file landed.
  Future<void> runFolderExport(
    BuildContext context,
    String dir, {
    required bool library,
    Rect? anchor,
  }) async {
    final root = controller.root;
    if (root == null) return;
    // The isolate reads the notes from disk, so the buffers' pending edits
    // land before it starts — and before the pickers, so the write happens
    // while the user is choosing (M2).
    await guard(saveOpen);
    // The system WebView needs no engine at all; Linux and Windows look
    // for one now, before the chooser asks whether PDF is on offer.
    final engine = systemWebViewPrints ? null : await pdfEngineLookup();
    if (!context.mounted) return;
    final format = await _chooseExportTreeFormat(
      context,
      library: library,
      pdfAvailable: systemWebViewPrints || engine != null,
      anchor: anchor,
    );
    if (format == null || !context.mounted) return;
    // A book's metadata is its folder's `index.md`: without one the book
    // would carry the folder's name and nothing else. Asked before the
    // destination is even chosen, so the export can be stopped and the
    // note written first (E3).
    if (format == ExportTreeFormat.epub) {
      final problem = await epubMetadataProblem(
        dir.isEmpty ? root : p.join(root, dir),
      );
      if (!context.mounted) return;
      if (problem != null && !await _confirmEpubMetadata(context, problem)) {
        return;
      }
      if (!context.mounted) return;
    }
    final name = dir.isEmpty ? p.basename(root) : p.basename(dir);
    final destination = await showExportDestinationDialog(
      context,
      what: AppStrings.exportDestinationWhat(_treeFormatName(format), name),
      // Beside the folder, where its parent is.
      folder: _parentOf(dir),
      pickFolder: (current) => pickLibraryFolder(
        context,
        controller,
        current: current,
        title: AppStrings.convertInto,
      ),
    );
    if (destination == null || !context.mounted) return;
    // A book is a `.epub`.
    final extension = format == ExportTreeFormat.epub ? 'epub' : 'zip';
    final target = await _delivery.treeTarget(
      destination,
      name: name,
      extension: extension,
      root: root,
      initialDirectory: exportStartFolder(
        await controller.librarySettings.exportFolder,
        root,
      ),
    );
    if (target == null || !context.mounted) return;
    await _runTreeExport(
      context,
      root: root,
      target: target,
      dir: dir.isEmpty ? root : p.join(root, dir),
      format: format,
      engine: engine,
      // A book with no identifier of its own is named by where it is in
      // the library (#1307).
      libraryPath: dir.isEmpty ? name : dir,
    );
  }

  /// Exports the marked rows of the tree (#1455): the library-relative
  /// [paths], notes and folders, in one zip through the same settings as a
  /// folder's — the format asked (a book is not on offer: a selection has no
  /// order of its own to read in), where it goes, the progress dialog. True
  /// once it ran, false when a dialog was turned back from (#1549).
  Future<bool> runSelectionExport(
    BuildContext context,
    List<String> paths, {
    Rect? anchor,
  }) async {
    final root = controller.root;
    if (root == null || paths.isEmpty) return false;
    await guard(saveOpen);
    final engine = systemWebViewPrints ? null : await pdfEngineLookup();
    if (!context.mounted) return false;
    final format = await _chooseExportTreeFormat(
      context,
      library: false,
      selection: true,
      pdfAvailable: systemWebViewPrints || engine != null,
      anchor: anchor,
    );
    if (format == null || !context.mounted) return false;
    final name = AppStrings.exportSelectionName;
    final destination = await showExportDestinationDialog(
      context,
      what: AppStrings.exportDestinationWhat(_treeFormatName(format), name),
      // Beside the first of them.
      folder: _parentOf(paths.first),
      pickFolder: (current) => pickLibraryFolder(
        context,
        controller,
        current: current,
        title: AppStrings.convertInto,
      ),
    );
    if (destination == null || !context.mounted) return false;
    final target = await _delivery.treeTarget(
      destination,
      name: name,
      extension: 'zip',
      root: root,
      initialDirectory: exportStartFolder(
        await controller.librarySettings.exportFolder,
        root,
      ),
    );
    if (target == null || !context.mounted) return false;
    await _runTreeExport(
      context,
      root: root,
      target: target,
      dir: root,
      format: format,
      engine: engine,
      libraryPath: name,
      paths: paths,
    );
    return true;
  }

  /// Runs the export into [target] behind its progress dialog, and says where
  /// the file landed: a folder's, the library's or a selection's [paths].
  Future<void> _runTreeExport(
    BuildContext context, {
    required String root,
    required TreeExportTarget target,
    required String dir,
    required ExportTreeFormat format,
    required String? engine,
    required String libraryPath,
    List<String>? paths,
  }) async {
    final TreeExport export;
    try {
      export = await TreeExport.start(
        dir: dir,
        zipPath: target.path,
        format: format,
        language: AppLanguages.resolved.id,
        engine: engine,
        kanban: _kanban,
        paper: await controller.appSettings.pdfPaper,
        libraryPath: libraryPath,
        paths: paths,
      );
    } on Object catch (error) {
      if (context.mounted) _delivery.showFailed(context, error);
      return;
    }
    if (!context.mounted) return;
    showExportProgress(
      context,
      // Over however it ends: the export's own errors are reported below.
      done: export.done.then<void>((_) {}, onError: (Object _) {}),
      build: (context, {required modal}) =>
          ExportProgressDialog(export: export, closeOnDone: modal),
    );
    try {
      final result = await export.done;
      // Published whether or not the screen is still there: a staged file
      // left behind is a file the user never asked for.
      final landing = await _delivery.publishTree(target, root: root);
      if (!context.mounted) return;
      _delivery.showLanded(context, landing);
      // What was left out is said until the report draws it (#1548).
      if (result.failures.isNotEmpty) {
        _delivery.showFailed(
          context,
          result.failures.map((failure) => failure.path).join(', '),
        );
      }
    } on ExportCancelled catch (cancelled) {
      // The dialog closed itself; a cancel says nothing unless the zip is
      // still there (a Windows handle the killed isolate did not let go).
      if (!cancelled.zipLeftBehind || !context.mounted) return;
      _delivery.showFailed(context, cancelled);
    } on Object catch (error) {
      if (context.mounted) _delivery.showFailed(context, error);
    }
  }

  /// Asks whether an EPUB export should go on when the folder has no
  /// metadata source (#303, E3): the book would carry the folder's name and
  /// no author, cover or series. True when the user lets it go on — false
  /// stops the export before anything is written.
  Future<bool> _confirmEpubMetadata(
    BuildContext context,
    EpubMetadataProblem problem,
  ) async {
    final message = switch (problem) {
      EpubMetadataProblem.missingIndex => AppStrings.exportEpubNoIndex,
      EpubMetadataProblem.missingFrontmatter =>
        AppStrings.exportEpubNoFrontmatter,
    };
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('export-epub-metadata-dialog'),
        title: Text(AppStrings.exportEpubNoMetadataTitle),
        content: Text(message),
        actions: [
          TextButton(
            key: const Key('export-epub-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppStrings.actionCancel),
          ),
          FilledButton(
            key: const Key('export-epub-anyway'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppStrings.exportAnyway),
          ),
        ],
      ),
    );
    return go ?? false;
  }

  /// Asks which format a folder or the library is exported in: the wide
  /// window's dialog, the phone's sheet. [pdfAvailable] is decided by the
  /// caller, after the engine search has answered. A pointer's menu, in a
  /// narrow window, grows from [anchor].
  Future<ExportTreeFormat?> _chooseExportTreeFormat(
    BuildContext context, {
    required bool library,
    required bool pdfAvailable,
    bool selection = false,
    Rect? anchor,
  }) {
    final title = selection
        ? AppStrings.exportTitle
        : library
        ? AppStrings.exportLibraryTitle
        : AppStrings.exportFolderTitle;
    // The rows close the route they sit in, as the note's chooser does.
    List<Widget> formats(BuildContext context) => [
      for (final format in ExportTreeFormat.values)
        if ((format != ExportTreeFormat.pdf || pdfAvailable) &&
            !(selection && format == ExportTreeFormat.epub))
          ListTile(
            key: Key('export-tree-${format.name}'),
            title: Text(_treeFormatName(format)),
            onTap: () => Navigator.of(context).pop(format),
          ),
    ];
    if (wide()) {
      return showDialog<ExportTreeFormat>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('export-tree-dialog'),
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: formats(context),
          ),
        ),
      );
    }
    return showActionSheet<ExportTreeFormat>(
      context,
      title: title,
      sheetKey: const Key('export-tree-sheet'),
      anchor: anchor,
      items: formats,
    );
  }

  static String _treeFormatName(ExportTreeFormat format) => switch (format) {
    ExportTreeFormat.markdown => AppStrings.exportFormatMarkdown,
    ExportTreeFormat.html => AppStrings.exportFormatHtml,
    ExportTreeFormat.pdf => AppStrings.exportFormatPdf,
    ExportTreeFormat.epub => AppStrings.exportFormatEpub,
  };
}
