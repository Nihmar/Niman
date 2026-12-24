/// What the shell lends a note for its sheet (#1591): the projects, the notes a
/// link is picked from, and whether the sheets are open.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/projects_state.dart';

/// The sheets of a library's notes.
final class ProjectSheets {
  /// The sheets of the projects [state] knows.
  new({required this.state, required this.pickLink});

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

  /// Whether the sheets are open: one answer for them all, for as long as the
  /// library is open.
  final ValueNotifier<bool> open = ValueNotifier(true);

  /// Lets go of it.
  void dispose() => open.dispose();
}
