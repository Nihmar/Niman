/// Making a project (#1590): what a type creates, said before it is made, and
/// a folder that is there already made one.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/novel_type.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/templates/directives.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:niman/src/templates/repo.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The project types [session]'s library can make, by name: the Novel, which
/// the app brings, first, then the library's own.
Future<List<String>> projectTypeNames(LibrarySession session) async {
  final novel = AppStrings.novelType;
  final source = await session.templateSource;
  final names = <String>{};
  for (final entry in await source?.templates() ?? const <TemplateEntry>[]) {
    final parts = entry.name.split('/');
    if (parts.length > 2 &&
        parts.first.toLowerCase() == projectTypesFolder.toLowerCase()) {
      names.add(parts[1]);
    }
  }
  names.removeWhere((name) => name.toLowerCase() == novel.toLowerCase());
  return [novel, ...names];
}

/// What a new project puts in its folder.
typedef NewProjectPlan = ({
  /// The library-relative folder of the project.
  String folder,

  /// The notes, by path, with their text. The first is the project note.
  Map<String, String> notes,

  /// The folders made for the kinds of note, by path.
  List<String> folders,
});

/// What making a project of [type] — null for one with no type — in [folder]
/// creates. With [noteOnly] it is the project note alone: a folder that has
/// its own notes already.
Future<NewProjectPlan> planNewProject(
  LibrarySession session, {
  required String folder,
  required String? type,
  bool noteOnly = false,
}) async {
  final name = p.posix.basename(folder);
  var templates = type == null
      ? const <String>[]
      : [for (final t in await projectTemplates(session, type)) t.text];
  if (templates.isEmpty && type == AppStrings.novelType) {
    templates = novelTemplates().values.toList();
  }
  final context = TemplateContext(project: folder, folder: folder);
  String? template(String kind) => templates
      .where((text) => frontmatterTypeOf(text)?.toLowerCase() == kind)
      .firstOrNull;
  var note = switch (template(projectNoteType)) {
    final text? => renderTemplate(text, title: name, context: context),
    null => '---\ntype: $projectNoteType\n---\n',
  };
  // The type is the folder the templates are in, whatever the template says:
  // a type copied under another name still says the old one.
  if (type != null) {
    note = setFrontmatterKey(note, projectTypeKey, yamlString(type));
  }
  final notes = {resolvePath(folder, '$name.md'): note};
  if (noteOnly) {
    return (folder: folder, notes: notes, folders: const <String>[]);
  }
  if (template(manuscriptNoteType) case final text?) {
    final title =
        readTemplateDirectives(text, context: context).filename ??
        AppStrings.novelManuscript;
    notes[resolvePath(folder, '$title.md')] = renderTemplate(
      text,
      title: title,
      context: context,
    );
  }
  final folders = <String>{
    for (final text in templates)
      if (readTemplateDirectives(text, context: context).folder case final f?)
        if (f != folder && isUnder(folder, f)) f,
  };
  return (folder: folder, notes: notes, folders: folders.toList());
}

/// Makes the project [plan] says, and answers its note's path. A type of the
/// app's own is copied into the library first.
Future<String> makeProject(
  LibrarySession session,
  NewProjectPlan plan, {
  required String? type,
}) async {
  if (type == AppStrings.novelType) await ensureNovelType(session);
  final ops = session.ops!;
  final folder = plan.folder.isEmpty
      ? ''
      : (await ops.ensureFolder(plan.folder)).path;
  String? made;
  for (final MapEntry(key: path, value: text) in plan.notes.entries) {
    final row = await ops.createNote(
      parentPath: folder,
      name: p.posix.basenameWithoutExtension(path),
      content: text,
    );
    made ??= row.path;
  }
  for (final sub in plan.folders) {
    final _ = await ops.ensureFolder(sub);
  }
  return made!;
}
