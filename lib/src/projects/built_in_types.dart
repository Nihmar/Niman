/// The project types the app brings (#1589, #1603, #1604), each a set of
/// templates in the app's language.
///
/// They are copied into the library when the first project of theirs is made,
/// and from then on they are the user's: nothing here is read again for a
/// library that has them.
library;

import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/course_type.dart';
import 'package:niman/src/projects/novel_type.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/research_type.dart';
import 'package:niman/src/projects/software_type.dart';
import 'package:niman/src/projects/thesis_type.dart';
import 'package:niman/src/ui/strings.dart';

/// A type: its name, what it is for, and its templates by name.
typedef BuiltInType = ({
  String name,
  String about,
  Map<String, String> Function() templates,
});

/// The types, in the order they are offered.
List<BuiltInType> builtInTypes() => [
  (
    name: AppStrings.novelType,
    about: AppStrings.projectTypeNovelAbout,
    templates: novelTemplates,
  ),
  (
    name: AppStrings.courseType,
    about: AppStrings.projectTypeCourseAbout,
    templates: courseTemplates,
  ),
  (
    name: AppStrings.researchType,
    about: AppStrings.projectTypeResearchAbout,
    templates: researchTemplates,
  ),
  (
    name: AppStrings.thesisType,
    about: AppStrings.projectTypeThesisAbout,
    templates: thesisTemplates,
  ),
  (
    name: AppStrings.softwareType,
    about: AppStrings.projectTypeSoftwareAbout,
    templates: softwareTemplates,
  ),
];

/// The one called [name]; null for a type of the library's own.
BuiltInType? builtInType(String? name) =>
    builtInTypes().where((type) => type.name == name).firstOrNull;

/// Copies the type called [name] into the library of [session], when the app
/// brings it and the library has none of that name: that one is the user's,
/// whatever is in it.
Future<void> ensureProjectType(LibrarySession session, String name) async {
  final type = builtInType(name);
  final source = await session.templateSource;
  final ops = session.ops;
  if (type == null || source == null || ops == null) return;
  if ((await projectTemplates(session, name)).isNotEmpty) return;
  final folder = await ops.ensureFolder(
    [
      await source.folder,
      projectTypesFolder,
      name,
    ].where((part) => part.isNotEmpty).join('/'),
  );
  for (final MapEntry(key: name, value: content) in type.templates().entries) {
    await ops.createNote(parentPath: folder.path, name: name, content: content);
  }
}
