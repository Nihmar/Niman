/// What the shell lends a note for its sheet (#1591): the projects, the notes a
/// link is picked from, and whether the sheets are open.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';

/// The sheets of a library's notes.
final class ProjectSheets {
  /// The sheets of the projects [state] knows.
  new({
    required this.state,
    required this.pickLink,
    required this.make,
    required this.linkTo,
    required this.openNote,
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

  /// Whether the sheets are open: one answer for them all, for as long as the
  /// library is open.
  final ValueNotifier<bool> open = ValueNotifier(true);

  /// Lets go of it.
  void dispose() => open.dispose();
}
