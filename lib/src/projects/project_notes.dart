/// What the open library says of its projects (#1589): which ones it has, and
/// the fields a note of one is to have.
///
/// All of it is nothing with the Projects feature off, or outside a project.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_fields_reader.dart';

/// The folder of the template folder that holds the project types, a folder
/// each.
const String projectTypesFolder = 'Projects';

/// The kinds of note the app's own types are made of: a project whose type
/// has no template for one of these lost it.
const Set<String> projectNoteKinds = {'scene', 'character', 'place', 'event'};

/// The projects of [session]'s library, from the index.
Future<LibraryProjects> libraryProjects(LibrarySession session) async {
  if (!session.librarySettings.features.value.isOn(LibraryFeature.projects)) {
    return LibraryProjects.none;
  }
  final fields = await session.fieldSource;
  if (fields == null) return LibraryProjects.none;
  final notes = await fields.notesWithField('type', projectNoteType);
  if (notes.isEmpty) return LibraryProjects.none;
  final types = {
    for (final (:note, :value) in await fields.fieldValues(projectTypeKey))
      note.path: value.trim(),
  };
  final templates = await session.templateSource;
  return LibraryProjects([
    for (final note in notes)
      Project(
        notePath: note.path,
        type: switch (types[note.path]) {
          null || '' => null,
          final type => type,
        },
      ),
  ], templateFolder: await templates?.folder ?? '');
}

/// One template of a project type.
@immutable
final class ProjectTemplate {
  /// Creates a template.
  new({required this.path, required this.text, required this.type});

  /// Its library-relative path.
  final String path;

  /// Its text.
  final String text;

  /// The `type:` of the notes it makes, lowercased; null for none.
  final String? type;

  /// The fields it declares.
  late final ProjectFieldDeclaration declaration = readProjectFields(text);
}

/// The templates of the project type called [type], by name.
Future<List<ProjectTemplate>> projectTemplates(
  LibrarySession session,
  String type,
) async {
  final source = await session.templateSource;
  final ops = session.ops;
  if (source == null || ops == null) return const [];
  final folder = '$projectTypesFolder/$type/'.toLowerCase();
  return [
    for (final entry in await source.templates())
      if (entry.name.toLowerCase().startsWith(folder))
        await ops
            .readNote(entry.path)
            .then(
              (text) => ProjectTemplate(
                path: entry.path,
                text: text,
                type: frontmatterTypeOf(text)?.toLowerCase(),
              ),
            ),
  ];
}

/// Why a note of a project has no fields of its own.
enum ProjectFieldsFault {
  /// The project's type has no template for this kind of note.
  missing,

  /// The template's declaration cannot be read.
  broken,
}

/// What a note is in its project.
@immutable
final class ProjectNote {
  /// Creates the answer.
  const new({
    required this.project,
    required this.kind,
    this.templatePath,
    this.declaration = const ProjectFieldDeclaration(),
    this.fault,
  });

  /// The project it is in.
  final Project project;

  /// Its `type:`, lowercased.
  final String kind;

  /// The template that declares its fields; null when there is none.
  final String? templatePath;

  /// The fields, as the template declares them.
  final ProjectFieldDeclaration declaration;

  /// Why it keeps its plain properties, when it should have had fields.
  final ProjectFieldsFault? fault;
}

/// What the note at [path], of `type:` [type], is in its project; null when it
/// is in none, or is a note the project's type says nothing of.
Future<ProjectNote?> projectNoteOf(
  LibrarySession session, {
  required String path,
  required String? type,
}) async {
  final kind = type?.trim().toLowerCase() ?? '';
  if (kind.isEmpty) return null;
  final project = (await libraryProjects(session)).of(path);
  final projectType = project?.type;
  if (project == null || projectType == null) return null;
  return projectNoteAmong(
    await projectTemplates(session, projectType),
    project: project,
    kind: kind,
  );
}

/// What a note of [kind] is in [project], whose type has [templates]; null for
/// a note the type says nothing of.
ProjectNote? projectNoteAmong(
  List<ProjectTemplate> templates, {
  required Project project,
  required String kind,
}) {
  for (final template in templates) {
    if (template.type != kind) continue;
    final declaration = template.declaration;
    final broken = declaration.error != null || declaration.mistakes.isNotEmpty;
    if (!broken && declaration.fields.isEmpty) return null;
    return ProjectNote(
      project: project,
      kind: kind,
      templatePath: template.path,
      declaration: declaration,
      fault: broken ? ProjectFieldsFault.broken : null,
    );
  }
  if (!projectNoteKinds.contains(kind)) return null;
  return ProjectNote(
    project: project,
    kind: kind,
    fault: ProjectFieldsFault.missing,
  );
}
