import 'package:flutter/material.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/ui/file_icon.dart';

/// The outline icon of a note of [type] in a project; [path] chooses for a
/// kind the app does not know. A `scene` is what a Manuscript puts in order, the
/// draft of a thesis as well: a sheet and a pen.
IconData projectNoteIcon(String? type, String path) => switch (type) {
  projectNoteType => Icons.dashboard_outlined,
  manuscriptNoteType => Icons.menu_book_outlined,
  sceneNoteType => Icons.history_edu_outlined,
  'character' => Icons.person_outline,
  'place' => Icons.place_outlined,
  'event' => Icons.flag_outlined,
  'timeline' => Icons.timeline,
  storyCalendarNoteType => Icons.calendar_month_outlined,
  _ => fileIconFor(path),
};
