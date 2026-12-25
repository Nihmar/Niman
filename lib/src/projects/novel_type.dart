/// The Novel project type the app brings (#1589): the templates it is made of,
/// in the app's language.
///
/// They are copied into the library when the first novel is made, and from
/// then on they are the user's: nothing here is read again for a library that
/// has them.
library;

import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/timeline.dart' show untilKey;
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
    AppStrings.novelType: _template(
      type: 'project',
      keys: {
        'project': AppStrings.novelType,
        'goal': '',
        'author': '',
        projectCalendarKey: '',
      },
    ),
    AppStrings.novelManuscript: _template(
      type: 'manuscript',
      folder: '',
      filename: AppStrings.novelManuscript,
    ),
    AppStrings.novelScene: _template(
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
            _choice([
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
    AppStrings.novelCharacter: _template(
      type: 'character',
      folder: AppStrings.novelCharacters,
      fields: [
        (('portrait', AppStrings.novelPortrait, 'type: picture'), null),
        (
          (
            'role',
            AppStrings.novelRole,
            _choice([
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
    AppStrings.novelPlace: _template(
      type: 'place',
      folder: AppStrings.novelWorld,
      fields: [
        (('picture', AppStrings.novelPicture, 'type: picture'), null),
        (place, '[list, whiteboard]'),
      ],
    ),
    AppStrings.novelEvent: _template(
      type: 'event',
      folder: AppStrings.novelWorld,
      fields: [
        (when, '[timeline, whiteboard]'),
        ((untilKey, AppStrings.novelUntil, 'type: story-date'), null),
        (place, '[list, whiteboard]'),
        (characters, null),
      ],
    ),
    AppStrings.featureNameCalendar: _template(
      type: storyCalendarNoteType,
      folder: AppStrings.novelWorld,
      keys: {'months': '', 'week': '', 'era': '', calendarDayOneKey: ''},
    ),
  };
}

/// Copies the Novel type into the library of [session], unless the library has
/// one of that name: that one is the user's, whatever is in it.
Future<void> ensureNovelType(LibrarySession session) async {
  final source = await session.templateSource;
  final ops = session.ops;
  if (source == null || ops == null) return;
  if ((await projectTemplates(session, AppStrings.novelType)).isNotEmpty) {
    return;
  }
  final folder = await ops.ensureFolder(
    [
      await source.folder,
      projectTypesFolder,
      AppStrings.novelType,
    ].where((part) => part.isNotEmpty).join('/'),
  );
  for (final MapEntry(key: name, value: content) in novelTemplates().entries) {
    await ops.createNote(parentPath: folder.path, name: name, content: content);
  }
}

/// A field: its key, its label, and the line that says what it is.
typedef _Field = (String key, String label, String? kind);

String _choice(List<String> values) {
  final items = [for (final v in values) yamlString(v, inFlow: true)];
  return 'choice: [${items.join(', ')}]';
}

String _template({
  required String type,
  String? folder,
  String? filename,
  List<(_Field, String? show)> fields = const [],
  Map<String, String> keys = const {},
  String body = '',
}) {
  final out = StringBuffer('---\n');
  if (folder != null || filename != null || fields.isNotEmpty) {
    out.write('niman:\n');
  }
  if (folder != null) {
    final path = folder.isEmpty ? '{{project}}' : '{{project}}/$folder';
    out.write('  folder: ${yamlDoubleQuoted(path)}\n');
  }
  if (filename != null) out.write('  filename: ${yamlString(filename)}\n');
  if (fields.isNotEmpty) out.write('  fields:\n');
  for (final ((key, label, kind), show) in fields) {
    out.write('    $key:\n      label: ${yamlString(label)}\n');
    if (kind != null) out.write('      $kind\n');
    if (show != null) out.write('      show: $show\n');
  }
  out.write('type: $type\n');
  for (final key in {
    for (final ((key, _, _), _) in fields) key,
    ...keys.keys,
  }) {
    final value = keys[key] ?? '';
    out.write(value.isEmpty ? '$key:\n' : '$key: ${yamlString(value)}\n');
  }
  return (out..write('---\n$body')).toString();
}
