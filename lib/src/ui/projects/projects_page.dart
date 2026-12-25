/// The Projects place on a phone (#1590): the projects, one inside another
/// under it, each with its type and how much of it is written.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/projects/projects_empty.dart';
import 'package:niman/src/ui/strings.dart';

/// The page.
final class ProjectsPage extends StatelessWidget {
  /// Lists the projects of [state].
  const new({
    required this.state,
    required this.onOpen,
    required this.onNew,
    required this.onTypes,
    super.key,
  });

  /// The library's projects.
  final ProjectsState state;

  /// Opens a project's note.
  final ValueChanged<String> onOpen;

  /// Makes a project.
  final VoidCallback onNew;

  /// Shows the project types.
  final VoidCallback onTypes;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      if (!state.loaded) {
        return const Center(child: CircularProgressIndicator());
      }
      final projects = state.projects;
      if (projects.isEmpty) {
        return ProjectsEmpty(onNew: onNew, onTypes: onTypes);
      }
      final rows = projects.nested;
      return ListView.builder(
        key: const Key('projects-page'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: rows.length + 2,
        itemBuilder: (context, index) {
          if (index == rows.length) {
            return ListTile(
              key: const Key('projects-new'),
              leading: const Icon(Icons.add),
              title: Text(AppStrings.newProjectTitle),
              onTap: onNew,
            );
          }
          if (index > rows.length) {
            return ListTile(
              key: const Key('projects-types'),
              leading: const Icon(Icons.tune),
              title: Text(AppStrings.projectTypesTitle),
              onTap: onTypes,
            );
          }
          final (:project, :depth) = rows[index];
          return Padding(
            key: ValueKey(project.notePath),
            padding: EdgeInsetsDirectional.only(start: depth * 20),
            child: _ProjectRow(state: state, project: project, onOpen: onOpen),
          );
        },
      );
    },
  );
}

/// One project: its name, its type, its words against its goal.
final class _ProjectRow extends StatefulWidget {
  const new({required this.state, required this.project, required this.onOpen});

  final ProjectsState state;
  final Project project;
  final ValueChanged<String> onOpen;

  @override
  State<_ProjectRow> createState() => _ProjectRowState();
}

final class _ProjectRowState extends State<_ProjectRow> {
  int _words = 0;
  int? _goal;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_follow);
    _follow();
  }

  @override
  void dispose() {
    widget.state.removeListener(_follow);
    super.dispose();
  }

  void _follow() => unawaited(_count());

  Future<void> _count() async {
    final notes = await widget.state.notesOf(widget.project);
    final words = await projectWordsOf(widget.state, widget.project, notes);
    if (!mounted) return;
    setState(() {
      _words = words;
      for (final note in notes) {
        if (note.path == widget.project.notePath) {
          _goal = int.tryParse(note.first('goal') ?? '');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final goal = _goal ?? 0;
    final about = [
      ?widget.project.type,
      if (goal > 0)
        AppStrings.projectWordsOf(_words, goal)
      else if (_words > 0)
        AppStrings.wordCount(_words),
    ].join(' · ');
    return ListTile(
      key: Key('project-${widget.project.folder}'),
      leading: const Icon(Icons.account_tree_outlined),
      title: Text(
        widget.project.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: about.isEmpty && goal <= 0
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(about),
                if (goal > 0) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: (_words / goal).clamp(0, 1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ],
              ],
            ),
      onTap: () => widget.onOpen(widget.project.notePath),
    );
  }
}
