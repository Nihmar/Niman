/// The dates the notes of a project write (#1595), and the calendars that say
/// what they are.
library;

import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// A date a note writes: `field` is the property, `written` its value, and
/// `date` the day it is, null when it is none.
typedef StoryDated = ({
  TypedNote note,
  ProjectField field,
  String written,
  StoryDate? date,
});

/// The dates [notes] write: in the fields [templates] declare as the story's,
/// and in the calendars, which say the day they start on.
List<StoryDated> storyDatesOf(
  List<TypedNote> notes,
  List<ProjectTemplate> templates,
) {
  final fields = {
    for (final template in templates)
      ?template.type: [
        for (final field in template.declaration.fields)
          if (field.kind == ProjectFieldKind.storyDate) field,
      ],
    storyCalendarNoteType: [
      ProjectField(
        key: calendarDayOneKey,
        label: AppStrings.storyFirstDay,
        kind: ProjectFieldKind.storyDate,
      ),
    ],
  };
  return [
    for (final note in notes)
      for (final field in fields[note.type] ?? const <ProjectField>[])
        if (note.first(field.key.toLowerCase()) case final written?)
          (
            note: note,
            field: field,
            written: written,
            date: StoryDate.tryParse(written),
          ),
  ];
}

/// Reads the calendars of [project] off its notes, and off those of the project
/// it is part of: that one's main calendar is its own when it names none.
Future<ProjectCalendars> readProjectCalendars(
  ProjectsState state,
  Project project,
) async {
  final notes = await state.notesOf(project);
  final whole = state.series.of(project);
  final theirs = whole == null ? null : await state.calendarsOf(whole);
  final ops = state.session.ops;
  final named = notes
      .where((note) => note.path == project.notePath)
      .firstOrNull
      ?.first(projectCalendarKey);
  final main = named == null
      ? null
      : await _named(
          named,
          project,
          await state.offeredIn(project),
          await state.session.linkSource,
        );
  final paths = {
    ?main,
    for (final note in notes)
      if (note.type == storyCalendarNoteType) note.path,
  };
  final read = <String, StoryCalendar>{};
  for (final path in paths) {
    try {
      read[path] = StoryCalendar.read(
        await ops!.readNote(path),
        path: path,
        name: p.posix.basenameWithoutExtension(path),
      );
    } on Object {
      // Gone since the index was read: the next read has it so.
    }
  }
  final dated = storyDatesOf(notes, await state.templatesOf(project))
    ..sort((a, b) => b.note.row.modified.compareTo(a.note.row.modified));
  final first = main == null ? theirs?.main : read[main];
  // One with a month to put right counts no day: until it does, the dates are
  // read by the real one.
  final counted = first != null && first.counts
      ? first
      : const StoryCalendar.real();
  return ProjectCalendars(
    main: counted,
    others: [
      for (final calendar in read.values)
        if (calendar != first) calendar,
      // They say the day they start on in the main calendar of the series.
      if (counted.path == theirs?.main.path) ...?theirs?.others,
    ],
    named: main ?? theirs?.named,
    inherited: main == null && theirs != null,
    near:
        dated
            .where((it) => it.note.type != storyCalendarNoteType)
            .map((it) => it.date)
            .nonNulls
            .firstOrNull ??
        theirs?.near,
  );
}

/// The path of the calendar [written] names: a link to it, or its name.
Future<String?> _named(
  String written,
  Project project,
  List<TypedNote> notes,
  QueryResolver? links,
) async {
  final link = wholeLinkOf(written);
  if (link == null) {
    return notes
        .where((note) => note.type == storyCalendarNoteType)
        .where((note) => note.name.toLowerCase() == written.toLowerCase())
        .firstOrNull
        ?.path;
  }
  final query = linkQueryOf(link, project.notePath);
  if (query == null || links == null) return null;
  final found = (await links.resolveQueries([query]))[query];
  return found is ResolvedNote ? found.note.path : null;
}
