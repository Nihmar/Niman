/// What a project's type says of its kinds of note (#1603): what each is
/// called, and which of its dates is the day it happens.
///
/// The one thing the app asks of a type is whether it tells a story, which is
/// whether it has a Manuscript of scenes that happen on a day of their own.
library;

import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:path/path.dart' as p;

/// The property that says when a note happens, in a type that has one.
const String happensKey = 'when';

/// Whether the scenes [templates] make have a day they happen on: not those of
/// a thesis, whose drafts have only the day they are due.
bool scenesHappen(List<ProjectTemplate> templates) =>
    timelineFields(
      templates,
    )[sceneNoteType]?.any((field) => field.key.toLowerCase() == happensKey) ??
    false;

/// Whether what [templates] make tells a story: its scenes are told in an order
/// of their own, the Manuscript's, besides the one they happen in.
bool tellsStory(List<ProjectTemplate> templates) =>
    templates.any((template) => template.type == manuscriptNoteType) &&
    scenesHappen(templates);

/// What a note of each kind of [templates] is called: its template's name.
Map<String, String> kindNames(List<ProjectTemplate> templates) => {
  for (final template in templates)
    ?template.type: p.posix.basenameWithoutExtension(template.path),
};

/// What the notes of each kind of [project] are called together, in the order
/// of its bar: the folder they go in, or the kind where the folder has others.
Map<String, String> kindHeadings(
  Project project,
  List<ProjectTemplate> templates,
) {
  final names = kindNames(templates);
  final headings = {
    for (final section in projectSections(project, templates, scenes: true))
      for (final kind in section.kinds)
        kind: section.kinds.length == 1 ? section.name : names[kind]!,
  };
  return {...headings, ...names, ...headings};
}

/// The fields the kinds of [templates] show on a timeline, by kind.
Map<String, List<ProjectField>> timelineFields(
  List<ProjectTemplate> templates,
) => {
  for (final template in templates)
    ?template.type: [
      for (final field in template.declaration.fields)
        if (field.show.contains('timeline') &&
            (field.kind == ProjectFieldKind.storyDate ||
                field.kind == ProjectFieldKind.date))
          field,
    ],
};

/// The field that says when a note of each kind of [templates] happens: its
/// `when:`, or else its first date on the timeline.
///
/// Not the latter in a story, where a date called otherwise is another day of
/// the note, as the one a character is born is.
Map<String, ProjectField> happeningFields(List<ProjectTemplate> templates) {
  final story = tellsStory(templates);
  return {
    for (final MapEntry(:key, value: fields) in timelineFields(
      templates,
    ).entries)
      key:
          ?(fields
              .where((field) => field.key.toLowerCase() == happensKey)
              .firstOrNull ??
          (story ? null : fields.firstOrNull)),
  };
}
