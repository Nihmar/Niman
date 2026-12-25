/// The standard Overview of a project written out as blocks (#1600).
library;

import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart' show manuscriptNoteType;
import 'package:niman/src/ui/strings.dart';

/// Whether the project note [text] says what its Overview shows: it has a
/// `view` block of its own.
bool hasOwnOverview(String text) =>
    text.contains('view') &&
    ExportSources.fenceSources(text).any((source) => source.startsWith('view'));

/// [text], the note of the project [overview] was read of, with the parts of
/// its Overview after it, a block for each. Those for the kinds of note its
/// type — [templates] — has, whether or not there are any yet; the tasks where
/// the library has them.
String withOverviewBlocks(
  String text,
  ProjectOverview overview,
  List<ProjectTemplate> templates, {
  required bool tasks,
}) {
  final kinds = {for (final template in templates) template.type};
  String view(String body) => '```view\n$body\n```';
  final scenes = kinds.contains(sceneNoteType) || overview.last != null;
  final characters =
      kinds.contains(characterNoteType) || overview.characters.isNotEmpty;
  final blocks = [
    view('show: progress'),
    if (overview.parts.isNotEmpty) view('show: projects'),
    if (scenes) ...[
      '## ${AppStrings.overviewLast}',
      view(
        'find: type:$sceneNoteType\nshow: cards\n'
        'fields: title, chapter, text\nsort: -modified\nlimit: 1',
      ),
    ],
    if (kinds.contains(manuscriptNoteType) || overview.manuscript != null)
      view('show: chapters'),
    if (tasks) '```todo\n```',
    if (overview.status case final status?)
      view('find: type:$sceneNoteType\nshow: counts\ngroup: ${status.key}'),
    if (characters)
      view(
        'find: type:$characterNoteType\nfields: title, scenes\n'
        'sort: -scenes\nlimit: 8',
      ),
    view('show: checks'),
  ];
  return '${text.trimRight()}\n\n${blocks.join('\n\n')}\n';
}
