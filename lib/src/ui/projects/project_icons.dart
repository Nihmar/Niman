import 'package:flutter/material.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/file_icon.dart';

/// The outline icon of a note of [type] in a project; [path] chooses for a
/// kind the app does not know.
IconData projectNoteIcon(String? type, String path) => switch (type) {
  projectNoteType => Icons.dashboard_outlined,
  manuscriptNoteType => Icons.menu_book_outlined,
  sceneNoteType => Icons.theaters_outlined,
  'character' => Icons.person_outline,
  'place' => Icons.place_outlined,
  'event' => Icons.flag_outlined,
  _ => fileIconFor(path),
};
