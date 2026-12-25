/// The parts of a project its bar leads to, from the templates of its type
/// (#1590).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/templates/directives.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:path/path.dart' as p;

/// The `type:` of a scene: the Manuscript is where a project shows its own.
const String sceneNoteType = 'scene';

/// One part: the notes of some kinds, under the name of the folder their
/// templates file them in.
@immutable
final class ProjectSection {
  /// Creates the part.
  const new({required this.folder, required this.templates});

  /// The library-relative folder new notes of it go in.
  final String folder;

  /// What makes a note of it, a kind each.
  final List<ProjectTemplate> templates;

  /// What it is called: its folder's name.
  String get name => p.posix.basename(folder);

  /// The kinds of note it holds, wherever in the project they are.
  Set<String> get kinds => {for (final template in templates) ?template.type};
}

/// The parts of [project] made from [templates], its type's, in their order;
/// with [scenes], the scenes' too, before the others.
List<ProjectSection> projectSections(
  Project project,
  List<ProjectTemplate> templates, {
  bool scenes = false,
}) {
  final context = TemplateContext(
    project: project.folder,
    folder: project.folder,
  );
  final folders = <String, List<ProjectTemplate>>{};
  for (final template in [
    // A calendar is not what its folder is for: it leaves it where it was.
    ...templates.where((it) => it.type != storyCalendarNoteType),
    ...templates.where((it) => it.type == storyCalendarNoteType),
  ]) {
    if (template.type == null) continue;
    if (!scenes && template.type == sceneNoteType) continue;
    final folder = readTemplateDirectives(
      template.text,
      context: context,
    ).folder;
    if (folder == null || !isUnder(project.folder, folder)) continue;
    (folders[folder] ??= []).add(template);
  }
  final sections = [
    for (final MapEntry(:key, :value) in folders.entries)
      ProjectSection(folder: key, templates: value),
  ];
  return [
    for (final first in [true, false])
      for (final section in sections)
        if (section.kinds.contains(sceneNoteType) == first) section,
  ];
}
