/// What the shell lends a note for its sheet (#1591): the projects, the notes a
/// link is picked from, and whether the sheets are open.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/note_relocation.dart';
import 'package:niman/src/library/note_rewrites.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/note_tasks_host.dart';

/// The sheets of a library's notes.
final class ProjectSheets {
  /// The sheets of the projects [state] knows.
  new({
    required this.state,
    required this.pickLink,
    required this.make,
    required this.linkTo,
    required this.openNote,
    this.tasks,
    this.convert,
  });

  /// The projects.
  final ProjectsState state;

  /// Asks for a note of the project a field can link to, or makes one, and
  /// answers the link; null when it was given up.
  final Future<String?> Function(
    BuildContext context,
    Project project,
    ProjectField field,
  )
  pickLink;

  /// Makes a note called `title` from a template of the type of a project and
  /// answers its path, null for none; what is on screen stays.
  final Future<String?> Function(
    BuildContext context,
    Project project,
    ProjectTemplate template,
    String title,
  )
  make;

  /// The link to the note at a path, as short as the library lets it be.
  final Future<String> Function(String path) linkTo;

  /// Opens the note at a path.
  final void Function(String path) openNote;

  /// The tasks of the library, for the ones of a project (#1593); null with
  /// none to show.
  final NoteTasksHost? Function()? tasks;

  /// Asks what to make of the note at a path, and converts it (#1594).
  final Future<void> Function(BuildContext context, String path)? convert;

  /// Rewrites the note at [path], which need not be open, as a rename rewrites
  /// a link in it: [flushOpen] saves what the open notes have not, and the text
  /// it replaces goes in the note's history. False when it could not (#1618).
  Future<bool> edit(
    String path,
    NoteTextRewrite rewrite, {
    FlushOpenNotes? flushOpen,
  }) async {
    final ops = state.session.ops;
    if (ops == null) return false;
    try {
      final report = await ops.rewriteNotes(
        [path],
        rewrite,
        flushOpen: flushOpen,
      );
      if (report.changed > 0) state.session.notify();
      return report.failed.isEmpty;
    } on Object catch (error) {
      const AppLogger(name: 'projects').warning('"$path" not edited: $error');
      return false;
    }
  }

  /// Whether the sheets are open: one answer for them all, for as long as the
  /// library is open.
  final ValueNotifier<bool> open = ValueNotifier(true);

  /// Lets go of it.
  void dispose() => open.dispose();
}
