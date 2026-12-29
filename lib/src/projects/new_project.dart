/// Making a project (#1590): what a type creates, said before it is made, and
/// a folder that is there already made one.
library;

import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/built_in_types.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_series.dart' show projectPartOfKey;
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/templates/directives.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:niman/src/templates/repo.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:niman/src/whiteboard/whiteboard_edits.dart';
import 'package:path/path.dart' as p;

/// The project types [session]'s library can make, by name: the ones the app
/// brings first, then the library's own.
Future<List<String>> projectTypeNames(LibrarySession session) async {
  final own = [for (final type in builtInTypes()) type.name];
  final known = {for (final name in own) name.toLowerCase()};
  final source = await session.templateSource;
  final names = <String>{};
  for (final entry in await source?.templates() ?? const <TemplateEntry>[]) {
    final parts = entry.name.split('/');
    if (parts.length > 2 &&
        parts.first.toLowerCase() == projectTypesFolder.toLowerCase()) {
      names.add(parts[1]);
    }
  }
  names.removeWhere((name) => known.contains(name.toLowerCase()));
  return [...own, ...names];
}

/// What a new project puts in its folder.
typedef NewProjectPlan = ({
  /// The library-relative folder of the project.
  String folder,

  /// The notes, by path, with their text, and the whiteboards after them. The
  /// first is the project note.
  Map<String, String> notes,

  /// The folders made for the kinds of note, by path.
  List<String> folders,
});

/// What making a project of [type] — null for one with no type — in [folder]
/// creates. With [noteOnly] it is the project note alone: a folder that has
/// its own notes already. [partOf] is the link to the project it is part of
/// (#1602).
Future<NewProjectPlan> planNewProject(
  LibrarySession session, {
  required String folder,
  required String? type,
  bool noteOnly = false,
  String? partOf,
}) async {
  final name = p.posix.basename(folder);
  var templates = type == null
      ? const <String>[]
      : [for (final t in await projectTemplates(session, type)) t.text];
  if (templates.isEmpty) {
    templates = [...?builtInType(type)?.templates().values];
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
  if (partOf != null) {
    note = setFrontmatterKey(note, projectPartOfKey, yamlDoubleQuoted(partOf));
  }
  final notes = {resolvePath(folder, '$name.md'): note};
  if (noteOnly) {
    return (folder: folder, notes: notes, folders: const <String>[]);
  }
  if (template(manuscriptNoteType) case final text?) {
    final named =
        readTemplateDirectives(text, context: context).filename ??
        AppStrings.novelManuscript;
    // A project called as its Manuscript keeps its own note.
    final own = notes.keys.single.toLowerCase();
    var title = named;
    for (
      var n = 1;
      resolvePath(folder, '$title.md').toLowerCase() == own;
      n++
    ) {
      title = '$named $n';
    }
    notes[resolvePath(folder, '$title.md')] = renderTemplate(
      text,
      title: title,
      context: context,
    );
  }
  if (type != null) {
    notes.addAll(await _whiteboards(session, type, name: name, into: context));
  }
  final folders = <String>{
    for (final text in templates)
      if (readTemplateDirectives(text, context: context).folder case final f?)
        if (f != folder && isUnder(folder, f)) f,
  };
  return (folder: folder, notes: notes, folders: folders.toList());
}

/// The whiteboards the project type called [type] brings (#1619): the
/// `.canvas` files of its folder, by the path each gets in the project, with
/// the placeholders of its cards replaced. One of the type's own folder goes
/// where the project's bar makes them.
Future<Map<String, String>> _whiteboards(
  LibrarySession session,
  String type, {
  required String name,
  required TemplateContext into,
}) async {
  final templates = await session.templateSource;
  final files = await session.fieldSource;
  final ops = session.ops;
  if (templates == null ||
      files == null ||
      ops == null ||
      !session.librarySettings.features.value.isOn(
        LibraryFeature.whiteboards,
      )) {
    return const {};
  }
  final from = joinRel([await templates.folder, projectTypesFolder, type]);
  final out = <String, String>{};
  for (final file in await files.filesUnder(from, '.canvas')) {
    final within = p.posix.relative(file.path, from: from);
    final path = within.contains('/')
        ? within
        : '${AppStrings.featureNameWhiteboards}/$within';
    out[resolvePath(into.project ?? '', path)] = _whiteboardOf(
      await ops.readNote(file.path),
      name: name,
      into: into,
    );
  }
  return out;
}

/// The whiteboard [text] of a type as a project called [name] gets it: only
/// the fields with a placeholder change. One that cannot be read is copied as
/// it is, and says so when it is opened.
String _whiteboardOf(
  String text, {
  required String name,
  required TemplateContext into,
}) {
  final WhiteboardDocument document;
  try {
    document = WhiteboardDocument.parse(text);
  } on WhiteboardParseException {
    return text;
  }
  return setNodesFields(text, {
    for (final node in document.nodes)
      node.id: {
        for (final (key, value) in [
          ('file', node.file),
          ('background', node.background),
          ('text', node.text),
          ('label', node.label),
        ])
          if (value != null && value.contains('{{'))
            key: applyTemplate(value, title: name, context: into),
      },
  });
}

/// Makes the project [plan] says, and answers its note's path. A type of the
/// app's own is copied into the library first.
Future<String> makeProject(
  LibrarySession session,
  NewProjectPlan plan, {
  required String? type,
}) async {
  if (type != null) await ensureProjectType(session, type);
  final ops = session.ops!;
  final folder = plan.folder.isEmpty
      ? ''
      : (await ops.ensureFolder(plan.folder)).path;
  String? made;
  for (final MapEntry(key: path, value: text) in plan.notes.entries) {
    final parent = parentOf(path);
    final row = await ops.createNote(
      parentPath: parent == plan.folder
          ? folder
          : (await ops.ensureFolder(parent)).path,
      name: p.posix.basenameWithoutExtension(path),
      content: text,
      extension: p.posix.extension(path),
    );
    made ??= row.path;
  }
  for (final sub in plan.folders) {
    final _ = await ops.ensureFolder(sub);
  }
  return made!;
}
