/// The Course project type the app brings (#1603), taught or followed:
/// templates and nothing else, in the app's language. Its Overview is the text
/// of its project note.
library;

import 'package:niman/src/projects/type_template.dart';
import 'package:niman/src/ui/strings.dart';

/// The Course type's templates: name, without the `.md`, and text.
Map<String, String> courseTemplates() {
  final topics = ('topics', AppStrings.courseTopics, 'links: topic');
  (TypeField, String) status(List<String> values) => (
    ('status', AppStrings.novelStatus, typeChoice(values)),
    '[list, whiteboard]',
  );
  return {
    AppStrings.courseType: typeTemplate(
      type: 'project',
      keys: {'project': AppStrings.courseType, 'teacher': ''},
      body: '${AppStrings.courseBody}\n\n${_overview()}',
    ),
    AppStrings.courseLesson: typeTemplate(
      type: 'lesson',
      folder: AppStrings.courseLessons,
      fields: [
        (
          ('when', AppStrings.novelWhen, 'type: date'),
          '[timeline, whiteboard]',
        ),
        (topics, 'list'),
        (('materials', AppStrings.courseMaterials, 'links: material'), null),
        status([
          AppStrings.courseToAttend,
          AppStrings.courseAttended,
          AppStrings.courseReviewed,
        ]),
      ],
      keys: {'status': AppStrings.courseToAttend},
    ),
    AppStrings.courseAssignment: typeTemplate(
      type: 'assignment',
      folder: AppStrings.courseAssignments,
      fields: [
        (('due', AppStrings.courseDue, 'type: date'), '[timeline, whiteboard]'),
        (topics, 'list'),
        status([
          AppStrings.kanbanColumnTodo,
          AppStrings.courseDoing,
          AppStrings.courseHandedIn,
        ]),
        (('grade', AppStrings.courseGrade, null), 'list'),
      ],
      keys: {'status': AppStrings.kanbanColumnTodo},
    ),
    AppStrings.courseTopic: typeTemplate(
      type: 'topic',
      folder: AppStrings.courseTopics,
      fields: [
        (
          (
            'understood',
            AppStrings.courseUnderstood,
            typeChoice([
              AppStrings.courseNo,
              AppStrings.coursePartly,
              AppStrings.courseYes,
            ]),
          ),
          '[list, whiteboard]',
        ),
        (('needs', AppStrings.courseNeeds, 'links: topic'), null),
      ],
      keys: {'understood': AppStrings.courseNo},
    ),
    AppStrings.courseMaterial: typeTemplate(
      type: 'material',
      folder: AppStrings.courseMaterials,
      fields: [
        (('file', AppStrings.whiteboardKindFile, 'type: file'), 'list'),
        (('author', AppStrings.shelfAuthor, null), 'list'),
      ],
    ),
  };
}

/// What the Overview asks, each under its title.
String _overview() => [
  for (final (title, lines) in [
    (
      AppStrings.courseProgress,
      'find: type:lesson\nshow: counts\ngroup: status',
    ),
    (
      AppStrings.courseNext,
      'find: type:assignment -status:"${AppStrings.courseHandedIn}"\n'
          'fields: title, due, status\nsort: due\nlimit: 5',
    ),
    (
      AppStrings.courseLessons,
      'find: type:lesson\nfields: title, when, topics, status\nsort: when',
    ),
    (
      AppStrings.courseReview,
      'find: type:lesson status:"${AppStrings.courseAttended}"\n'
          'fields: title, when\nsort: when',
    ),
  ])
    '## $title\n\n```view\n$lines\n```\n',
].join('\n');
