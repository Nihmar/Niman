/// The project's bar (#1590): above a note of a project, the way to the
/// project's own note, to its manuscript, and to each kind of note it has.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_kinds.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';

/// The bar over the file at a path; nothing outside a project.
final class ProjectBar extends StatefulWidget {
  /// The bar over the file at the library-relative [path].
  const new({
    required this.state,
    required this.path,
    required this.onOpen,
    required this.onSection,
    this.onWhiteboards,
    this.timeline,
    this.onTimeline,
    super.key,
  });

  /// The library's projects.
  final ProjectsState state;

  /// The file it stands over.
  final String path;

  /// Opens a note of the project.
  final ValueChanged<String> onOpen;

  /// Offers the notes of a part of the project.
  final void Function(Project project, ProjectSection section) onSection;

  /// Offers the whiteboards of the project (#1617); null with the feature off.
  final ValueChanged<Project>? onWhiteboards;

  /// The path of the project note that shows its timeline (#1596).
  final ValueNotifier<String?>? timeline;

  /// Shows the timeline of the project.
  final ValueChanged<Project>? onTimeline;

  @override
  State<ProjectBar> createState() => _ProjectBarState();
}

final class _ProjectBarState extends State<ProjectBar> {
  Project? _project;
  List<TypedNote> _notes = const [];
  List<ProjectSection> _sections = const [];
  bool _dated = false;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_follow);
    widget.timeline?.addListener(_turned);
    _follow();
  }

  void _turned() => setState(() {});

  @override
  void didUpdateWidget(ProjectBar old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      old.state.removeListener(_follow);
      widget.state.addListener(_follow);
    }
    if (old.timeline != widget.timeline) {
      old.timeline?.removeListener(_turned);
      widget.timeline?.addListener(_turned);
    }
    if (old.state != widget.state || old.path != widget.path) _follow();
  }

  @override
  void dispose() {
    widget.state.removeListener(_follow);
    widget.timeline?.removeListener(_turned);
    super.dispose();
  }

  void _follow() => unawaited(_read());

  Future<void> _read() async {
    final state = widget.state;
    final project = state.projects.of(widget.path);
    final notes = project == null
        ? const <TypedNote>[]
        : await state.notesOf(project);
    final sections = project == null
        ? const <ProjectSection>[]
        : projectSections(project, await state.templatesOf(project));
    final dated =
        project != null &&
        timelineFields([
          for (final it in state.series.withParts(project))
            ...await state.templatesOf(it),
        ]).values.any((fields) => fields.isNotEmpty);
    // Another file, or a newer read, came in the meantime.
    if (!mounted || state.projects.of(widget.path) != project) return;
    if (project == null && _project == null) return;
    setState(() {
      _project = project;
      _notes = notes;
      _sections = sections;
      _dated = dated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final project = _project;
    if (project == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final type = _notes
        .where((note) => note.path == widget.path)
        .firstOrNull
        ?.type;
    final timeline = widget.timeline?.value == project.notePath;
    final manuscript = _notes
        .where((note) => note.type == manuscriptNoteType)
        .firstOrNull;
    return DecoratedBox(
      key: const Key('project-bar'),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: SizedBox(
        height: thumbDense(theme) ? 48 : 36,
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              _entry(
                'overview',
                project.notePath,
                projectNoteType,
                AppStrings.slidesOverview,
                tooltip: project.name,
                selected: widget.path == project.notePath && !timeline,
                onTap: () {
                  widget.timeline?.value = null;
                  widget.onOpen(project.notePath);
                },
              ),
              if (manuscript != null)
                _entry(
                  'manuscript',
                  manuscript.path,
                  manuscriptNoteType,
                  AppStrings.novelManuscript,
                  selected: widget.path == manuscript.path,
                  onTap: () => widget.onOpen(manuscript.path),
                ),
              if (_dated && widget.onTimeline != null)
                _entry(
                  'timeline',
                  project.notePath,
                  'timeline',
                  AppStrings.timelineTitle,
                  selected: widget.path == project.notePath && timeline,
                  onTap: () => widget.onTimeline!(project),
                ),
              for (final section in _sections)
                _entry(
                  section.folder,
                  section.folder,
                  section.kinds.first,
                  section.name,
                  selected: section.kinds.contains(type),
                  onTap: () => widget.onSection(project, section),
                ),
              if (widget.onWhiteboards case final open?)
                _entry(
                  'whiteboards',
                  'x.canvas',
                  '',
                  AppStrings.featureNameWhiteboards,
                  selected: isWhiteboardPath(widget.path),
                  onTap: () => open(project),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _entry(
    String name,
    String path,
    String type,
    String label, {
    required bool selected,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final button = TextButton.icon(
      key: Key('project-bar-$name'),
      style: TextButton.styleFrom(
        foregroundColor: selected ? scheme.primary : scheme.onSurfaceVariant,
        visualDensity: VisualDensity.compact,
      ),
      icon: Icon(projectNoteIcon(type, path), size: 18),
      label: Text(label),
      onPressed: onTap,
    );
    return Semantics(
      selected: selected,
      child: tooltip == null
          ? button
          : Tooltip(message: tooltip, child: button),
    );
  }
}
