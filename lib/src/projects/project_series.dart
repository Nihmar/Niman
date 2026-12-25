/// The projects that are part of another (#1602): the books of a series.
///
/// A project says which one it is part of in its note, `part_of: "[[…]]"`. It
/// is part of one at most, which can be part of another.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/comic/natural_order.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/property_links.dart' show wholeLinkOf;
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/projects/library_projects.dart';

/// The property of a project note that names the project it is part of.
const String projectPartOfKey = 'part_of';

/// Which project each project of a library is part of.
@immutable
final class ProjectSeries {
  /// The projects by the one each says it is part of; null for one that names
  /// no project. Those that go round in a loop are part of none.
  factory(Map<Project, Project?> written) {
    bool loops(Project from) {
      final seen = <Project>{};
      Project? at = from;
      while (at != null && seen.add(at)) {
        at = written[at];
        if (at == from) return true;
      }
      return false;
    }

    final series = <Project, Project>{};
    final misplaced = <Project>{};
    for (final MapEntry(key: part, value: whole) in written.entries) {
      if (whole == null || loops(part)) {
        misplaced.add(part);
      } else {
        series[part] = whole;
      }
    }
    return ProjectSeries._(series, misplaced);
  }

  const new _(this._series, this._misplaced);

  /// Projects that are part of nothing.
  static const ProjectSeries none = ProjectSeries._({}, {});

  final Map<Project, Project> _series;
  final Set<Project> _misplaced;

  /// The project [part] is part of; null for none.
  Project? of(Project part) => _series[part];

  /// The project [part] is part of, the one that is part of, and so on.
  List<Project> wholesOf(Project part) => switch (of(part)) {
    final whole? => [whole, ...wholesOf(whole)],
    null => const [],
  };

  /// The projects that are part of [whole], in the order of their names.
  List<Project> partsOf(Project whole) => [
    for (final MapEntry(key: part, value: it) in _series.entries)
      if (it == whole) part,
  ]..sort((a, b) => compareNatural(a.name, b.name));

  /// [whole], then the projects that are part of it, each followed by its own.
  List<Project> withParts(Project whole) => [
    whole,
    for (final part in partsOf(whole)) ...withParts(part),
  ];

  /// Whether what [project] says it is part of is no project, or a loop.
  bool isMisplaced(Project project) => _misplaced.contains(project);
}

/// Reads which of [projects] is part of which.
Future<ProjectSeries> readProjectSeries(
  LibrarySession session,
  LibraryProjects projects,
) async {
  final byNote = {
    for (final project in projects.all) project.notePath: project,
  };
  final written = <Project, String>{};
  if (byNote.isNotEmpty) {
    final values = await (await session.fieldSource)?.fieldValues(
      projectPartOfKey,
    );
    for (final (:note, :value) in values ?? const <Never>[]) {
      // It is part of one: the first it names.
      if (byNote[note.path] case final project? when value.trim().isNotEmpty) {
        written[project] ??= value.trim();
      }
    }
  }
  if (written.isEmpty) return ProjectSeries.none;
  final asked = {
    for (final MapEntry(key: project, :value) in written.entries)
      if (wholeLinkOf(value) case final link?)
        project: linkQueryOf(link, project.notePath),
  };
  final found = await (await session.linkSource)?.resolveQueries([
    ...asked.values.nonNulls,
  ]);
  return ProjectSeries({
    for (final MapEntry(key: project, :value) in written.entries)
      project: asked.containsKey(project)
          ? switch (found?[asked[project]]) {
              ResolvedNote(:final note) => byNote[note.path],
              _ => null,
            }
          : projects.all
                .where((it) => it.name.toLowerCase() == value.toLowerCase())
                .firstOrNull,
  });
}
