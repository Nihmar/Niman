/// The standard Overview of a project written out as panels (#1600), and the
/// others there are to add to one.
library;

import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/overview_panels.dart';
import 'package:niman/src/projects/project_kinds.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart' show manuscriptNoteType;
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/views/view_choices.dart' show projectOwnKinds;

/// Whether the project note [text] says what its Overview shows: it has a
/// `view` block of its own.
bool hasOwnOverview(String text) =>
    text.contains('view') &&
    ExportSources.fenceSources(text).any((source) => source.startsWith('view'));

/// A panel ready to be put in an Overview, and what it is called.
typedef ReadyPanel = ({String name, OverviewPanel panel});

ReadyPanel _view(String name, String source, {String title = ''}) =>
    (name: name, panel: OverviewPanel.view(source, title: title));

/// The parts of the standard Overview of a type that has [templates], a panel
/// for each: those for the kinds of note it has, whether or not there are any
/// yet, and those [overview], when it is of a project, has something in. The
/// tasks where the library has them.
List<ReadyPanel> standardPanels(
  List<ProjectTemplate> templates, {
  required bool tasks,
  ProjectOverview? overview,
}) {
  final kinds = {for (final template in templates) template.type};
  final status = overview?.status ?? sceneStatusOf(templates);
  return [
    _view(AppStrings.courseProgress, 'show: progress'),
    if (overview != null && overview.parts.isNotEmpty)
      _view(AppStrings.featureNameProjects, 'show: projects'),
    if (kinds.contains(sceneNoteType) || overview?.last != null)
      _view(
        AppStrings.overviewLast,
        'find: type:$sceneNoteType\nshow: cards\n'
        'fields: title, chapter, text\nsort: -modified\nlimit: 1\nwidth: half',
        title: AppStrings.overviewLast,
      ),
    if (status != null)
      _view(
        '${AppStrings.novelScenes} · ${status.label}',
        'find: type:$sceneNoteType\nshow: counts\ngroup: ${status.key}\n'
            'width: half',
      ),
    if (kinds.contains(manuscriptNoteType) || overview?.manuscript != null)
      _view(AppStrings.shelfSortChapters, 'show: chapters\nwidth: half'),
    if (kinds.contains(characterNoteType) ||
        (overview?.characters.isNotEmpty ?? false))
      _view(
        AppStrings.novelCharacters,
        'find: type:$characterNoteType\nfields: title, scenes\n'
        'sort: -scenes\nlimit: 8\nwidth: half',
      ),
    _view(AppStrings.overviewChecks, 'show: checks\nwidth: half'),
    if (tasks)
      (
        name: AppStrings.todoBlockTitle,
        panel: OverviewPanel.of('```todo\n```'),
      ),
  ];
}

/// The panel that lists the notes of `type:` [type], called [name] together.
ReadyPanel kindPanel(String type, String name) =>
    _view(name, 'find: type:$type\nlimit: 8\nwidth: half', title: name);

/// A panel for each kind of note [templates] give [project].
List<ReadyPanel> kindPanels(Project project, List<ProjectTemplate> templates) =>
    [
      for (final MapEntry(key: type, value: name) in kindHeadings(
        project,
        templates,
      ).entries)
        if (!projectOwnKinds.contains(type)) kindPanel(type, name),
    ];

/// The note [text] with [panels] after what it has.
String withPanels(String text, Iterable<OverviewPanel> panels) {
  final own = OverviewPanels.of(text);
  return own.withPanels([...own.panels, ...panels]);
}

/// The note [text] as its Overview is changed: with panels of its own, those it
/// has or, for a standard one, the parts of [standard].
String withOwnOverview(String text, List<ReadyPanel> standard) =>
    hasOwnOverview(text)
    ? text
    : withPanels(text, [for (final it in standard) it.panel]);
