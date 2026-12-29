/// The Projects place on a wide window (#1590): the left column with the
/// projects, and what is in each, one step in.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/column_header.dart';
import 'package:niman/src/ui/column_row.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/projects/projects_empty.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/visible_tree.dart';

/// The column.
final class ProjectsColumn extends StatefulWidget {
  /// The projects of [state] under a header [headerHeight] tall.
  const new({
    required this.state,
    required this.headerHeight,
    required this.shown,
    required this.shownPath,
    required this.onOpen,
    required this.onNew,
    required this.onTypes,
    super.key,
  });

  /// The library's projects.
  final ProjectsState state;

  /// The header's height.
  final double headerHeight;

  /// Told when the note on screen changes.
  final Listenable shown;

  /// The note on screen, library-relative, or null.
  final String? Function() shownPath;

  /// Opens a file of a project.
  final ValueChanged<String> onOpen;

  /// Makes a project.
  final VoidCallback onNew;

  /// Shows the project types.
  final VoidCallback onTypes;

  @override
  State<ProjectsColumn> createState() => _ProjectsColumnState();
}

/// A row: a project, or a folder or a file in one.
typedef _Row = ({String path, bool isDir, Project? project, int depth});

final class _ProjectsColumnState extends State<ProjectsColumn> {
  /// The folders open, by path.
  final Set<String> _open = {};

  /// What the open folders hold, by path.
  Map<String, List<Note>> _children = const {};

  /// The kind and the name of the projects' notes, by path.
  Map<String, ({String type, String name})> _notes = const {};

  /// The read last asked for.
  int _asked = 0;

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

  void _follow() => unawaited(_read());

  /// Reads what the open folders hold.
  Future<void> _read() async {
    final asked = ++_asked;
    final state = widget.state;
    final tree = state.session.tree;
    final rows = await tree.byPaths(_open.where((path) => path.isNotEmpty));
    final children = <String, List<Note>>{
      if (_open.contains('')) '': await tree.children(VisibleTree.rootId),
      for (final row in rows.values) row.path: await tree.children(row.id),
    };
    final notes = <String, ({String type, String name})>{};
    for (final project in state.projects.all) {
      if (!_open.contains(project.folder)) continue;
      for (final note in await state.notesOf(project)) {
        notes[note.path] = (type: note.type, name: note.name);
      }
    }
    if (!mounted || asked != _asked) return;
    setState(() {
      _children = children;
      _notes = notes;
    });
  }

  void _toggle(String folder) {
    setState(() => _open.remove(folder) || _open.add(folder));
    _follow();
  }

  List<_Row> _rows() {
    final projects = widget.state.projects;
    final rows = <_Row>[];
    void inside(String folder, int depth) {
      if (!_open.contains(folder)) return;
      final children = _children[folder] ?? const <Note>[];
      // The manuscript first, the files, the folders: as a project is read.
      int rank(Note note) => note.isDir
          ? 2
          : _notes[note.path]?.type == manuscriptNoteType
          ? 0
          : 1;
      for (var wanted = 0; wanted < 3; wanted++) {
        for (final note in children) {
          if (rank(note) != wanted) continue;
          final project = projects.of(note.path);
          final own = note.isDir && project?.folder == note.path;
          // A project's own note is its row; another one is a note like any.
          if (project?.notePath == note.path) continue;
          rows.add((
            path: note.path,
            isDir: note.isDir,
            project: own ? project : null,
            depth: depth,
          ));
          if (note.isDir) inside(note.path, depth + 1);
        }
      }
    }

    for (final (:project, :depth) in projects.nested) {
      // One inside another is a row of the other's, where its folder is.
      if (depth > 0) continue;
      rows.add((path: project.folder, isDir: true, project: project, depth: 0));
      inside(project.folder, 1);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ColumnHeader(
        name: 'projects',
        title: AppStrings.featureNameProjects,
        height: widget.headerHeight,
        tools: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: const Key('projects-types'),
              tooltip: AppStrings.projectTypesTitle,
              iconSize: 20,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.tune),
              onPressed: widget.onTypes,
            ),
            IconButton(
              key: const Key('projects-new'),
              tooltip: AppStrings.newProjectTitle,
              iconSize: 20,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add),
              onPressed: widget.onNew,
            ),
          ],
        ),
      ),
      const Divider(height: 1),
      Expanded(
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.state, widget.shown]),
          builder: (context, _) => _list(context),
        ),
      ),
    ],
  );

  Widget _list(BuildContext context) {
    if (!widget.state.loaded) return const SizedBox.shrink();
    if (widget.state.projects.isEmpty) {
      return ProjectsEmpty(onNew: widget.onNew);
    }
    final rows = _rows();
    final shown = widget.shownPath();
    final height = thumbDense(Theme.of(context)) ? 48.0 : 30.0;
    return ListView.builder(
      key: const Key('projects-column'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemExtent: height,
      itemCount: rows.length,
      itemBuilder: (context, index) => _tile(rows[index], shown, height),
    );
  }

  Widget _tile(_Row row, String? shown, double height) {
    final open = _open.contains(row.path);
    final note = _notes[row.path];
    final project = row.project;
    final file = row.path.substring(row.path.lastIndexOf('/') + 1);
    return ColumnRow(
      key: Key('project-row-${row.path}'),
      icon: project != null
          ? Icons.account_tree_outlined
          : row.isDir
          ? (open ? Icons.folder_open_outlined : Icons.folder_outlined)
          : projectNoteIcon(note?.type, row.path),
      label:
          project?.name ??
          note?.name ??
          (file.toLowerCase().endsWith('.md')
              ? file.substring(0, file.length - 3)
              : file),
      count: null,
      height: height,
      inset: row.depth * 14.0,
      selected:
          shown != null &&
          shown == (project == null ? row.path : project.notePath),
      onPressed: () {
        if (project != null) {
          if (!open) _toggle(row.path);
          widget.onOpen(project.notePath);
        } else if (row.isDir) {
          _toggle(row.path);
        } else {
          widget.onOpen(row.path);
        }
      },
      trailing: project == null
          ? null
          : IconButton(
              key: Key('project-fold-${row.path}'),
              iconSize: 18,
              padding: EdgeInsets.zero,
              tooltip: open
                  ? MaterialLocalizations.of(context).expandedIconTapHint
                  : MaterialLocalizations.of(context).collapsedIconTapHint,
              icon: Icon(open ? Icons.expand_more : Icons.chevron_right),
              onPressed: () => _toggle(row.path),
            ),
    );
  }
}
