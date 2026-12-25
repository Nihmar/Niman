/// The timeline of a project (#1596): its scenes and its events in the order
/// they happen, and the scenes in the order they are told.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/kanban/card_edits.dart' as cards;
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_kinds.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';

/// The property that says when a note that lasts is over.
const String untilKey = 'until';

/// A day of a note on the timeline.
@immutable
final class TimelineItem {
  /// Creates the day [date] of [note], which it writes in [field].
  const new({
    required this.note,
    required this.field,
    required this.happens,
    this.written = '',
    this.date,
    this.day,
    this.until,
    this.untilDay,
    this.calendar,
    this.book,
  });

  /// The note.
  final TypedNote note;

  /// The property the day is in.
  final ProjectField field;

  /// Whether [field] says when the note happens, and not another day of it. A
  /// note without that one is still to be dated.
  final bool happens;

  /// What the property says, as written; empty for nothing.
  final String written;

  /// The day; null for none the calendar has.
  final StoryDate? date;

  /// The place of [date] in the count of days.
  final int? day;

  /// The day it is over, for what lasts.
  final StoryDate? until;

  /// The place of [until] in the count of days.
  final int? untilDay;

  /// The calendar its note is written in, where it is not the timeline's.
  final StoryCalendar? calendar;

  /// The project its note is in, where it is not the timeline's (#1602).
  final Project? book;

  /// Whether it is a scene, which is told as well as it happens.
  bool get isScene => note.type == sceneNoteType;

  /// Its name, with what [field] is when the note alone does not say it.
  String get title => happens && field.key.toLowerCase() == happensKey
      ? note.name
      : '${note.name} · ${field.label}';

  /// What tells it from the other days of the project.
  String get id => '${note.path}#${field.key.toLowerCase()}';
}

/// A scene where the book tells it.
@immutable
final class ToldScene {
  /// Creates the scene of [line].
  const new({required this.line, this.note, this.item});

  /// Its item in the Manuscript.
  final ManuscriptLine line;

  /// Its note; null when it is gone, or is of no kind of the project's.
  final TypedNote? note;

  /// Its day; null for a scene without one.
  final TimelineItem? item;
}

/// The timeline of one project.
@immutable
final class ProjectTimeline {
  /// Creates it.
  const new({
    required this.project,
    required this.calendars,
    this.notes = const [],
    this.dated = const [],
    this.undated = const [],
    this.manuscript,
    this.told = const [],
    this.outOfOrder = const {},
    this.fields = const {},
    this.names = const {},
    this.happening = const {},
    this.story = false,
  });

  /// The project.
  final Project project;

  /// What its dates are read by.
  final ProjectCalendars calendars;

  /// The notes it is read off: the project's, those it shares with the project
  /// it is part of, and those of the ones that are part of it.
  final List<TypedNote> notes;

  /// What happens, in the order it does.
  final List<TimelineItem> dated;

  /// What says no day, or one its calendar does not have.
  final List<TimelineItem> undated;

  /// The Manuscript, and the path of its note; null without one, or where it
  /// tells no story.
  final ({String path, Manuscript manuscript})? manuscript;

  /// The scenes in the order they are told.
  final List<ToldScene> told;

  /// The scenes told out of the order they happen in, by their paths: the
  /// flashbacks, and the ones told ahead of their time.
  final Set<String> outOfOrder;

  /// Every field each kind of note declares, by kind.
  final Map<String, List<ProjectField>> fields;

  /// What a note of each kind is called.
  final Map<String, String> names;

  /// The field that says when a note happens, by kind.
  final Map<String, ProjectField> happening;

  /// Whether it is told besides happening.
  final bool story;

  /// Whether [item] is beside the story: it happens, and is no scene to tell.
  bool isEvent(TimelineItem item) => story && !item.isScene;

  /// Where the scene at [path] is told; null when it is not.
  ToldScene? toldAt(String path) =>
      told.where((scene) => scene.note?.path == path).firstOrNull;
}

/// Reads the timeline of [project] from the index; the only notes opened are
/// its Manuscript and its calendars, and those of the ones that are part of
/// it, whose days are on it too.
Future<ProjectTimeline> readTimeline(
  ProjectsState state,
  Project project,
) async {
  final calendars = await state.calendarsOf(project);
  final templates = await state.templatesOf(project);
  final parts = state.series.withParts(project).skip(1).toList();
  final notes = [...await state.notesOf(project)];
  final fields = _fieldsOf(templates);
  final names = kindNames(templates);
  final happening = happeningFields(templates);
  var story = tellsStory(templates);
  final dated = <TimelineItem>[];
  final undated = <TimelineItem>[];
  final byPath = <String, TimelineItem>{};
  Future<void> read(
    Project? book,
    List<TypedNote> notes, {
    bool shared = false,
  }) async {
    final its = book == null
        ? calendars.main
        : (await state.calendarsOf(book)).main;
    final theirs = [
      // The kinds a series has and this project has not are declared there.
      if (shared) ...templates,
      if (book == null) ...templates else ...await state.templatesOf(book),
    ];
    final shown = timelineFields(theirs);
    final days = happeningFields(theirs);
    final same = its.path == calendars.main.path;
    StoryDate? dateOf(String? written) {
      final date = StoryDate.tryParse(written);
      return date == null || same ? date : calendars.fromCalendar(date, its);
    }

    for (final note in notes) {
      for (final field in shown[note.type] ?? const <ProjectField>[]) {
        final written = note.first(field.key.toLowerCase()) ?? '';
        final date = dateOf(written);
        final day = date == null ? null : calendars.main.dayOf(date);
        final happens = days[note.type]?.key == field.key;
        final until = happens ? dateOf(note.first(untilKey)) : null;
        final untilDay = until == null ? null : calendars.main.dayOf(until);
        final lasts = day != null && untilDay != null && untilDay > day;
        final item = TimelineItem(
          note: note,
          field: field,
          happens: happens,
          written: written,
          date: day == null ? null : date,
          day: day,
          until: lasts ? until : null,
          untilDay: lasts ? untilDay : null,
          calendar: same ? null : its,
          book: book,
        );
        if (happens) byPath[note.path] = item;
        if (day != null) {
          dated.add(item);
        } else if (happens && !shared) {
          undated.add(item);
        }
      }
    }
  }

  await read(null, notes);
  for (final whole in state.series.wholesOf(project)) {
    final theirs = [
      for (final note in await state.notesOf(whole))
        if (!ownNoteKinds.contains(note.type)) note,
    ];
    notes.addAll(theirs);
    await read(whole, theirs, shared: true);
  }
  final outOfOrder = <String>{};
  for (final part in parts) {
    final theirs = await state.notesOf(part);
    notes.addAll(theirs);
    await read(part, theirs);
    final its = await state.templatesOf(part);
    void add<T>(Map<String, T> to, Map<String, T> more) =>
        more.forEach((kind, value) => to.putIfAbsent(kind, () => value));
    add(fields, _fieldsOf(its));
    add(names, kindNames(its));
    add(happening, happeningFields(its));
    story = story || tellsStory(its);
  }
  for (final part in state.series.partsOf(project)) {
    // Each book is told in its own order.
    outOfOrder.addAll((await readTimeline(state, part)).outOfOrder);
  }
  final written = await state.manuscriptOf(project);
  story = story || (written != null && scenesHappen(templates));
  final book = story ? written : null;
  final links = await state.session.linkSource;
  final found = book == null || links == null
      ? null
      : await scenesOf(book.manuscript, book.path, links);
  final typed = {for (final note in notes) note.path: note};
  final told = [
    if (book != null)
      for (final line in book.manuscript.scenes)
        ToldScene(
          line: line,
          note: typed[found?[line]?.note.path],
          item: byPath[found?[line]?.note.path],
        ),
  ];
  final number = <String, int>{};
  for (final scene in told) {
    if (scene.note?.path case final path?) number[path] ??= scene.line.number;
  }
  int order(TimelineItem a, TimelineItem b) {
    final byDate = a.date == null || b.date == null
        ? 0
        : a.date!.compareTo(b.date!);
    if (byDate != 0) return byDate;
    // On one day: as they are told, and what is not told after.
    final told = (number[a.note.path] ?? 1 << 30).compareTo(
      number[b.note.path] ?? 1 << 30,
    );
    return told != 0
        ? told
        : a.note.name.toLowerCase().compareTo(b.note.name.toLowerCase());
  }

  return ProjectTimeline(
    project: project,
    calendars: calendars,
    notes: notes,
    dated: dated..sort(order),
    undated: undated..sort(order),
    manuscript: book,
    told: told,
    outOfOrder: outOfOrder..addAll(_outOfOrder(told)),
    fields: fields,
    names: names,
    happening: happening,
    story: story,
  );
}

Map<String, List<ProjectField>> _fieldsOf(List<ProjectTemplate> templates) => {
  for (final template in templates) ?template.type: template.declaration.fields,
};

/// The scenes that are not in the longest run of [told] that goes on in time.
///
/// So one scene told out of its time is one, whichever way it goes: a prologue
/// from years after does not make a flashback of all that follows it.
Set<String> _outOfOrder(List<ToldScene> told) {
  final scenes = [
    for (final scene in told)
      if (scene.item?.date case final date?)
        (path: scene.note!.path, date: date.at(null)),
  ];
  // The last scene of the best run of each length, and what is before each.
  final last = <int>[];
  final before = List.filled(scenes.length, -1);
  for (final (at, scene) in scenes.indexed) {
    var low = 0;
    var high = last.length;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (scenes[last[middle]].date.compareTo(scene.date) <= 0) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    if (low > 0) before[at] = last[low - 1];
    if (low == last.length) {
      last.add(at);
    } else {
      last[low] = at;
    }
  }
  final inOrder = <int>{};
  for (var at = last.lastOrNull ?? -1; at >= 0; at = before[at]) {
    inOrder.add(at);
  }
  return {
    for (final (at, scene) in scenes.indexed)
      if (!inOrder.contains(at)) scene.path,
  };
}

/// A place in the book: item `index` of `chapter`, counted with the scene that
/// goes there out of it.
typedef BookSpot = ({int chapter, int index});

/// The place right before [scene], or right [after] it, for [moved]; null for
/// a scene that is in no chapter yet.
BookSpot spotBeside(
  ManuscriptLine scene, {
  required ManuscriptLine? moved,
  required bool after,
}) {
  final index = after ? scene.index + 1 : scene.index;
  final under =
      moved != null && moved.chapter == scene.chapter && moved.index < index;
  return (chapter: scene.chapter, index: under ? index - 1 : index);
}

/// The place at the end of [chapter], for [moved].
BookSpot spotAtEnd(ManuscriptChapter chapter, {ManuscriptLine? moved}) => (
  chapter: chapter.index,
  index: chapter.lines.length - (moved?.chapter == chapter.index ? 1 : 0),
);

/// [text], a Manuscript, with the scene of [moved] at [spot]; with [link] added
/// there, for a scene that was in no chapter.
String withSceneAt(
  String text,
  BookSpot spot, {
  ManuscriptLine? moved,
  String link = '',
}) => moved == null
    ? cards.addCard(text, spot.chapter, link, index: spot.index, box: false)
    : cards.moveCard(
        text,
        fromColumn: moved.chapter,
        fromCard: moved.index,
        toColumn: spot.chapter,
        toIndex: spot.index,
      );
