/// The Software project type the app brings (#1604), for a program and what was
/// decided of it: templates and nothing else, in the app's language. Its
/// Overview is the text of its project note.
library;

import 'package:niman/src/projects/type_template.dart';
import 'package:niman/src/ui/strings.dart';

/// The Software type's templates: name, without the `.md`, and text.
Map<String, String> softwareTemplates() {
  final version = (
    ('version', AppStrings.versionTitle, 'link: version'),
    'list',
  );
  return {
    AppStrings.softwareType: typeTemplate(
      type: 'project',
      keys: {'project': AppStrings.softwareType, 'repository': ''},
      body: '${AppStrings.softwareBody}\n\n${_overview()}',
    ),
    AppStrings.softwareDecision: typeTemplate(
      type: 'decision',
      folder: AppStrings.softwareDecisions,
      fields: [
        (
          ('when', AppStrings.softwareTaken, 'type: date'),
          '[timeline, whiteboard]',
        ),
        (('why', AppStrings.softwareWhy, null), 'list'),
        typeStatus([
          AppStrings.softwareProposed,
          AppStrings.softwareInForce,
          AppStrings.softwareSuperseded,
        ]),
        (('replaces', AppStrings.softwareReplaces, 'links: decision'), null),
      ],
      keys: {'status': AppStrings.softwareProposed},
      body: typeSections([AppStrings.softwareRejected]),
    ),
    AppStrings.versionTitle: typeTemplate(
      type: 'version',
      folder: AppStrings.softwareVersions,
      fields: [
        (
          ('when', AppStrings.softwareReleaseDay, 'type: date'),
          '[timeline, whiteboard]',
        ),
        typeStatus([
          AppStrings.softwarePlanned,
          AppStrings.kanbanColumnDoing,
          AppStrings.softwareReleased,
        ]),
      ],
      keys: {'status': AppStrings.softwarePlanned},
      body: typeSections([AppStrings.softwareNews]),
    ),
    AppStrings.softwareWork: typeTemplate(
      type: 'work',
      folder: AppStrings.softwareWorks,
      fields: [
        version,
        (('decisions', AppStrings.softwareDecisions, 'links: decision'), null),
        typeStatus([
          AppStrings.novelIdea,
          AppStrings.kanbanColumnTodo,
          AppStrings.kanbanColumnDoing,
          AppStrings.kanbanColumnDone,
        ]),
      ],
      keys: {'status': AppStrings.novelIdea},
    ),
    AppStrings.softwareProblem: typeTemplate(
      type: 'problem',
      folder: AppStrings.softwareProblems,
      fields: [
        (
          (
            'severity',
            AppStrings.softwareSeverity,
            typeChoice([
              AppStrings.softwareSevere,
              AppStrings.softwareMedium,
              AppStrings.softwareMinor,
            ]),
          ),
          '[list, whiteboard]',
        ),
        version,
        typeStatus([
          AppStrings.softwareOpen,
          AppStrings.kanbanColumnDoing,
          AppStrings.softwareSolved,
        ]),
      ],
      keys: {
        'severity': AppStrings.softwareMedium,
        'status': AppStrings.softwareOpen,
      },
      body: typeSections([AppStrings.softwareRepeat, AppStrings.softwareCause]),
    ),
  };
}

/// What the Overview asks, each under its title.
String _overview() => typeOverview([
  (
    AppStrings.softwareVersions,
    'find: type:version\nfields: title, when, status\nsort: -when\nlimit: 5',
  ),
  (
    AppStrings.softwareWorks,
    'find: type:work\nfields: title, version\nshow: columns\ngroup: status',
  ),
  (
    AppStrings.softwareOpenProblems,
    'find: type:problem -status:"${AppStrings.softwareSolved}"\n'
        'fields: title, version, status\ngroup: severity',
  ),
  (
    AppStrings.softwareDecided,
    'find: type:decision status:"${AppStrings.softwareInForce}"\n'
        'fields: title, why, when\nsort: -when',
  ),
  (
    AppStrings.softwareUnexplained,
    'find: type:decision -why =\nfields: title, status',
  ),
]);
