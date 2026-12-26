/// The New project form (#1590): the type, the name, the folder, and what will
/// be created, said before it is.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/new_project.dart';
import 'package:niman/src/ui/library_folder_tile.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/projects/project_type_card.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// What the form answers: the project to make, and its type.
typedef NewProjectAnswer = ({NewProjectPlan plan, String? type});

/// Asks for a new project of [session]'s library, in [parent] to begin with;
/// or, given a [folder] that is there already, which type it becomes a project
/// of. It can be part of one of [projects], which [linkTo] links. Null when it
/// is dismissed.
Future<NewProjectAnswer?> showNewProjectDialog(
  BuildContext context, {
  required LibrarySession session,
  required List<Project> projects,
  required Future<String> Function(String path) linkTo,
  String parent = '',
  String? folder,
}) async {
  final types = await projectTypeNames(session);
  if (!context.mounted) return null;
  return await showDialog<NewProjectAnswer>(
    context: context,
    builder: (context) => NewProjectDialog(
      session: session,
      types: types,
      parent: folder == null ? parent : parentOf(folder),
      folder: folder,
      projects: projects,
      linkTo: linkTo,
    ),
  );
}

/// The form.
final class NewProjectDialog extends StatefulWidget {
  /// Offers [types]; the project goes in [parent], or [folder] becomes one.
  const new({
    required this.session,
    required this.types,
    required this.parent,
    required this.projects,
    required this.linkTo,
    this.folder,
    super.key,
  });

  /// The open library.
  final LibrarySession session;

  /// The names of the types, the app's own first.
  final List<String> types;

  /// The folder the project's own folder is made in.
  final String parent;

  /// The projects it can be part of.
  final List<Project> projects;

  /// The link to the note at a path.
  final Future<String> Function(String path) linkTo;

  /// The folder that becomes a project, or null to make a new one.
  final String? folder;

  @override
  State<NewProjectDialog> createState() => _NewProjectDialogState();
}

final class _NewProjectDialogState extends State<NewProjectDialog> {
  late String? _type = widget.types.first;
  late String _parent = widget.parent;
  Project? _whole;
  final TextEditingController _name = TextEditingController();

  /// What the answers so far create; null while there is no name, or none to
  /// make it under.
  NewProjectPlan? _plan;

  /// Whether the library has a folder of that name there.
  bool _taken = false;

  /// The question the plan last asked for answers.
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// The plan being worked out, or the last one that was.
  Future<void> _working = Future.value();

  void _follow() => _working = _work();

  /// Works out what the answers create.
  Future<void> _work() async {
    final asked = ++_asked;
    final existing = widget.folder;
    final name = sanitizeName(_name.text.trim(), fallback: '');
    final folder = existing ?? resolvePath(_parent, name);
    final empty = existing == null && name.isEmpty;
    final taken =
        !empty &&
        existing == null &&
        await widget.session.ops?.find(folder) != null;
    final plan = empty || taken
        ? null
        : await planNewProject(
            widget.session,
            folder: folder,
            type: _type,
            noteOnly: existing != null,
            partOf: switch (_whole) {
              final whole? => await widget.linkTo(whole.notePath),
              null => null,
            },
          );
    if (!mounted || asked != _asked) return;
    setState(() {
      _taken = taken;
      _plan = plan;
    });
  }

  void _pickType(String? type) {
    setState(() => _type = type);
    _follow();
  }

  Future<void> _pickFolder() async {
    final picked = await pickLibraryFolder(
      context,
      widget.session,
      current: _parent,
      title: AppStrings.newProjectTitle,
    );
    if (picked == null || !mounted) return;
    setState(() => _parent = picked);
    _follow();
  }

  Future<void> _create() async {
    // An answer given just now is in the plan once it is worked out.
    for (Future<void>? done; done != _working;) {
      done = _working;
      await done;
    }
    final plan = _plan;
    // A second press finds the form already answered.
    if (!mounted || plan == null || !ModalRoute.isCurrentOf(context)!) return;
    Navigator.pop<NewProjectAnswer>(context, (plan: plan, type: _type));
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return AlertDialog(
      key: const Key('new-project-dialog'),
      title: Text(
        widget.folder == null
            ? AppStrings.newProjectTitle
            : AppStrings.projectMakeFolder,
      ),
      scrollable: true,
      content: SizedBox(
        width: _width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _types(context),
            if (widget.folder == null) ...[
              const SizedBox(height: 16),
              TextField(
                key: const Key('new-project-name'),
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: AppStrings.homeSearchName,
                  errorText: _taken ? AppStrings.projectFolderTaken : null,
                ),
                onChanged: (_) => _follow(),
                onSubmitted: (_) => unawaited(_create()),
              ),
              const SizedBox(height: 8),
              LibraryFolderTile(
                key: const Key('new-project-folder'),
                title: AppStrings.syncFolderLabel,
                folder: _parent,
                onPick: () => unawaited(_pickFolder()),
              ),
            ],
            if (widget.projects.isNotEmpty) ...[
              const SizedBox(height: 12),
              MenuChoiceButton<Project?>(
                key: const Key('new-project-part-of'),
                value: _whole,
                decoration: InputDecoration(
                  labelText: AppStrings.projectPartOf,
                ),
                options: [
                  (null, '—'),
                  for (final project in widget.projects)
                    (project, project.name),
                ],
                itemKey: (project) =>
                    Key('new-project-part-of-${project?.folder ?? ''}'),
                onChanged: (project) {
                  setState(() => _whole = project);
                  _follow();
                },
              ),
            ],
            const SizedBox(height: 16),
            _preview(context, plan),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('new-project-create'),
          onPressed: plan == null ? null : () => unawaited(_create()),
          child: Text(AppStrings.actionCreate),
        ),
      ],
    );
  }

  static const double _width = 520;

  // Not a LayoutBuilder: the dialog asks its content for its own width.
  Widget _types(BuildContext context) {
    const gap = 8.0;
    final wide = MediaQuery.sizeOf(context).width > _width + 160;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final type in [...widget.types, null])
          SizedBox(
            width: wide ? (_width - gap) / 2 : _width,
            child: ProjectTypeCard(
              key: Key('project-type-${type ?? ''}'),
              icon: type == null
                  ? Icons.folder_outlined
                  : Icons.auto_stories_outlined,
              name: type ?? AppStrings.projectTypeEmpty,
              about: type == null
                  ? AppStrings.projectTypeEmptyAbout
                  : builtInType(type)?.about ?? AppStrings.projectTypeOwnAbout,
              selected: _type == type,
              onTap: () => _pickType(type),
            ),
          ),
      ],
    );
  }

  Widget _preview(BuildContext context, NewProjectPlan? plan) {
    final theme = Theme.of(context);
    String within(String path) =>
        plan!.folder.isEmpty ? path : p.posix.relative(path, from: plan.folder);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppStrings.projectWillCreate, style: theme.textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(
          key: const Key('new-project-preview'),
          plan == null
              ? '—'
              : [
                  for (final path in plan.notes.keys) within(path),
                  for (final folder in plan.folders) '${within(folder)}/',
                ].join('\n'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
