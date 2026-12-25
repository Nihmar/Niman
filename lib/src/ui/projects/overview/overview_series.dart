/// The series in the Overview (#1602): the project this one is part of, to be
/// chosen, and the ones that are part of it, to be put in order.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_overview.dart';
import 'package:niman/src/projects/project_series.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/projects/overview/overview_parts.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/strings.dart';

/// What [project] is part of: a press opens it, the arrow chooses another.
/// Nothing in a library with no other project.
final class OverviewWhole extends StatelessWidget {
  /// The whole of [project], written through [sheets].
  const new({required this.project, required this.sheets, super.key});

  /// The project.
  final Project project;

  /// The projects, and the way to their notes.
  final ProjectSheets sheets;

  Future<void> _choose(BuildContext context, Project? whole) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final link = whole == null ? null : await sheets.linkTo(whole.notePath);
    final done = await sheets.edit(
      project.notePath,
      (_, text) => link == null
          ? removeFrontmatterKey(text, projectPartOfKey)
          : setFrontmatterKey(text, projectPartOfKey, yamlDoubleQuoted(link)),
    );
    if (!done) _failed(messenger);
  }

  @override
  Widget build(BuildContext context) {
    final state = sheets.state;
    final whole = state.series.of(project);
    final others = state.series.offeredTo(project, state.projects.all);
    // One that says it is part of nothing there can still be told otherwise.
    if (others.isEmpty && whole == null && !state.series.isMisplaced(project)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (whole != null)
          Flexible(
            child: InkWell(
              key: const Key('overview-whole'),
              onTap: () => sheets.openNote(whole.notePath),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '${AppStrings.projectPartOf}: ${whole.name}',
                  overflow: TextOverflow.ellipsis,
                  style: style?.copyWith(color: theme.colorScheme.primary),
                ),
              ),
            ),
          ),
        MenuChoiceButton<Project?>(
          key: const Key('overview-part-of'),
          value: whole,
          tooltip: AppStrings.projectPartOf,
          options: [
            (null, '—'),
            for (final other in others) (other, other.name),
          ],
          itemKey: (other) => Key('overview-part-of-${other?.folder ?? ''}'),
          onChanged: (other) {
            if (other != whole || state.series.isMisplaced(project)) {
              unawaited(_choose(context, other));
            }
          },
          child: whole != null
              ? const SizedBox.shrink()
              : Text(
                  '${AppStrings.projectPartOf}: —',
                  style: style?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
        ),
      ],
    );
  }
}

/// The projects that are part of it, each with its words, dragged into their
/// order.
final class OverviewProjects extends StatefulWidget {
  /// The parts of [overview], opened and written through [sheets].
  const new({required this.overview, required this.sheets, super.key});

  /// What was read.
  final ProjectOverview overview;

  /// The projects, and the way to their notes.
  final ProjectSheets sheets;

  @override
  State<OverviewProjects> createState() => _OverviewProjectsState();
}

final class _OverviewProjectsState extends State<OverviewProjects> {
  /// The parts as they were dragged, until they are read again.
  late List<({Project project, int words, int? goal})> _parts =
      widget.overview.parts;

  @override
  void didUpdateWidget(OverviewProjects old) {
    super.didUpdateWidget(old);
    if (!identical(old.overview, widget.overview)) {
      _parts = widget.overview.parts;
    }
  }

  Future<void> _move(int from, int to) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final parts = [..._parts];
    parts.insert(to, parts.removeAt(from));
    setState(() => _parts = parts);
    final links = [
      for (final part in parts)
        await widget.sheets.linkTo(part.project.notePath),
    ];
    final done = await widget.sheets.edit(
      widget.overview.project.notePath,
      (_, text) => setFrontmatterKey(
        text,
        projectPartsKey,
        frontmatterFieldYaml(FrontmatterFieldType.list, links),
      ),
    );
    if (done) return;
    _failed(messenger);
    if (mounted) setState(() => _parts = widget.overview.parts);
  }

  @override
  Widget build(BuildContext context) {
    final longest = _parts.fold(
      1,
      (most, part) => part.words > most ? part.words : most,
    );
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: _parts.length,
      onReorderItem: (from, to) => unawaited(_move(from, to)),
      itemBuilder: (context, at) {
        final (:project, :words, :goal) = _parts[at];
        return OverviewRow(
          key: Key('overview-part-${project.folder}'),
          leading: _parts.length < 2
              ? const Icon(Icons.account_tree_outlined, size: 20)
              : ReorderableDragStartListener(
                  index: at,
                  child: Icon(
                    Icons.drag_indicator,
                    key: Key('overview-part-drag-${project.folder}'),
                    size: 20,
                  ),
                ),
          name: project.name,
          about: goal == null ? null : AppStrings.projectWordsOf(words, goal),
          count: goal == null ? '$words' : '${words * 100 ~/ goal}%',
          beside: LinearProgressIndicator(
            value: goal == null ? words / longest : (words / goal).clamp(0, 1),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          onTap: () => widget.sheets.openNote(project.notePath),
        );
      },
    );
  }
}

void _failed(ScaffoldMessengerState? messenger) => messenger?.showSnackBar(
  SnackBar(persist: false, content: Text(AppStrings.timelineChanged)),
);
