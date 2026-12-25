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
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/note_tasks_host.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/views/view_reader.dart';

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
    this.saveOpen,
    this.onWritten,
  });

  /// The projects.
  final ProjectsState state;

  /// The answers to the `view` blocks of the library's notes (#1599).
  late final ViewReader views = ViewReader(state);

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

  /// Saves what the open notes have not.
  final FlushOpenNotes? saveOpen;

  /// Hears that notes were rewritten: one that is open has to read its file
  /// again, or its next save would write the old text over the change.
  final VoidCallback? onWritten;

  /// Rewrites the note at [path], which need not be open, as a rename rewrites
  /// a link in it: [flushOpen] saves what the open notes have not, and the text
  /// it replaces goes in the note's history. False when it could not (#1618).
  Future<bool> edit(
    String path,
    NoteTextRewrite rewrite, {
    FlushOpenNotes? flushOpen,
  }) => editAll([path], rewrite, flushOpen: flushOpen);

  /// Rewrites every note of [paths], as [edit] does one.
  Future<bool> editAll(
    List<String> paths,
    NoteTextRewrite rewrite, {
    FlushOpenNotes? flushOpen,
  }) async {
    final ops = state.session.ops;
    if (ops == null) return false;
    try {
      final report = await ops.rewriteNotes(
        paths,
        rewrite,
        flushOpen: flushOpen ?? saveOpen,
      );
      if (report.changed > 0) {
        onWritten?.call();
        state.session.notify();
      }
      return report.failed.isEmpty;
    } on Object catch (error) {
      const AppLogger(name: 'projects')
          .warning('"${paths.join('", "')}" not edited: $error');
      return false;
    }
  }

  /// Makes a calendar for [project], from its type's template where it has one,
  /// and opens it (#1595).
  Future<void> newCalendar(BuildContext context, Project project) async {
    final template = (await state.templatesOf(project))
        .where((template) => template.type == storyCalendarNoteType)
        .firstOrNull;
    if (!context.mounted) return;
    var name = await showNameDialog(
      context,
      title: AppStrings.storyNewCalendar,
      initial: AppStrings.featureNameCalendar,
    );
    if (name == null || !context.mounted) return;
    if (name.isEmpty) name = AppStrings.featureNameCalendar;
    try {
      final path = template != null
          ? await make(context, project, template, name)
          : (await state.session.ops?.createNote(
              parentPath: project.folder,
              name: name,
              content:
                  '---\ntype: $storyCalendarNoteType\nmonths:\nweek:\nera:\n'
                  '$calendarDayOneKey:\n---\n',
            ))?.path;
      if (path == null) return;
      state.session.notify();
      openNote(path);
    } on Object catch (error) {
      const AppLogger(name: 'projects').warning('calendar not made: $error');
    }
  }

  /// Whether the sheets are open: one answer for them all, for as long as the
  /// library is open.
  final ValueNotifier<bool> open = ValueNotifier(true);

  /// The path of the project note that shows its timeline in the place of its
  /// Overview (#1596); null when none does.
  final ValueNotifier<String?> timeline = ValueNotifier(null);

  /// Lets go of them.
  void dispose() {
    open.dispose();
    timeline.dispose();
  }
}
