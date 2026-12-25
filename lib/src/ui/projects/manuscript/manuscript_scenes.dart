/// What the Manuscript shows of its scenes (#1592): each with the note it
/// links to and what the index holds of it, and the scenes of the project no
/// chapter names.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/projects/sheet_field_row.dart' show sheetLinkName;
import 'package:niman/src/ui/projects/story/story_text.dart';

/// One scene, of the book or out of it.
@immutable
final class SceneEntry {
  /// Creates the scene.
  const new({
    required this.name,
    this.line,
    this.note,
    this.typed,
    this.calendar = const StoryCalendar.real(),
  });

  /// Its item in the Manuscript; null for one no chapter names.
  final ManuscriptLine? line;

  /// Its note; null when the link names none.
  final Note? note;

  /// Its note with its properties, when it has a `type:` of the project's.
  final TypedNote? typed;

  /// What it is called.
  final String name;

  /// The day of the story it says in [field]; null for none.
  StoryDate? dateIn(ProjectField field) =>
      StoryDate.tryParse(typed?.first(field.key.toLowerCase()));

  /// Its words, or null for a note that is not there.
  int? get words => note?.words;

  /// The calendar its dates are read by.
  final StoryCalendar calendar;

  /// What it says of [field], as one reads it; empty for nothing.
  String value(ProjectField field) =>
      [...?typed?.fields[field.key.toLowerCase()]]
          .map((text) => storyFieldText(calendar, field, sheetLinkName(text)))
          .join(', ');
}

/// The scenes of a manuscript.
@immutable
final class ManuscriptScenes {
  /// The scenes of [manuscript]: [linked] is the note each link names, by the
  /// link's text, and [notes] the notes of the project.
  factory({
    required Manuscript manuscript,
    required Map<String, Note?> linked,
    required List<TypedNote> notes,
    required List<ProjectField> fields,
    StoryCalendar calendar = const StoryCalendar.real(),
  }) {
    final typed = {for (final note in notes) note.path: note};
    final entries = <ManuscriptLine, SceneEntry>{
      for (final line in manuscript.scenes)
        line: SceneEntry(
          line: line,
          calendar: calendar,
          note: linked[line.text],
          typed: typed[linked[line.text]?.path],
          name:
              typed[linked[line.text]?.path]?.name ?? sheetLinkName(line.text),
        ),
    };
    final placed = {for (final entry in entries.values) entry.note?.path};
    return ManuscriptScenes._(
      manuscript: manuscript,
      entries: entries,
      notPlaced: [
        // Until the links are looked up nothing is said to be out of the book.
        if (manuscript.scenes.every((line) => linked.containsKey(line.text)))
          for (final note in notes)
            if (note.type == sceneNoteType && !placed.contains(note.path))
              SceneEntry(
                note: note.row,
                typed: note,
                name: note.name,
                calendar: calendar,
              ),
      ],
      fields: fields,
    );
  }

  const new _({
    required this.manuscript,
    required this.entries,
    required this.notPlaced,
    required this.fields,
  });

  /// The manuscript.
  final Manuscript manuscript;

  /// Its scenes by their item, in the order of the book.
  final Map<ManuscriptLine, SceneEntry> entries;

  /// The scenes of the project that no chapter names.
  final List<SceneEntry> notPlaced;

  /// What is shown of a scene besides its name and its words: the fields its
  /// type declares for a list or for the timeline.
  final List<ProjectField> fields;

  /// The words of [chapter].
  int wordsOf(ManuscriptChapter chapter) =>
      chapter.scenes.fold(0, (sum, line) => sum + (entries[line]?.words ?? 0));

  /// The words of the book.
  int get words =>
      entries.values.fold(0, (sum, entry) => sum + (entry.words ?? 0));
}

/// The fields of a scene a list of them shows, among those [declared].
List<ProjectField> listedFields(List<ProjectField> declared) => [
  for (final field in declared)
    if (field.show.contains('list') || field.show.contains('timeline')) field,
];
