/// The projects of the open library, kept up to date with its index (#1590).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_kinds.dart';
import 'package:niman/src/projects/project_notes.dart';
import 'package:niman/src/projects/project_scenes.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/project_series.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_notes.dart';
import 'package:path/path.dart' as p;

/// The `type:` of the note that holds a project's chapters.
const String manuscriptNoteType = 'manuscript';

/// The kinds of note a project does not share with the ones that are part of
/// it.
const Set<String> ownNoteKinds = {
  projectNoteType,
  manuscriptNoteType,
  sceneNoteType,
};

/// Notes of one kind that name another: what they are called together, and the
/// property that says when one happens, lowercased; null for a kind that does
/// not.
typedef NamingNotes = ({String heading, String? day, List<TypedNote> notes});

typedef _Kinds = ({Map<String, String> headings, Map<String, String> days});

/// What every surface asks of the library's projects: which there are, which
/// one a path is in, the notes and the templates of one.
///
/// It reads the index again when the index changes, one read at a time: a
/// change that lands during a read is followed by one more read.
final class ProjectsState extends ChangeNotifier {
  /// The projects of the library [session] has open. The caller disposes it.
  new(this.session) {
    _events = session.events.listen((_) => unawaited(refresh()));
    session.librarySettings.features.addListener(_featuresChanged);
    unawaited(refresh());
  }

  /// The open library.
  final LibrarySession session;

  late final StreamSubscription<int> _events;
  LibraryProjects _projects = LibraryProjects.none;
  final Map<String, Future<List<TypedNote>>> _notes = {};
  final Map<String, Future<List<ProjectTemplate>>> _templates = {};
  final Map<String, List<ProjectTemplate>> _templatesRead = {};
  final Map<String, Future<Map<String, List<TypedNote>>>> _scenes = {};
  final Map<String, Future<Map<String, List<TypedNote>>>> _naming = {};
  final Map<String, Future<Map<String, ScenePlace>>> _places = {};
  final Map<String, Future<ProjectCalendars>> _calendars = {};
  Future<void>? _running;
  bool _again = false;
  bool _disposed = false;

  /// The projects, as last read.
  LibraryProjects get projects => _projects;

  /// Which of them is part of which (#1602).
  ProjectSeries get series => _series;
  ProjectSeries _series = ProjectSeries.none;

  /// Whether they were read at least once.
  bool get loaded => _loaded;
  bool _loaded = false;

  /// Whether the library has the feature on.
  bool get enabled =>
      session.librarySettings.features.value.isOn(LibraryFeature.projects);

  void _featuresChanged() => unawaited(refresh());

  /// Reads the projects again.
  Future<void> refresh() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _read().whenComplete(() => _running = null);
  }

  Future<void> _read() async {
    do {
      _again = false;
      final read = await libraryProjects(session);
      final series = await readProjectSeries(session, read);
      if (_disposed) return;
      final nothing = _loaded && _projects.isEmpty && read.isEmpty;
      _projects = read;
      _series = series;
      _loaded = true;
      _notes.clear();
      _templates.clear();
      _scenes.clear();
      _naming.clear();
      _places.clear();
      _calendars.clear();
      // A library with no project is told nothing by its every save.
      if (!nothing) notifyListeners();
    } while (_again);
  }

  /// The notes of [project] that are of one of its kinds, by path: those of
  /// its type's templates, the kinds the app knows, and the Manuscript. The
  /// notes of a project inside it are the other project's.
  Future<List<TypedNote>> notesOf(Project project) =>
      _notes[project.folder] ??= _readNotes(project);

  Future<List<TypedNote>> _readNotes(Project project) async {
    final fields = await session.fieldSource;
    if (fields == null) return const [];
    final kinds = {
      ...projectNoteKinds,
      manuscriptNoteType,
      projectNoteType,
      storyCalendarNoteType,
      for (final template in await templatesOf(project)) ?template.type,
    };
    final projects = _projects;
    // A project that is the whole library has the templates in it.
    final templates = await (await session.templateSource)?.folder ?? '';
    return [
      for (final note in await fields.typedNotes(kinds, folder: project.folder))
        if (projects.of(note.path) == project &&
            (templates.isEmpty || !p.posix.isWithin(templates, note.path)))
          note,
    ];
  }

  /// What [project] has from the ones it is part of (#1602): their notes of
  /// every kind but the scenes and the book, which are their own.
  Future<List<TypedNote>> sharedWith(Project project) async => [
    for (final it in _series.wholesOf(project))
      for (final note in await notesOf(it))
        if (!ownNoteKinds.contains(note.type)) note,
  ];

  /// The name of the project the file at [path] is in, when it is not
  /// [project].
  String? bookOf(Project project, String path) {
    final its = _projects.of(path);
    return its == project ? null : its?.name;
  }

  /// The notes a note of [project] can name: its own, and the shared ones.
  Future<List<TypedNote>> offeredIn(Project project) async => [
    ...await notesOf(project),
    ...await sharedWith(project),
  ];

  /// The templates of [project]'s type; none for one without a type.
  Future<List<ProjectTemplate>> templatesOf(Project project) {
    final type = project.type;
    if (type == null) return Future.value(const []);
    return _templates[type.toLowerCase()] ??= _readTemplates(type);
  }

  Future<List<ProjectTemplate>> _readTemplates(String type) async {
    final read = await projectTemplates(session, type);
    final before = _templatesRead[type.toLowerCase()];
    _templatesRead[type.toLowerCase()] = read;
    final same =
        before != null &&
        listEquals(
          [for (final it in before) (it.path, it.text)],
          [for (final it in read) (it.path, it.text)],
        );
    if (!same && !_disposed) notifyListeners();
    return read;
  }

  /// What the note at [path], of `type:` [type], is in its project, off what
  /// was read; null when it is in none, and until the type's templates are
  /// read, which is then told.
  ProjectNote? noteAt(String path, String? type) {
    final kind = type?.trim().toLowerCase() ?? '';
    final project = kind.isEmpty ? null : _projects.of(path);
    final projectType = project?.type;
    if (project == null || projectType == null) return null;
    // Read again after a change; what was read before serves meanwhile.
    unawaited(templatesOf(project));
    final templates = _templatesRead[projectType.toLowerCase()];
    return templates == null
        ? null
        : projectNoteAmong(templates, project: project, kind: kind);
  }

  /// The notes of [project], and of the ones that are part of it, that name the
  /// note at [path] in a property: a group for each kind, under its heading,
  /// with the property that says when one happens.
  Future<List<NamingNotes>> namingOf(Project project, String path) async =>
      _grouped(
        (await _namingIn(project))[path] ?? const [],
        await _kindsIn(project),
      );

  /// How many of what happens in [project] names each of its notes, by the
  /// note's path: under the heading of each kind, its number.
  Future<Map<String, List<(String, int)>>> happeningTo(Project project) async {
    final kinds = await _kindsIn(project);
    return {
      for (final MapEntry(key: path, value: notes) in (await _namingIn(
        project,
      )).entries)
        path: [
          for (final (:heading, :day, :notes) in _grouped(notes, kinds))
            if (day != null) (heading, notes.length),
        ],
    };
  }

  static List<NamingNotes> _grouped(List<TypedNote> notes, _Kinds kinds) => [
    for (final kind in {
      ...kinds.headings.keys,
      for (final note in notes) note.type,
    })
      if ([
            for (final note in notes)
              if (note.type == kind) note,
          ]
          case final its when its.isNotEmpty)
        (
          heading: kinds.headings[kind] ?? kind,
          day: kinds.days[kind],
          notes: its,
        ),
  ];

  /// What the kinds of [project] and of its parts are called, and their days.
  Future<_Kinds> _kindsIn(Project project) async {
    final headings = <String, String>{};
    final days = <String, String>{};
    for (final it in _series.withParts(project)) {
      final templates = await templatesOf(it);
      for (final MapEntry(:key, :value) in kindHeadings(
        it,
        templates,
      ).entries) {
        headings.putIfAbsent(key, () => value);
      }
      for (final MapEntry(:key, :value) in happeningFields(templates).entries) {
        days.putIfAbsent(key, value.key.toLowerCase);
      }
    }
    return (headings: headings, days: days);
  }

  /// The scenes of [project], and of the ones that are part of it, by the path
  /// of each note they name.
  Future<Map<String, List<TypedNote>>> scenesByNoteOf(Project project) =>
      _scenes[project.folder] ??= _namingIn(project).then(
        (named) => {
          for (final MapEntry(:key, :value) in named.entries)
            if ([
                  for (final note in value)
                    if (note.type == sceneNoteType) note,
                ]
                case final scenes when scenes.isNotEmpty)
              key: scenes,
        },
      );

  Future<Map<String, List<TypedNote>>> _namingIn(Project project) =>
      _naming[project.folder] ??= _readNaming(project);

  /// Where the scenes of [project] are in its Manuscript, by path (#1617).
  Future<Map<String, ScenePlace>> placesOf(Project project) =>
      _places[project.folder] ??= _readPlaces(project);

  Future<Map<String, ScenePlace>> _readPlaces(Project project) async {
    final links = await session.linkSource;
    if (links == null) return const {};
    try {
      final book = await manuscriptOf(project);
      if (book == null) return const {};
      return await scenePlaces(book.manuscript, book.path, links);
    } on Object {
      // The library is closing: there is nothing to say of it.
      return const {};
    }
  }

  /// The calendars the dates of [project] are read by (#1595).
  Future<ProjectCalendars> calendarsOf(Project project) =>
      _calendars[project.folder] ??= readProjectCalendars(this, project);

  /// The Manuscript of [project] as it is on the disk, and the path of its
  /// note; null for a project without one.
  Future<({String path, Manuscript manuscript})?> manuscriptOf(
    Project project,
  ) async {
    final book = (await notesOf(project))
        .where((note) => note.type == manuscriptNoteType)
        .firstOrNull;
    final ops = session.ops;
    if (book == null || ops == null) return null;
    try {
      final text = await ops.readNote(book.path);
      return (path: book.path, manuscript: await readManuscript(text));
    } on Object {
      // Gone since the index was read: the next read has it so.
      return null;
    }
  }

  Future<Map<String, List<TypedNote>>> _readNaming(Project project) async {
    final links = await session.linkSource;
    if (links == null) return const {};
    return await notesByNamed([
      for (final it in _series.withParts(project))
        for (final note in await notesOf(it))
          // A project and its book name their notes in words of their own.
          if (note.type != projectNoteType && note.type != manuscriptNoteType)
            note,
    ], links);
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_events.cancel());
    session.librarySettings.features.removeListener(_featuresChanged);
    super.dispose();
  }
}
