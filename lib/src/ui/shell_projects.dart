/// The shell's side of the Projects (#1590): their state, made when first
/// asked for and kept with the shell, and what draws from it — the column, the
/// phone's page, the bar over a note — with what each of them does.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/manuscript_whiteboard.dart';
import 'package:niman/src/projects/new_project.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/ui/export_todo_blocks.dart';
import 'package:niman/src/ui/note_tasks_host.dart';
import 'package:niman/src/ui/projects/new_project_dialog.dart';
import 'package:niman/src/ui/projects/project_bar.dart';
import 'package:niman/src/ui/projects/project_note_picker.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/projects_column.dart';
import 'package:niman/src/ui/projects/projects_page.dart';
import 'package:niman/src/ui/projects/types/project_types_page.dart';
import 'package:niman/src/ui/shell_template_flow.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/views/export_view_blocks.dart';
import 'package:niman/src/whiteboard/whiteboard_content.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:path/path.dart' as p;

/// The projects of a library as the shell holds them.
final class ShellProjects {
  /// The projects of [session]'s library: [openFile] opens a file of one,
  /// [context] and [mounted] say where the dialogs open.
  new({
    required this.session,
    required this.templates,
    required this.workspace,
    required this.openFile,
    required this.saveOpen,
    required this.onWritten,
    required this.tasks,
    required this.convert,
    required this.context,
    required this.mounted,
  });

  /// The open library.
  final LibrarySession session;

  /// New notes from templates: a project's are made from its type's.
  final ShellTemplateFlow templates;

  /// The panes: the file on screen is the row the column marks.
  final ShellWorkspace workspace;

  /// Opens a file by its library-relative path.
  final ValueChanged<String> openFile;

  /// Saves the unsaved edits of the open notes.
  final Future<void> Function() saveOpen;

  /// Tells the open notes that files changed under them.
  final VoidCallback onWritten;

  /// The library's tasks; null with the Todo feature off.
  final NoteTasksHost? Function() tasks;

  /// Converts the note at a path, asking what to.
  final Future<void> Function(BuildContext context, String path) convert;

  /// Where the dialogs open.
  final BuildContext Function() context;

  /// Whether the shell is still up.
  final bool Function() mounted;

  ProjectsState? _state;

  /// The projects: read when first asked for, which is the first note shown
  /// or the first visit to the place.
  ProjectsState get state => _state ??= ProjectsState(session);

  bool get _on =>
      session.librarySettings.features.value.isOn(LibraryFeature.projects);

  /// The bar over the file at [path], or null with the feature off.
  Widget? bar(String path) => _on
      ? ProjectBar(
          state: state,
          path: path,
          onOpen: openFile,
          onSection: (project, section) => unawaited(_pick(project, section)),
          onWhiteboards:
              session.librarySettings.features.value.isOn(
                LibraryFeature.whiteboards,
              )
              ? (project) => unawaited(_pickWhiteboard(project))
              : null,
          timeline: sheets.timeline,
          onTimeline: (project) {
            sheets.timeline.value = project.notePath;
            openFile(project.notePath);
          },
        )
      : null;

  /// The column of the place, under a header [headerHeight] tall; [onPicked]
  /// hears a file opened.
  Widget column({
    required double headerHeight,
    required VoidCallback onPicked,
  }) => ProjectsColumn(
    state: state,
    headerHeight: headerHeight,
    shown: workspace.controller,
    shownPath: () => workspace.value.activePath,
    onOpen: (path) {
      openFile(path);
      onPicked();
    },
    onNew: () => unawaited(newProject()),
    onTypes: () => unawaited(showProjectTypes(context(), sheets)),
  );

  /// The page of the place, on a phone.
  Widget page() => ProjectsPage(
    state: state,
    onOpen: openFile,
    onNew: () => unawaited(newProject()),
    onTypes: () => unawaited(showProjectTypes(context(), sheets)),
  );

  /// Asks for a new project and makes it.
  Future<void> newProject() async {
    final parent = await session.ops?.projectsFolder;
    if (!state.loaded) await state.refresh();
    if (parent == null || !mounted()) return;
    final answer = await showNewProjectDialog(
      context(),
      session: session,
      parent: parent,
      projects: state.projects.all.toList(),
      linkTo: linkTo,
    );
    if (answer != null) await _make(answer);
  }

  /// Whether [note] is a folder that can be made a project.
  bool canBecome(Note note) =>
      _on && note.isDir && state.projects.of(note.path)?.folder != note.path;

  /// Makes the folder at [folder] a project: it gets the project note, and
  /// nothing in it moves.
  Future<void> makeFolder(String folder) async {
    if (!state.loaded) await state.refresh();
    if (!mounted()) return;
    final answer = await showNewProjectDialog(
      context(),
      session: session,
      folder: folder,
      projects: state.projects.all.toList(),
      linkTo: linkTo,
    );
    if (answer != null) await _make(answer);
  }

  Future<void> _make(NewProjectAnswer answer) => templates.guard(() async {
    final path = await makeProject(session, answer.plan, type: answer.type);
    session.notify();
    if (mounted()) openFile(path);
  });

  /// Offers the notes of [section], and opens the one picked or made.
  Future<void> _pick(Project project, ProjectSection section) async {
    final notes = await state.offeredIn(project);
    if (!mounted()) return;
    final pick = await showProjectNotePicker(
      context(),
      title: section.name,
      notes: [
        for (final note in notes)
          if (section.kinds.contains(note.type)) note,
      ],
      templates: section.templates,
      from: (note) => state.bookOf(project, note.path),
    );
    if (pick == null || !mounted()) return;
    if (pick.note case final note?) return openFile(note.path);
    final template = pick.make!;
    await templates.createFrom(
      context(),
      path: template.path,
      templateName: templateLabel(template),
      parent: project.folder,
      title: pick.typed.isEmpty ? null : pick.typed,
    );
  }

  /// Offers the whiteboards of [project], wherever in its folder they are, and
  /// a new one, which goes in a folder of theirs (#1617): empty, or with the
  /// scenes of the Manuscript by chapter (#1619).
  Future<void> _pickWhiteboard(Project project) async {
    final files = await (await session.fieldSource)?.filesUnder(
      project.folder,
      '.canvas',
    );
    final book = await state.manuscriptOf(project);
    if (!mounted()) return;
    final pick = await showProjectNotePicker(
      context(),
      title: AppStrings.featureNameWhiteboards,
      notes: [
        for (final file in files ?? const <Note>[])
          if (state.projects.of(file.path) == project)
            TypedNote(row: file, type: '', fields: const {}),
      ],
      makes: [
        AppStrings.newWhiteboardTitle,
        if (book != null && book.manuscript.scenes.isNotEmpty)
          AppStrings.whiteboardLayOutScenes,
      ],
    );
    final ops = session.ops;
    if (pick == null || ops == null || !mounted()) return;
    if (pick.note case final note?) return openFile(note.path);
    await templates.guard(() async {
      var name = AppStrings.newWhiteboardDefault;
      var content = emptyWhiteboardText;
      if (pick.makes == AppStrings.whiteboardLayOutScenes) {
        // A scene moved a moment ago is not on the disk yet.
        await saveOpen();
        final now = await state.manuscriptOf(project);
        final links = await session.linkSource;
        if (now == null || links == null) return;
        name = p.posix.basenameWithoutExtension(now.path);
        content = whiteboardOfManuscript(
          now.manuscript,
          await scenesOf(now.manuscript, now.path, links),
        );
      }
      final folder = joinRel([
        project.folder,
        AppStrings.featureNameWhiteboards,
      ]);
      final _ = await ops.ensureFolder(folder);
      final made = await ops.createNote(
        parentPath: folder,
        name: whiteboardNameOf(pick.typed) ?? name,
        content: content,
        extension: '.canvas',
      );
      openFile(made.path);
    });
  }

  /// What the `todo` and `view` fences with the given sources are at this
  /// moment, for a conversion to print in their place (#1152, #1599): the note
  /// at library-relative [path] is the one they are in. A `todo` fence is the
  /// code it is while the Todo feature is off.
  Future<PrintedFences> fences(List<String> sources, String path) async => {
    if (tasks() case final tasks?)
      ...await ExportTodoBlocks(tasks).ofSources(sources, notePath: path),
    ...await exportViewBlocks(sheets.views, sources, notePath: path),
  };

  /// What a note is lent for its sheet (#1591).
  late final ProjectSheets sheets = ProjectSheets(
    state: state,
    pickLink: _pickLink,
    make: _makeNote,
    linkTo: linkTo,
    openNote: openFile,
    tasks: tasks,
    convert: convert,
    saveOpen: saveOpen,
    onWritten: onWritten,
  );

  /// Asks for a note of [project] that [field] can link to, or makes one
  /// without leaving the note on screen, and answers the link.
  Future<String?> _pickLink(
    BuildContext context,
    Project project,
    ProjectField field,
  ) async {
    final kind = field.linksTo;
    final notes = await state.offeredIn(project);
    final made = await state.templatesOf(project);
    if (!context.mounted) return null;
    final pick = await showProjectNotePicker(
      context,
      title: field.label,
      notes: [
        for (final note in notes)
          if (kind == null || note.type == kind) note,
      ],
      templates: [
        for (final template in made)
          if (kind != null && template.type == kind) template,
      ],
      from: (note) => state.bookOf(project, note.path),
    );
    if (pick == null || !context.mounted) return null;
    final path =
        pick.note?.path ??
        await _makeNote(context, project, pick.make!, pick.typed);
    return path == null ? null : await linkTo(path);
  }

  Future<String?> _makeNote(
    BuildContext context,
    Project project,
    ProjectTemplate template,
    String title,
  ) => templates.createFrom(
    context,
    path: template.path,
    templateName: templateLabel(template),
    parent: project.folder,
    title: title.isEmpty ? null : title,
    open: false,
  );

  /// The link to the note at [path], as short as the library lets it be.
  Future<String> linkTo(String path) async {
    final names = await session.wikilinkSuggester;
    final name =
        await names?.targetOf(path) ?? p.posix.basenameWithoutExtension(path);
    return '[[$name]]';
  }

  /// Lets go of the projects.
  void dispose() {
    if (_state == null) return;
    sheets.dispose();
    _state!.dispose();
  }
}
