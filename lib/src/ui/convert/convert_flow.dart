/// Convert, from wherever it is asked (#1548): the tree's rows, the palette,
/// Settings, a drop, a share. One flow for a note, marked notes, a folder, the
/// library, books and web pages: the question, the questions a format may
/// ask, one run over everything chosen with its progress and its Stop, and the
/// report with Retry — one conversion at a time.
library;

import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_env.dart';
import 'package:niman/src/convert/convert_fence_sources.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_runner.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/convert/convert_spec.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/convert/convert_steps.dart';
import 'package:niman/src/core/background_work.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/export/export_folder.dart';
import 'package:niman/src/export/export_progress_host.dart';
import 'package:niman/src/export/pdf_webview.dart';
import 'package:niman/src/import/html/html_file.dart' show htmlPickerExtensions;
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/project_book.dart';
import 'package:niman/src/ui/convert/convert_dialog.dart';
import 'package:niman/src/ui/convert/convert_flow_env.dart';
import 'package:niman/src/ui/convert/convert_flow_say.dart';
import 'package:niman/src/ui/convert/convert_lifecycle.dart';
import 'package:niman/src/ui/convert/convert_questions.dart';
import 'package:niman/src/ui/convert/convert_readers.dart';
import 'package:niman/src/ui/convert/convert_run_dialog.dart';
import 'package:niman/src/ui/convert/convert_ui.dart';
import 'package:niman/src/ui/export_delivery.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/library_folder_tile.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

const AppLogger _log = AppLogger(name: 'convert');

/// Converts for one library session.
final class ConvertFlow {
  /// Converts in [session]'s library through [seams]. [saveOpen] writes the
  /// unsaved edits of open notes first; [pdfEngineLookup] finds the desktop's
  /// print engine; [epubMetadataProblem] says whether a book would carry no
  /// metadata; [reveal] shows a folder of the library in the tree and [open]
  /// opens a note, both by library-relative path.
  new({
    required this.session,
    required this.seams,
    required this.guard,
    required this.saveOpen,
    required this.pdfEngineLookup,
    required this.epubMetadataProblem,
    required this.linkSource,
    required this.fences,
    required this.reveal,
    required this.open,
    this.readers,
    this.pauseOnLeave,
    this.background,
    this.stepFactory = ConvertSteps.of,
  });

  /// The library.
  final LibrarySession session;

  /// The printer, the book builder and the system's dialogs.
  final ExportSeams seams;

  /// Serializes mutating flows, reporting errors: the shell's guard.
  final Future<void> Function(Future<void> Function() action) guard;

  /// Writes every open note's unsaved edits: what is converted is the note as
  /// it stands.
  final Future<void> Function() saveOpen;

  /// Looks for the desktop's print engine; null when there is none.
  final Future<String?> Function() pdfEngineLookup;

  /// Why a folder's book would carry no metadata, or null.
  final EpubMetadataLookup epubMetadataProblem;

  /// The library's link source, for the links an export resolves.
  final LinkSource? Function() linkSource;

  /// The lists a note's `todo` fences are right now, by the sources of the
  /// fences, for the library-relative note.
  final ConvertFenceSources? fences;

  /// Shows a folder of the library in the tree.
  final void Function(String folder) reveal;

  /// Opens a note of the library.
  final void Function(String note) open;

  /// What is read before asking; the real one when null, and a test's own.
  final ConvertReaders? readers;

  /// Whether leaving the app pauses a run nothing keeps going; the phones'
  /// answer when null.
  final bool? pauseOnLeave;

  /// What keeps a run going with the app in the background; null for none.
  final BackgroundWork? background;

  /// Makes the steps of the jobs; a test's own.
  final List<ConvertStep> Function(List<ConvertSpec> specs, ConvertEnv env)
  stepFactory;

  bool _running = false;

  /// Whether a conversion is under way: a second is refused, and says so.
  bool get running => _running;

  /// Converts the rows picked in the tree: [picks] are library-relative.
  /// [onStarted] is told when the run starts — the dialog confirmed, the
  /// questions answered — which is when the tree's selection ends.
  Future<void> convertPicks(
    BuildContext context,
    List<ConvertPick> picks, {
    void Function()? onStarted,
  }) async {
    final root = session.root;
    if (root == null) return _needsLibrary(context);
    await convert(
      context,
      ConvertSources.fromLibrary(picks, root: root),
      onStarted: onStarted,
    );
  }

  /// Converts files from outside — a drop, a share, a picker — at the
  /// absolute [files]. [name] is what a single file is called when its copy is
  /// not, and [kind] what it is when neither says; [consume] deletes the files
  /// afterwards, whatever happened: a share's copies in the app's cache.
  Future<void> convertFiles(
    BuildContext context,
    List<String> files, {
    String? name,
    ConvertKind? kind,
    bool consume = false,
  }) async {
    final root = session.root;
    if (root == null) {
      _needsLibrary(context);
      // A share's copy goes whether or not there is a library to take it.
      if (consume) await _delete(files);
    } else {
      await convert(
        context,
        ConvertSources.fromFiles(files, root: root, name: name, kind: kind),
        consume: consume ? files : const [],
      );
    }
  }

  static Future<void> _delete(List<String> files) async {
    for (final file in files) {
      try {
        await File(file).delete();
      } on FileSystemException {
        // A cache file that outlives us costs disk, not the conversion.
      }
    }
  }

  /// Asks for a book — or, with [page], a saved web page — with the system's
  /// picker, and converts it.
  Future<void> pickAndConvert(
    BuildContext context, {
    required bool page,
  }) async {
    final picked = await FilePicker.pickFile(
      dialogTitle: page
          ? AppStrings.htmlConvertPickTitle
          : AppStrings.epubConvertPickTitle,
      type: FileType.custom,
      allowedExtensions: page ? htmlPickerExtensions : const ['epub'],
    );
    final path = picked?.path;
    if (path == null || !context.mounted) return;
    await convertFiles(context, [path]);
  }

  void _needsLibrary(BuildContext context) => ScaffoldMessenger.maybeOf(context)
      ?.showSnackBar(SnackBar(content: Text(AppStrings.convertNeedsLibrary)));

  /// Converts [sources]: asks, runs and reports. [onStarted] is told when the
  /// run starts; [consume] are files to delete at the end.
  Future<void> convert(
    BuildContext context,
    ConvertSources sources, {
    void Function()? onStarted,
    List<String> consume = const [],
  }) async {
    final root = session.root;
    try {
      if (root == null || session.ops == null) {
        _needsLibrary(context);
      } else if (_running) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text(AppStrings.convertBusy)));
      } else if (sources.isEmpty && sources.leftOut.isEmpty) {
        return;
      } else {
        _running = true;
        final ui = ConvertUi(context);
        try {
          await _convert(ui, sources, root, onStarted);
        } on Object catch (error, trace) {
          // Said, not lost in a future nobody waits for.
          _log.error('convert failed: $error\n$trace');
          await ui.over(
            (context) async => ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(content: Text(AppStrings.convertFailed(error))),
            ),
          );
        } finally {
          _running = false;
        }
      }
    } finally {
      await _delete(consume);
    }
  }

  Future<void> _convert(
    ConvertUi ui,
    ConvertSources sources,
    String root,
    void Function()? onStarted,
  ) async {
    // What is converted is the note as it stands, not as it was last
    // written: the editors' pending edits land first.
    await guard(saveOpen);
    // The system WebView needs no engine at all; the desktops look for one
    // now, before the dialog says whether PDF is on offer.
    final engine = systemWebViewPrints ? null : await pdfEngineLookup();
    if (!ui.alive) return;
    final libraryName = p.basename(root);
    final choices = await ui.over(
      (context) => showConvertDialog(
        context,
        sources: sources,
        pdfAvailable: systemWebViewPrints || engine != null,
        readers: readers ?? ConvertReaders.real(root),
        pickFolder: (current) async => await ui.over<String?>(
          (context) => pickLibraryFolder(
            context,
            session,
            current: current,
            title: AppStrings.convertInto,
          ),
        ),
        libraryName: libraryName,
        sheet: !seams.wide(),
      ),
    );
    if (choices == null || !ui.alive) return;
    final specs = ConvertSpecs.of(
      choices,
      root: root,
      libraryName: libraryName,
      selectionName: AppStrings.exportSelectionName,
    );
    if (!await _questions(ui, specs, root)) return;
    final read = await _bookOf(specs);
    if (!ui.alive) return;
    if (read != null &&
        (read.loose.isNotEmpty || read.gone.isNotEmpty) &&
        await ui.over<bool>((context) => confirmBookGaps(context, read)) !=
            true) {
      return;
    }
    final book = read == null
        ? null
        : (
            note: read.path,
            at: read.project.notePath,
            text: await read.file(session),
          );
    final outside = await _outsideFolder(specs);
    if (outside == null && _needsOutside(specs)) return;
    if (!ui.alive) return;
    final env = await ui.over(
      (context) => convertEnvOf(
        context,
        session: session,
        seams: seams,
        root: root,
        libraryName: libraryName,
        engine: engine,
        outsideFolder: outside,
        linkSource: linkSource(),
        fences: fences,
        book: book,
      ),
    );
    if (env == null) return;
    final delivery = ExportDelivery(
      saveExportFile: seams.saveExportFile,
      pickExportFolder: seams.pickExportFolder,
      wide: seams.wide,
      reveal: reveal,
      openRoot: () => session.root,
      wrote: (root, path) => session.wrote(root: root, files: [path]),
    );
    var steps = stepFactory(specs, env);
    final background = _needsScreen(specs) ? null : this.background;
    onStarted?.call();
    try {
      while (true) {
        // The caller's screen may be gone by now; the root's is there.
        final report = await ui.over(
          (context) => _run(context, steps, background),
        );
        if (report == null) return;
        final again = await ui.over(
          (context) => sayConvertReport(
            context,
            report: report,
            session: session,
            root: root,
            delivery: delivery,
            reveal: reveal,
            open: open,
          ),
        );
        if (again != true) return;
        steps = report.retries;
        if (steps.isEmpty) return;
      }
    } finally {
      await env.builder.whiteboards?.dispose();
    }
  }

  /// One run of [steps] behind its progress; the report when it is over.
  Future<ConvertReport> _run(
    BuildContext context,
    List<ConvertStep> steps,
    BackgroundWork? background,
  ) async {
    final runner = ConvertRunner(steps, concurrency: convertConcurrency());
    final lifecycle = ConvertLifecycle(
      runner,
      enabled: pauseOnLeave,
      background: background,
    )..attach();
    final running = runner.run();
    showExportProgress(
      context,
      done: running.then<void>((_) {}, onError: (Object _) {}),
      sheet: true,
      build: (context, {required modal}) =>
          ConvertRunDialog(runner: runner, done: running, closeOnDone: modal),
    );
    ConvertReport? report;
    try {
      return report = await running;
    } finally {
      // Its notifier is not disposed: a modal dialog may not have been built
      // yet, and would listen to a notifier that is gone. It holds nothing
      // the collector cannot take.
      lifecycle.detach(report);
    }
  }

  /// The questions a format may ask before anything is written; false when
  /// the user declines one.
  Future<bool> _questions(
    ConvertUi ui,
    List<ConvertSpec> specs,
    String root,
  ) async {
    for (final spec in specs) {
      // A book of a folder or of the library carries its metadata's note.
      if (spec case TreeSpec(book: true, paths: null)) {
        final problem = await epubMetadataProblem(
          spec.dir.isEmpty ? root : p.joinAll([root, ...spec.dir.split('/')]),
        );
        if (!ui.alive) return false;
        if (problem != null &&
            await ui.over<bool>(
                  (context) => confirmEpubMetadata(context, problem),
                ) !=
                true) {
          return false;
        }
      }
    }
    final printsPdf = specs.any(
      (spec) =>
          (spec is OneNoteSpec && spec.format == ConvertNoteFormat.pdf) ||
          (spec is PageFileSpec && spec.format == ConvertNoteFormat.pdf),
    );
    if (printsPdf && !await seams.pdfPrinter.canPrint) {
      return await ui.over(confirmPdfPicture) ?? false;
    }
    return true;
  }

  /// The book the one note converted is, when it is a project's Manuscript.
  Future<ProjectBook?> _bookOf(List<ConvertSpec> specs) async =>
      switch (specs) {
        [OneNoteSpec(:final path)] => await libraryBookOf(session, path),
        _ => null,
      };

  /// Whether a job of [specs] cannot do without the screen, and waits for the
  /// app to be back: the system's save dialog, which asks where a single file
  /// goes, and a PDF, whose print by a WebView with the app away is not to be
  /// counted on.
  static bool _needsScreen(List<ConvertSpec> specs) => specs.any(
    (spec) => switch (spec) {
      OneNoteSpec(:final format, :final where) =>
        format == ConvertNoteFormat.pdf || where == ConvertWhere.outside,
      PageFileSpec(:final format, :final where, :final oneOfSeveral) =>
        format == ConvertNoteFormat.pdf ||
            (where == ConvertWhere.outside && !oneOfSeveral),
      LooseNotesSpec(:final format) ||
      TreeSpec(:final format) => format == ConvertNoteFormat.pdf,
      BookSpec() || PageNotesSpec() => false,
    },
  );

  static bool _needsOutside(List<ConvertSpec> specs) => specs.any(
    (spec) => switch (spec) {
      LooseNotesSpec() => spec.where == ConvertWhere.outside,
      TreeSpec() => spec.where == ConvertWhere.outside,
      PageFileSpec() => spec.where == ConvertWhere.outside && spec.oneOfSeveral,
      _ => false,
    },
  );

  /// The place outside the app the run's loose files and zips go, picked once
  /// with the system's folder picker; null when none is needed or the user
  /// dismissed it.
  Future<String?> _outsideFolder(List<ConvertSpec> specs) async {
    if (!_needsOutside(specs)) return null;
    final root = session.root;
    return await seams.pickExportFolder(
      dialogTitle: AppStrings.convertStart,
      initialDirectory: root == null
          ? null
          : exportStartFolder(await session.librarySettings.exportFolder, root),
    );
  }
}
