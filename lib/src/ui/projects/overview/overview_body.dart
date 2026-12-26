/// What a project note opens on (#1593): its Overview. The words against the
/// goal, the scene to go on from, the chapters, the scenes by status, the
/// characters, the tasks and what is left to sort out, under the note's own
/// text.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/overview_blocks.dart';
import 'package:niman/src/projects/project_kinds.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/projects/overview/overview_editor.dart';
import 'package:niman/src/ui/projects/overview/overview_parts.dart';
import 'package:niman/src/ui/projects/overview/overview_series.dart';
import 'package:niman/src/ui/projects/overview/overview_text.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/todo_block_view.dart';
import 'package:niman/src/views/view_choices.dart' show projectOwnKinds;

/// The Overview of the project whose note [host] holds.
final class ProjectOverviewBody extends StatefulWidget {
  /// Shows it over the note's [text].
  const new({required this.text, required this.host, super.key});

  /// The full note text.
  final String text;

  /// The note's window.
  final NoteKindHost host;

  @override
  State<ProjectOverviewBody> createState() => _ProjectOverviewBodyState();
}

final class _ProjectOverviewBodyState extends State<ProjectOverviewBody> {
  ProjectOverview? _overview;
  int _asked = 0;

  /// Whether the note says itself what is here (#1600).
  late bool _own = hasOwnOverview(widget.text);

  /// What the panels are changed among while they are; null when they are not.
  ({List<ReadyPanel> standard, List<ReadyPanel> kinds})? _changing;

  ProjectSheets? get _sheets => widget.host.projects;

  ProjectsState? get _state => _sheets?.state;

  String? get _path =>
      pathInLibrary(widget.host.libraryRoot, widget.host.notePath);

  @override
  void initState() {
    super.initState();
    _state?.addListener(_follow);
    _follow();
  }

  @override
  void dispose() {
    _state?.removeListener(_follow);
    super.dispose();
  }

  void _follow() => unawaited(_read());

  @override
  void didUpdateWidget(ProjectOverviewBody old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _own = hasOwnOverview(widget.text);
  }

  Future<void> _read() async {
    final state = _state;
    final path = _path;
    if (state == null || path == null) return;
    final asked = ++_asked;
    final project = state.projects.of(path);
    // A second project note of a folder, or a template, is no project's.
    final read = project == null || project.notePath != path
        ? null
        : await readProjectOverview(state, project);
    if (!mounted || asked != _asked) return;
    setState(() => _overview = read);
  }

  /// Shows the panels to be changed. The note is written when one is.
  Future<void> _customise(ProjectOverview overview) async {
    final templates = await _state!.templatesOf(overview.project);
    if (!mounted) return;
    final headings = kindHeadings(overview.project, templates);
    setState(
      () => _changing = (
        standard: standardPanels(
          templates,
          overview: overview,
          tasks: widget.host.projects?.tasks?.call() != null,
        ),
        kinds: [
          for (final MapEntry(key: type, value: name) in headings.entries)
            if (!projectOwnKinds.contains(type)) kindPanel(type, name),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 680;
      final overview = _overview;
      final (first, second) = overview == null || _own
          ? (const <Widget>[], const <Widget>[])
          : _parts(overview);
      const gap = SizedBox(width: 16, height: 16);
      Widget column(List<Widget> parts) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (at, part) in parts.indexed) ...[if (at > 0) gap, part],
        ],
      );
      return SingleChildScrollView(
        key: const Key('project-overview'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(context, overview, wide: wide),
            if (_changing case (:final standard, :final kinds))
              OverviewEditor(
                text: widget.text,
                standard: standard,
                kinds: kinds,
                sheets: _sheets!,
                notePath: overview?.project.notePath,
                onChanged: widget.host.applyEdit,
                onDone: () => setState(() => _changing = null),
              )
            else
              OverviewText(text: widget.text, host: widget.host, wide: wide),
            if (!_own) gap,
            if (_changing != null)
              const SizedBox.shrink()
            else if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: column(first)),
                  gap,
                  Expanded(flex: 2, child: column(second)),
                ],
              )
            else
              column([...first, ...second]),
            if (overview != null && _changing == null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextButton.icon(
                    key: const Key('overview-customise'),
                    icon: const Icon(Icons.dashboard_customize_outlined),
                    label: Text(AppStrings.overviewCustomise),
                    onPressed: () => unawaited(_customise(overview)),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _head(
    BuildContext context,
    ProjectOverview? overview, {
    required bool wide,
  }) {
    final theme = Theme.of(context);
    final path = _path;
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overview?.project.type case final type?)
          Text(
            type,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (overview != null)
          OverviewWhole(project: overview.project, sheets: _sheets!),
        Text(
          overview?.note?.name ??
              (path == null ? '' : Project(notePath: path).name),
          key: const Key('overview-title'),
          style: theme.textTheme.headlineMedium,
        ),
      ],
    );
    if (overview == null || _own || _changing != null) return name;
    final progress = OverviewProgress(overview: overview);
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(flex: 3, child: name),
              const SizedBox(width: 24),
              Expanded(flex: 2, child: progress),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [name, const SizedBox(height: 12), progress],
          );
  }

  /// The parts that have something to say, in their two columns.
  (List<Widget>, List<Widget>) _parts(ProjectOverview overview) {
    final open = widget.host.projects!.openNote;
    final tasks = widget.host.projects!.tasks?.call();
    final manuscript = overview.manuscript;
    return (
      [
        if (overview.parts.isNotEmpty)
          OverviewCard(
            title: AppStrings.featureNameProjects,
            child: OverviewProjects(overview: overview, sheets: _sheets!),
          ),
        if (overview.last != null)
          OverviewCard(
            title: AppStrings.overviewLast,
            child: OverviewLast(overview: overview, onOpen: open),
          ),
        if (overview.chapters.isNotEmpty)
          OverviewCard(
            title: AppStrings.shelfSortChapters,
            child: OverviewChapters(
              overview: overview,
              onOpen: manuscript == null ? null : () => open(manuscript),
            ),
          ),
        // The tasks that link the project note: a `todo` block of its own.
        if (tasks != null)
          TodoBlockView(
            host: tasks,
            notePath: overview.project.notePath,
            source: '',
          ),
      ],
      [
        if (overview.statuses.any((status) => status.count > 0))
          OverviewCard(
            title: '${overview.scenesName} · ${overview.status!.label}',
            child: OverviewStatuses(overview: overview),
          ),
        if (overview.characters.isNotEmpty)
          OverviewCard(
            title: AppStrings.novelCharacters,
            child: OverviewCharacters(overview: overview, onOpen: open),
          ),
        if (overview.checks.isNotEmpty)
          OverviewCard(
            title: AppStrings.overviewChecks,
            child: OverviewChecks(overview: overview, onOpen: open),
          ),
      ],
    );
  }
}
