/// The project types of the library (#1601): the kinds of note each has, and
/// the fields of each kind, changed in the templates they are declared in.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show sanitizeName;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/new_project.dart' show projectTypeNames;
import 'package:niman/src/projects/overview_blocks.dart' show kindPanel;
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_types.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/type_edits.dart';
import 'package:niman/src/projects/type_updates.dart';
import 'package:niman/src/ui/guide_button.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/projects/project_note_picker.dart'
    show templateLabel;
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/types/field_dialog.dart';
import 'package:niman/src/ui/projects/types/field_text.dart';
import 'package:niman/src/ui/projects/types/kind_dialog.dart';
import 'package:niman/src/ui/projects/types/type_intro.dart';
import 'package:niman/src/ui/projects/types/type_overview.dart';
import 'package:niman/src/ui/projects/types/type_updates_dialog.dart';
import 'package:niman/src/ui/strings.dart';

/// Opens the types of the library of [sheets].
Future<void> showProjectTypes(BuildContext context, ProjectSheets sheets) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ProjectTypesPage(sheets: sheets),
      ),
    );

/// The page.
final class ProjectTypesPage extends StatefulWidget {
  /// The types of the library of [sheets].
  const new({required this.sheets, super.key});

  /// The library.
  final ProjectSheets sheets;

  @override
  State<ProjectTypesPage> createState() => _ProjectTypesPageState();
}

final class _ProjectTypesPageState extends State<ProjectTypesPage> {
  List<String> _types = const [];
  String? _type;

  /// The templates of [_type] with fields of their own to have.
  List<ProjectTemplate> _kinds = const [];

  /// All of them: the project's note has one too.
  List<ProjectTemplate> _templates = const [];

  /// Whether its Overview is on screen, and not a kind of note.
  bool _overview = false;

  /// Whether the type is still the app's own, not copied in the library.
  bool _untouched = false;

  /// What the app's own type has more than [_type].
  List<TypeAddition> _news = const [];

  /// The path of the template on screen.
  String? _shown;
  int _asked = 0;

  LibrarySession get _session => widget.sheets.state.session;

  ProjectTemplate? get _template =>
      _kinds.where((kind) => kind.path == _shown).firstOrNull ??
      _kinds.firstOrNull;

  /// The template of the project's note, which its Overview is in.
  ProjectTemplate? get _project =>
      _templates.where((it) => it.type == projectNoteType).firstOrNull;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read({String? type, String? shown}) async {
    final asked = ++_asked;
    final types = await projectTypeNames(_session);
    final now = type ?? _type ?? types.first;
    final templates = await shownTemplates(_session, now);
    final untouched = (await projectTemplates(_session, now)).isEmpty;
    final news = typeAdditions(now, templates);
    if (!mounted || asked != _asked) return;
    setState(() {
      _types = types;
      _type = now;
      _news = news;
      _untouched = untouched;
      _shown = shown ?? _shown;
      if (shown != null) _overview = false;
      _templates = templates;
      _kinds = [
        for (final template in templates)
          if (template.type case final kind?
              when !const {
                projectNoteType,
                manuscriptNoteType,
                storyCalendarNoteType,
              }.contains(kind))
            template,
      ];
    });
  }

  void _say(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(persist: false, content: Text(text), action: action),
      );
  }

  /// Runs [act], which makes files, and reads the types again.
  Future<void> _making(Future<void> Function() act) async {
    try {
      await act();
      _session.notify();
    } on Object catch (error) {
      const AppLogger(name: 'projects').warning('type not made: $error');
      _say(AppStrings.projectFolderTaken);
    }
  }

  Future<void> _duplicate() async {
    final from = _type!;
    final typed = await showNameDialog(
      context,
      title: AppStrings.actionDuplicate,
      initial: '$from 2',
    );
    final name = sanitizeName(typed?.trim() ?? '', fallback: '');
    if (name.isEmpty) return;
    await _making(() async {
      if (!await copyProjectType(_session, from, name)) {
        return _say(AppStrings.projectFolderTaken);
      }
      await _read(type: name);
    });
  }

  /// Adds to the library's copy what is picked of what the app's has more.
  Future<void> _update() async {
    final type = _type!;
    final wanted = await showTypeUpdates(
      context,
      additions: _news,
      kindName: _nameOf,
    );
    if (wanted == null || !mounted) return;
    await _making(() async {
      await addKinds(_session, await projectTemplates(_session, type), wanted);
      for (final path in {for (final it in wanted) ?it.template?.path}) {
        final its = wanted.where((it) => it.template?.path == path);
        final done = await widget.sheets.edit(
          path,
          (_, text) => withAddedFields(text, its),
        );
        if (!done) _say(AppStrings.sheetBrokenTemplate);
      }
      await _read();
    });
  }

  Future<void> _addKind() async {
    final type = _type!;
    final asked = await showKindDialog(
      context,
      projects: projectsOfType(widget.sheets, type).length,
    );
    if (asked == null) return;
    await _making(() async {
      await ensureProjectType(_session, type);
      final made = await addNoteKind(
        _session,
        type,
        asked.one,
        folder: asked.many,
      );
      if (made == null) return _say(AppStrings.projectFolderTaken);
      final shown = await addPanelToType(
        widget.sheets,
        type,
        kindPanel(kindTypeOf(asked.one), asked.many),
        overview: asked.overview,
        projects: asked.projects,
      );
      if (!shown) _say(AppStrings.sheetBrokenTemplate);
      await _read(shown: made);
    });
  }

  /// Writes [template] as [edit] leaves it, and answers whether it did.
  Future<bool> _write(
    ProjectTemplate template,
    String? Function(String text) edit,
  ) async {
    await ensureProjectType(_session, _type!);
    var refused = false;
    final written = await widget.sheets.edit(template.path, (_, text) {
      final out = edit(text);
      refused = out == null;
      return out;
    });
    await _read();
    if (written && !refused) return true;
    _say(AppStrings.sheetBrokenTemplate);
    return false;
  }

  List<(String, String)> get _names => [
    for (final kind in _kinds) (kind.type!, templateLabel(kind)),
  ];

  String _nameOf(String type) =>
      _names.where((kind) => kind.$1 == type).firstOrNull?.$2 ?? type;

  Future<void> _editField(ProjectTemplate template, ProjectField? field) async {
    final made = await showFieldDialog(
      context,
      field: field,
      kinds: _names,
      taken: {
        for (final other in template.declaration.fields)
          if (other != field) other.key.toLowerCase(),
      },
    );
    if (made == null || !mounted) return;
    final from = field?.key;
    // The notes are asked by the fields the template still declares.
    final notes = from == null || from == made.key
        ? const <Never>[]
        : await notesOfKind(widget.sheets.state, _type!, template.type!);
    final written = await _write(
      template,
      (text) => writeField(text, made, from: from),
    );
    if (!written || !mounted || from == null) return;
    final having = notes
        .where((note) => note.fields.containsKey(from.toLowerCase()))
        .length;
    if (having == 0) return;
    final rename = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('field-rename-notes'),
        title: Text(AppStrings.fieldRenameNotes),
        content: Text(AppStrings.tagRenameCount(having)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.linkUpdateKeep),
          ),
          FilledButton(
            key: const Key('field-rename-notes-yes'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.actionRename),
          ),
        ],
      ),
    );
    if (rename != true) return;
    // Those with nothing in it too: the index does not know of them.
    await widget.sheets.editAll([for (final note in notes) note.path], (
      _,
      text,
    ) {
      final out = renameFrontmatterKey(text, from, made.key);
      return out == text ? null : out;
    });
  }

  Future<void> _remove(ProjectTemplate template, ProjectField field) async {
    var before = '';
    var after = '';
    final done = await _write(template, (text) {
      before = text;
      final out = removeField(text, field.key);
      after = out ?? '';
      return out;
    });
    if (!done) return;
    _say(
      '${AppStrings.frontmatterRemoveField}: ${field.label}',
      action: SnackBarAction(
        label: AppStrings.actionUndo,
        onPressed: () => unawaited(
          _write(template, (text) => text == after ? before : null),
        ),
      ),
    );
  }

  Future<void> _openTemplate(ProjectTemplate template) async {
    await ensureProjectType(_session, _type!);
    if (!mounted) return;
    Navigator.pop(context);
    widget.sheets.openNote(template.path);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    key: const Key('project-types'),
    appBar: AppBar(
      title: Text(AppStrings.projectTypesTitle),
      actions: const [GuideButton('projects#changing-a-type')],
    ),
    body: SafeArea(
      child: _type == null
          ? const SizedBox.shrink()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: _body(context),
              ),
            ),
    ),
  );

  Widget _body(BuildContext context) {
    if (_project case final project? when _overview) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(context, null, broken: false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TypeOverview(
                key: ValueKey(project.path),
                sheets: widget.sheets,
                type: _type!,
                templates: _templates,
                template: project,
                onWritten: () => unawaited(_read()),
              ),
            ),
          ],
        ),
      );
    }
    final template = _template;
    final fields = template?.declaration.fields ?? const <ProjectField>[];
    final broken =
        template != null &&
        (template.declaration.error != null ||
            template.declaration.mistakes.isNotEmpty);
    return ReorderableListView.builder(
      key: const Key('type-fields'),
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      header: _head(context, template, broken: broken),
      footer: template == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (fields.isEmpty && !broken)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(AppStrings.frontmatterNoFields),
                  ),
                ListTile(
                  key: const Key('field-add'),
                  enabled: !broken,
                  leading: const Icon(Icons.add),
                  title: Text(AppStrings.frontmatterAddField),
                  onTap: () => unawaited(_editField(template, null)),
                ),
                ListTile(
                  key: const Key('type-open-template'),
                  leading: const Icon(Icons.description_outlined),
                  title: Text(AppStrings.sheetOpenTemplate),
                  subtitle: Text(template.path),
                  onTap: () => unawaited(_openTemplate(template)),
                ),
              ],
            ),
      itemCount: broken ? 0 : fields.length,
      onReorderItem: (from, to) =>
          unawaited(_write(template!, (text) => moveField(text, from, to))),
      itemBuilder: (context, at) {
        final field = fields[at];
        return ListTile(
          key: Key('field-${field.key}'),
          leading: ReorderableDragStartListener(
            index: at,
            child: const Icon(Icons.drag_indicator),
          ),
          title: Text(field.label),
          subtitle: Text(fieldAbout(field, _nameOf)),
          trailing: IconButton(
            key: Key('field-remove-${field.key}'),
            icon: const Icon(Icons.delete_outline),
            tooltip: AppStrings.frontmatterRemoveField,
            onPressed: () => unawaited(_remove(template!, field)),
          ),
          onTap: () => unawaited(_editField(template!, field)),
        );
      },
    );
  }

  Widget _head(
    BuildContext context,
    ProjectTemplate? template, {
    required bool broken,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TypeIntro(open: _untouched),
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MenuChoiceButton<String>(
                key: const Key('type-pick'),
                value: _type!,
                options: [for (final type in _types) (type, type)],
                itemKey: (type) => Key('type-pick-$type'),
                onChanged: (type) => unawaited(_read(type: type)),
              ),
              TextButton.icon(
                key: const Key('type-duplicate'),
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: Text(AppStrings.actionDuplicate),
                onPressed: () => unawaited(_duplicate()),
              ),
              // A type of the user's own has none to follow.
              if (builtInType(_type) != null)
                TextButton.icon(
                  key: const Key('type-news'),
                  icon: const Icon(Icons.playlist_add_outlined, size: 18),
                  label: Text(AppStrings.projectTypeNews),
                  onPressed: _news.isEmpty ? null : () => unawaited(_update()),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_project != null)
                ChoiceChip(
                  key: const Key('type-overview'),
                  avatar: const Icon(Icons.dashboard_outlined, size: 18),
                  showCheckmark: false,
                  label: Text(AppStrings.projectOverview),
                  selected: _overview,
                  onSelected: (_) => setState(() => _overview = true),
                ),
              for (final kind in _kinds)
                ChoiceChip(
                  key: Key('type-kind-${kind.type}'),
                  avatar: Icon(projectNoteIcon(kind.type, kind.path), size: 18),
                  showCheckmark: false,
                  label: Text(templateLabel(kind)),
                  selected: kind == template,
                  onSelected: (_) => setState(() {
                    _overview = false;
                    _shown = kind.path;
                  }),
                ),
              ActionChip(
                key: const Key('type-kind-add'),
                avatar: const Icon(Icons.add, size: 18),
                label: Text(AppStrings.projectKindAdd),
                onPressed: () => unawaited(_addKind()),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            broken
                ? AppStrings.sheetBrokenTemplate
                : template == null && _overview
                ? AppStrings.typeOverviewAbout
                : AppStrings.projectTypesAbout,
            style: theme.textTheme.bodySmall?.copyWith(
              color: broken
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
