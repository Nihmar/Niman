/// The projects of the open library, kept up to date with its index (#1590).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_notes.dart';

/// The `type:` of the note that holds a project's chapters.
const String manuscriptNoteType = 'manuscript';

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
  Future<void>? _running;
  bool _again = false;
  bool _disposed = false;

  /// The projects, as last read.
  LibraryProjects get projects => _projects;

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
      if (_disposed) return;
      final nothing = _loaded && _projects.isEmpty && read.isEmpty;
      _projects = read;
      _loaded = true;
      _notes.clear();
      _templates.clear();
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
      for (final template in await templatesOf(project)) ?template.type,
    };
    final projects = _projects;
    return [
      for (final note in await fields.typedNotes(kinds, folder: project.folder))
        if (projects.of(note.path) == project) note,
    ];
  }

  /// The templates of [project]'s type; none for one without a type.
  Future<List<ProjectTemplate>> templatesOf(Project project) {
    final type = project.type;
    if (type == null) return Future.value(const []);
    return _templates[type.toLowerCase()] ??= projectTemplates(session, type);
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_events.cancel());
    session.librarySettings.features.removeListener(_featuresChanged);
    super.dispose();
  }
}
