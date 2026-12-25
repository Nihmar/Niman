/// The project types of a library as they are changed (#1601): one copied under
/// another name, a kind of note added to one, and the notes a field of one is
/// in.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart' show frontmatterTypeOf;
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/novel_type.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/type_edits.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The library-relative folder of the templates of [type].
Future<String> projectTypeFolder(LibrarySession session, String type) async =>
    joinRel([
      await (await session.templateSource)?.folder ?? '',
      projectTypesFolder,
      type,
    ]);

/// The templates of [type], the Novel's own while the library has not copied
/// it: [ownProjectType] does.
Future<List<ProjectTemplate>> shownTemplates(
  LibrarySession session,
  String type,
) async {
  final own = await projectTemplates(session, type);
  if (own.isNotEmpty || type != AppStrings.novelType) return own;
  final folder = await projectTypeFolder(session, type);
  return [
    for (final MapEntry(key: name, value: text) in novelTemplates().entries)
      ProjectTemplate(
        path: '$folder/$name.md',
        text: text,
        type: frontmatterTypeOf(text)?.toLowerCase(),
      ),
  ];
}

/// Has [type] in the library, to be changed.
Future<void> ownProjectType(LibrarySession session, String type) =>
    type == AppStrings.novelType ? ensureNovelType(session) : Future.value();

/// Copies the project type [from] as [name]: its templates and its whiteboards.
/// False when there is a type called so already.
Future<bool> copyProjectType(
  LibrarySession session,
  String from,
  String name,
) async {
  final ops = session.ops;
  final to = await projectTypeFolder(session, name);
  if (ops == null || await ops.find(to) != null) return false;
  final source = await projectTypeFolder(session, from);
  final files = {
    for (final template in await shownTemplates(session, from))
      template.path: template.type == projectNoteType
          ? setFrontmatterKey(template.text, projectTypeKey, yamlString(name))
          : template.text,
    for (final file
        in await (await session.fieldSource)?.filesUnder(source, '.canvas') ??
            const <Never>[])
      file.path: await ops.readNote(file.path),
  };
  for (final MapEntry(key: path, value: text) in files.entries) {
    // The folder may be spelled otherwise on the disk.
    final within = path.substring(source.length + 1);
    final folder = await ops.ensureFolder(
      joinRel([to, if (within.contains('/')) p.posix.dirname(within)]),
    );
    await ops.createNote(
      parentPath: folder.path,
      name: p.posix.basenameWithoutExtension(within),
      extension: p.posix.extension(within),
      content: text,
    );
  }
  return true;
}

/// The `type:` of a kind of note called [name].
String kindTypeOf(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');

/// Adds a kind of note called [name] to [type] and answers the path of its
/// template; null when the type has one already.
Future<String?> addNoteKind(
  LibrarySession session,
  String type,
  String name,
) async {
  final ops = session.ops;
  final kind = kindTypeOf(name);
  if (ops == null || kind.isEmpty) return null;
  final there = await projectTemplates(session, type);
  if (there.any((template) => template.type == kind)) return null;
  final folder = await ops.ensureFolder(await projectTypeFolder(session, type));
  final made = await ops.createNote(
    parentPath: folder.path,
    name: name.trim(),
    content: newKindTemplate(type: kind, folder: name.trim()),
  );
  return made.path;
}

/// The notes of `type:` [kind] in the projects of [type].
Future<List<TypedNote>> notesOfKind(
  ProjectsState state,
  String type,
  String kind,
) async => [
  for (final project in state.projects.all)
    if (project.type?.toLowerCase() == type.toLowerCase())
      for (final note in await state.notesOf(project))
        if (note.type == kind) note,
];
