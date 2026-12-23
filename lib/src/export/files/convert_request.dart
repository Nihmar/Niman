/// What a conversion into loose files is asked (#1547).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/process_run.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:niman/src/export/files/convert_result.dart';
import 'package:niman/src/export/paper_size.dart';

/// Where the files go.
sealed class ConvertDestination {
  const new();
}

/// A new folder, named [name] in [parent] (absolute): the notes' subfolders
/// are kept inside it. [name] is the one wanted; a taken name gets the next
/// free one (`name 2`), and the plan says which it got.
final class ConvertNewFolder extends ConvertDestination {
  /// A folder called [name], made in [parent].
  const new({required this.parent, required this.name});

  /// The folder it is made in.
  final String parent;

  /// The name it is wanted under.
  final String name;
}

/// The folder [folder] (absolute) itself, which may hold anything already:
/// the notes' subfolders are kept inside it, joining those of the same name,
/// and a file whose name is taken gets the next free one (`name 2`).
final class ConvertIntoFolder extends ConvertDestination {
  /// Files in [folder].
  const new(this.folder);

  /// The folder the files go in.
  final String folder;
}

/// Each file beside its note, in the note's own folder.
final class ConvertBeside extends ConvertDestination {
  /// Files beside their notes.
  const new();
}

/// A conversion: which notes, into what, and where.
///
/// Plain data: it is the message the conversion's isolate is spawned with.
@immutable
final class ConvertRequest {
  /// Converts the notes of [dir] — or of [paths] — of the library at [root]
  /// into [format] files placed by [destination].
  const new({
    required this.root,
    required this.dir,
    required this.format,
    required this.language,
    required this.destination,
    this.paths,
    this.engine,
    this.runner,
    this.kanban = false,
    this.paper = PaperSize.a4,
    this.plan,
    this.only,
  });

  /// The library's root, absolute.
  final String root;

  /// The folder converted, absolute: every note under it. With [paths] it is
  /// the library's root, as in `TreeExport.start`.
  final String dir;

  /// The notes and folders converted, relative to [root] (the marked rows):
  /// those, and all a folder holds, instead of all of [dir].
  final List<String>? paths;

  /// What each note becomes.
  final ExportFormat format;

  /// The language of a page's text.
  final String language;

  /// Where the files go.
  final ConvertDestination destination;

  /// The PDF format's browser (Edge, Chromium) where the machine prints with
  /// one; null where the system WebView prints, or where no format is PDF.
  final String? engine;

  /// Runs the engine's process; null runs the real one, and a test hands in
  /// a top-level function of its own — a closure cannot cross the isolate.
  final ProcessRunner? runner;

  /// Whether the Kanban feature is on (#1170): a board is then drawn as one.
  final bool kanban;

  /// What a PDF is printed on, and an HTML page asks a printer for (#1285).
  final PaperSize paper;

  /// The plan a retry runs again, rather than a new walk: the same folder and
  /// the same names ([retrying]).
  final ConvertPlan? plan;

  /// With a [plan], the notes (library-relative) it converts again; the
  /// others are in the plan for the links to name, and are left alone.
  final Set<String>? only;

  /// This request run again for the notes [result] failed, and only those,
  /// under the plan it ran by: into the same folder, as the same names.
  ///
  /// [unfinished] adds the notes a stopped run never reached.
  ConvertRequest retrying(ConvertResult result, {bool unfinished = false}) =>
      ConvertRequest(
        root: root,
        dir: dir,
        paths: paths,
        format: format,
        language: language,
        destination: destination,
        engine: engine,
        runner: runner,
        kanban: kanban,
        paper: paper,
        plan: result.plan,
        only: {
          for (final failure in result.failures) failure.path,
          if (unfinished) ...result.unfinished,
        },
      );
}
