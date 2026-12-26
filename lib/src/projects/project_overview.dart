/// What the Overview of a project says of it (#1593): its words by chapter
/// against its goal, the scene edited last, its scenes by status, its
/// characters and what is left to sort out.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_kinds.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_notes.dart';
import 'package:niman/src/templates/insertion.dart' show insertableText;
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart'
    show whiteboardTextLines;

/// One thing left to sort out: its name, what it says and the notes it is of.
typedef OverviewCheck = ({String name, String says, List<TypedNote> notes});

/// The Overview of a project, as the index had it.
@immutable
final class ProjectOverview {
  /// Creates it.
  const new({
    required this.project,
    this.note,
    this.manuscript,
    this.whole,
    this.parts = const [],
    this.misplaced = false,
    this.words = 0,
    this.chapters = const [],
    this.last,
    this.status,
    this.scenesName = '',
    this.statuses = const [],
    this.characters = const [],
    this.loose = const [],
    this.alone = const [],
    this.outside = const [],
  });

  /// The project.
  final Project project;

  /// Its note.
  final TypedNote? note;

  /// The project it is part of (#1602); null for none.
  final Project? whole;

  /// The projects that are part of it, each with its words and its goal.
  final List<({Project project, int words, int? goal})> parts;

  /// Whether what it says it is part of is no project, or a loop.
  final bool misplaced;

  /// The path of its Manuscript; null when it has none.
  final String? manuscript;

  /// The words of the scenes in its Manuscript — of all its scenes, when it
  /// has none — and those of its [parts].
  final int words;

  /// The chapters of the Manuscript, each with its words.
  final List<({String name, int words})> chapters;

  /// The scene edited last: its note, where it is in the book, and the first
  /// line of its text.
  final ({TypedNote note, ScenePlace? place, String line})? last;

  /// The field the scenes are counted by: the first the type declares with a
  /// list to choose from; null for a type without one.
  final ProjectField? status;

  /// What the scenes are called together, in the type's words.
  final String scenesName;

  /// How many scenes have each value of [status], in the order of its list;
  /// then the values that are not in it, and the scenes without one, as ''.
  final List<({String value, int count})> statuses;

  /// The characters, the ones in most scenes first; of those of the project it
  /// is part of, the ones its scenes name.
  final List<({TypedNote note, int scenes})> characters;

  /// The scenes no chapter names; none without a Manuscript.
  final List<TypedNote> loose;

  /// The characters no scene names.
  final List<TypedNote> alone;

  /// The notes with a date its calendar does not have.
  final List<TypedNote> outside;

  /// What is left to sort out.
  List<OverviewCheck> get checks => [
    (
      name: 'part',
      says: AppStrings.overviewMisplaced,
      notes: [if (misplaced) ?note],
    ),
    (name: 'loose', says: AppStrings.overviewLoose, notes: loose),
    (name: 'alone', says: AppStrings.overviewAlone, notes: alone),
    (name: 'outside', says: AppStrings.storyOutside, notes: outside),
  ].where((check) => check.notes.isNotEmpty).toList();

  /// The words the project aims at, `goal:`; null for none.
  int? get goal => _goalOf(note);
}

int? _goalOf(TypedNote? note) =>
    switch (int.tryParse(note?.first('goal') ?? '')) {
      final goal? when goal > 0 => goal,
      _ => null,
    };

/// The `type:` of the notes the Overview lists as characters.
const String characterNoteType = 'character';

/// The field the scenes of a type, of [templates], are counted by: the first it
/// declares with a list to choose from.
ProjectField? sceneStatusOf(List<ProjectTemplate> templates) => [
  for (final template in templates)
    if (template.type == sceneNoteType) ...template.declaration.fields,
].where((field) => field.choices.isNotEmpty).firstOrNull;

/// Reads the Overview of [project]: all of it from the index, but for the
/// order of the Manuscript and the first line of one scene.
Future<ProjectOverview> readProjectOverview(
  ProjectsState state,
  Project project,
) async {
  final notes = await state.notesOf(project);
  final scenes = [
    for (final note in notes)
      if (note.type == sceneNoteType) note,
  ];
  final (:book, :placed, :chapters, :words) = await _bookOf(
    state,
    project,
    scenes,
  );
  final inBook = {for (final note in placed.values) ?note?.note.path};
  final templates = await state.templatesOf(project);
  final status = sceneStatusOf(templates);
  final counts = <String, int>{
    for (final value in status?.choices ?? const <String>[]) value: 0,
  };
  if (status != null) {
    final key = status.key.toLowerCase();
    for (final scene in scenes) {
      final value = scene.first(key) ?? '';
      counts[value] = (counts[value] ?? 0) + 1;
    }
  }
  // Without a value last: it is what is still to be said.
  final unsaid = counts.remove('');
  final byNote = await state.scenesByNoteOf(project);
  final characters =
      [
        for (final note in notes)
          if (note.type == characterNoteType)
            (note: note, scenes: byNote[note.path]?.length ?? 0),
        for (final note in await state.sharedWith(project))
          if (note.type == characterNoteType)
            if (byNote[note.path] case final scenes?)
              (note: note, scenes: scenes.length),
      ]..sort((a, b) {
        final byScenes = b.scenes.compareTo(a.scenes);
        return byScenes != 0
            ? byScenes
            : a.note.name.toLowerCase().compareTo(b.note.name.toLowerCase());
      });
  final calendars = await state.calendarsOf(project);
  final parts = <({Project project, int words, int? goal})>[];
  for (final part in state.series.partsOf(project)) {
    final theirs = await state.notesOf(part);
    parts.add((
      project: part,
      words: await projectWordsOf(state, part, theirs),
      goal: _goalOf(
        theirs.where((note) => note.path == part.notePath).firstOrNull,
      ),
    ));
  }
  return ProjectOverview(
    project: project,
    note: notes.where((note) => note.path == project.notePath).firstOrNull,
    manuscript: book?.path,
    whole: state.series.of(project),
    parts: parts,
    misplaced: state.series.isMisplaced(project),
    words: parts.fold(words, (sum, part) => sum + part.words),
    chapters: chapters,
    last: await _lastOf(state, project, scenes),
    status: status,
    scenesName: kindHeadings(project, templates)[sceneNoteType] ?? '',
    statuses: [
      for (final MapEntry(:key, :value) in counts.entries)
        (value: key, count: value),
      if (unsaid != null) (value: '', count: unsaid),
    ],
    characters: characters,
    loose: [
      if (book != null)
        for (final scene in scenes)
          if (!inBook.contains(scene.path)) scene,
    ],
    alone: [
      for (final (:note, :scenes) in characters)
        if (scenes == 0) note,
    ],
    outside: {
      for (final (:note, :date, field: _, written: _) in storyDatesOf(
        notes,
        templates,
      ))
        // The main calendar starts where it starts.
        if (note.path != calendars.named)
          if (date == null || calendars.main.dayOf(date) == null) note,
    }.toList(),
  );
}

/// The words of [project]: of the scenes in its Manuscript, or of all its
/// scenes when it has none; and those of the projects that are part of it.
/// [notes] are the project's.
Future<int> projectWordsOf(
  ProjectsState state,
  Project project,
  List<TypedNote> notes,
) async {
  var words = (await _bookOf(state, project, [
    for (final note in notes)
      if (note.type == sceneNoteType) note,
  ])).words;
  for (final part in state.series.partsOf(project)) {
    words += await projectWordsOf(state, part, await state.notesOf(part));
  }
  return words;
}

Future<
  ({
    ({String path, Manuscript manuscript})? book,
    Map<ManuscriptLine, ResolvedNote?> placed,
    List<({String name, int words})> chapters,
    int words,
  })
>
_bookOf(ProjectsState state, Project project, List<TypedNote> scenes) async {
  final book = await state.manuscriptOf(project);
  final links = await state.session.linkSource;
  final placed = book == null || links == null
      ? const <ManuscriptLine, ResolvedNote?>{}
      : await scenesOf(book.manuscript, book.path, links);
  final chapters = [
    for (final chapter in book?.manuscript.chapters ?? const <Never>[])
      (
        name: chapter.name,
        words: chapter.scenes.fold(
          0,
          (sum, line) => sum + (placed[line]?.note.words ?? 0),
        ),
      ),
  ];
  return (
    book: book,
    placed: placed,
    chapters: chapters,
    words: book == null
        ? scenes.fold(0, (sum, scene) => sum + (scene.row.words ?? 0))
        : chapters.fold(0, (sum, chapter) => sum + chapter.words),
  );
}

Future<({TypedNote note, ScenePlace? place, String line})?> _lastOf(
  ProjectsState state,
  Project project,
  List<TypedNote> scenes,
) async {
  if (scenes.isEmpty) return null;
  final last = scenes.reduce(
    (a, b) => b.row.modified.isAfter(a.row.modified) ? b : a,
  );
  return (
    note: last,
    place: (await state.placesOf(project))[last.path],
    line: await firstLineOf(state.session, last.path),
  );
}

/// The first line of the text of the note at [path]; empty for none.
Future<String> firstLineOf(LibrarySession session, String path) async {
  try {
    final text = await session.ops?.readNote(path) ?? '';
    return whiteboardTextLines(insertableText(text)).firstOrNull ?? '';
  } on Object {
    // Gone since the index was read: the next read has it so.
    return '';
  }
}
