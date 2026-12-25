import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/ui/strings.dart';

/// What a kind of field is called (#1601).
String fieldKindText(ProjectFieldKind kind) => switch (kind) {
  ProjectFieldKind.text => AppStrings.frontmatterTypeText,
  ProjectFieldKind.number => AppStrings.frontmatterTypeNumber,
  ProjectFieldKind.date => AppStrings.frontmatterTypeDate,
  ProjectFieldKind.storyDate => AppStrings.fieldStoryDate,
  ProjectFieldKind.boolean => AppStrings.frontmatterTypeBoolean,
  ProjectFieldKind.picture => AppStrings.fieldPicture,
  ProjectFieldKind.file => AppStrings.fieldFile,
  ProjectFieldKind.choice => AppStrings.fieldChoice,
  ProjectFieldKind.link => AppStrings.fieldLink,
  ProjectFieldKind.links => AppStrings.fieldLinks,
};

/// The places a field can show in besides the sheet, as a template writes them
/// and as they are called.
List<(String, String)> get fieldPlaces => [
  ('list', AppStrings.manuscriptList),
  ('timeline', AppStrings.timelineTitle),
  ('whiteboard', AppStrings.whiteboardKindWhiteboard),
];

/// [field] in a line: the property, what it is, and where it shows.
/// [kindName] is what a `type:` is called.
String fieldAbout(ProjectField field, String Function(String type) kindName) =>
    [
      field.key,
      [
        fieldKindText(field.kind),
        if (field.choices.isNotEmpty) field.choices.join(', '),
        if (field.linksTo case final type?) kindName(type),
      ].join(': '),
      for (final (id, name) in fieldPlaces)
        if (field.show.contains(id)) name,
    ].join(' · ');
