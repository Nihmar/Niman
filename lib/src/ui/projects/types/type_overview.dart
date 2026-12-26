import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/overview_blocks.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/projects/overview/overview_editor.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';

/// The projects of the library of [sheets] that are of [type].
List<Project> projectsOfType(ProjectSheets sheets, String type) => [
  for (final project in sheets.state.projects.all)
    if (project.type?.toLowerCase() == type.toLowerCase()) project,
];

/// Puts [panel] in the Overview the new projects of [type] start with, when
/// [overview], and at the end of that of each project there is, when
/// [projects]. False when something could not be written.
Future<bool> addPanelToType(
  ProjectSheets sheets,
  String type,
  ReadyPanel panel, {
  required bool overview,
  required bool projects,
}) async {
  final templates = await projectTemplates(sheets.state.session, type);
  final tasks = sheets.tasks?.call() != null;
  // What each shows now: the standard one is written out before the panel.
  final standard = {
    if (overview)
      for (final template in templates)
        if (template.type == projectNoteType)
          template.path: standardPanels(templates, tasks: tasks),
    if (projects)
      for (final project in projectsOfType(sheets, type))
        project.notePath: standardPanels(
          templates,
          tasks: tasks,
          overview: await readProjectOverview(sheets.state, project),
        ),
  };
  return await sheets.editAll(
    standard.keys.toList(),
    (path, text) =>
        withPanels(withOwnOverview(text, standard[path]!), [panel.panel]),
  );
}

/// The Overview the projects of a type start with, changed in the template of
/// their note (#1601), and shown with the notes of one there is.
final class TypeOverview extends StatefulWidget {
  /// Changes [template], the one of the project note of [type], which has
  /// [templates].
  const new({
    required this.sheets,
    required this.type,
    required this.templates,
    required this.template,
    required this.onWritten,
    super.key,
  });

  /// The library.
  final ProjectSheets sheets;

  /// The type.
  final String type;

  /// Its templates.
  final List<ProjectTemplate> templates;

  /// The one of the project note.
  final ProjectTemplate template;

  /// Hears that it was written.
  final VoidCallback onWritten;

  @override
  State<TypeOverview> createState() => _TypeOverviewState();
}

final class _TypeOverviewState extends State<TypeOverview> {
  /// The text on screen, and the one the file has.
  late String _text;
  late String _saved;

  /// The writes, one after another.
  Future<void> _writing = Future.value();

  /// The project the panels are shown for; the first, until one is chosen.
  Project? _shown;

  @override
  void initState() {
    super.initState();
    _text = _saved = widget.template.text;
  }

  void _change(String text) {
    setState(() => _text = text);
    _writing = _writing.then((_) => _write(text));
  }

  Future<void> _write(String text) async {
    await ensureProjectType(widget.sheets.state.session, widget.type);
    var there = _saved;
    final done = await widget.sheets.edit(widget.template.path, (_, now) {
      there = now;
      return now == _saved ? text : null;
    });
    if (done && there == _saved) {
      _saved = text;
    } else if (mounted) {
      // Changed elsewhere: what is there is what is changed from now on.
      setState(() => _text = _saved = there);
    }
    if (mounted) widget.onWritten();
  }

  @override
  Widget build(BuildContext context) {
    final projects = projectsOfType(widget.sheets, widget.type);
    final shown = projects.contains(_shown) ? _shown : projects.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: MenuChoiceButton<Project>(
                key: const Key('type-overview-project'),
                value: shown,
                decoration: InputDecoration(
                  labelText: AppStrings.typeOverviewNotesOf,
                ),
                options: [for (final it in projects) (it, it.name)],
                itemKey: (it) => Key('type-overview-project-${it.notePath}'),
                onChanged: (it) => setState(() => _shown = it),
              ),
            ),
          ),
        OverviewEditor(
          text: _text,
          standard: standardPanels(
            widget.templates,
            tasks: widget.sheets.tasks?.call() != null,
          ),
          kinds: kindPanels(
            shown ?? Project(notePath: '', type: widget.type),
            widget.templates,
          ),
          sheets: widget.sheets,
          notePath: shown?.notePath,
          templates: widget.templates,
          onChanged: _change,
        ),
      ],
    );
  }
}
