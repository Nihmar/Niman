/// The Novel project type the app brings (#1589): the templates it is made of,
/// in the app's language.
///
/// They are copied into the library when the first novel is made, and from
/// then on they are the user's: nothing here is read again for a library that
/// has them.
library;

import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/timeline.dart' show untilKey;
import 'package:niman/src/projects/type_template.dart';
import 'package:niman/src/ui/strings.dart';

/// The Novel type's templates: name, without the `.md`, and text.
Map<String, String> novelTemplates() {
  final when = ('when', AppStrings.novelWhen, 'type: story-date');
  final place = ('place', AppStrings.novelPlace, 'link: place');
  final characters = (
    'characters',
    AppStrings.novelCharacters,
    'links: character',
  );
  return {
    AppStrings.novelType: typeTemplate(
      type: 'project',
      keys: {
        'project': AppStrings.novelType,
        'goal': '',
        'author': '',
        projectCalendarKey: '',
      },
    ),
    AppStrings.novelManuscript: typeTemplate(
      type: 'manuscript',
      folder: '',
      filename: AppStrings.novelManuscript,
    ),
    AppStrings.novelScene: typeTemplate(
      type: 'scene',
      folder: AppStrings.novelScenes,
      fields: [
        (when, '[timeline, whiteboard]'),
        (('pov', AppStrings.novelPov, 'link: character'), 'list'),
        (characters, null),
        (place, 'list'),
        (
          (
            'status',
            AppStrings.novelStatus,
            typeChoice([
              AppStrings.novelIdea,
              AppStrings.novelDraft,
              AppStrings.novelRevision,
              AppStrings.novelDone,
            ]),
          ),
          'list',
        ),
      ],
      keys: {'status': AppStrings.novelIdea},
    ),
    AppStrings.novelCharacter: typeTemplate(
      type: 'character',
      folder: AppStrings.novelCharacters,
      fields: [
        (('portrait', AppStrings.novelPortrait, 'type: picture'), null),
        (
          (
            'role',
            AppStrings.novelRole,
            typeChoice([
              AppStrings.novelProtagonist,
              AppStrings.novelAlly,
              AppStrings.novelAntagonist,
            ]),
          ),
          '[list, whiteboard]',
        ),
        (('age', AppStrings.novelAge, 'type: number'), null),
        (('born', AppStrings.novelBorn, 'type: story-date'), 'timeline'),
        (('home', AppStrings.novelHome, 'link: place'), 'list'),
        (('wants', AppStrings.novelWants, null), null),
        (('fears', AppStrings.novelFears, null), null),
        (('ties', AppStrings.novelTies, 'links: character'), null),
      ],
      body:
          '\n## ${AppStrings.novelSpeaks}\n\n'
          '## ${AppStrings.novelChanges}\n',
    ),
    AppStrings.novelPlace: typeTemplate(
      type: 'place',
      folder: AppStrings.novelWorld,
      fields: [
        (('picture', AppStrings.novelPicture, 'type: picture'), null),
        (place, '[list, whiteboard]'),
      ],
    ),
    AppStrings.novelEvent: typeTemplate(
      type: 'event',
      folder: AppStrings.novelWorld,
      fields: [
        (when, '[timeline, whiteboard]'),
        ((untilKey, AppStrings.novelUntil, 'type: story-date'), null),
        (place, '[list, whiteboard]'),
        (characters, null),
      ],
    ),
    AppStrings.featureNameCalendar: typeTemplate(
      type: storyCalendarNoteType,
      folder: AppStrings.novelWorld,
      keys: {'months': '', 'week': '', 'era': '', calendarDayOneKey: ''},
    ),
  };
}
