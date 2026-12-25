/// The projects of a library, and the one a note belongs to (#1589).
///
/// A project is a folder that holds a note of `type: project`. A note belongs
/// to the nearest folder up its path that holds one, so a project inside
/// another — a book of a series — has its own notes.
library;

import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

/// The `type:` of the note that makes its folder a project.
const String projectNoteType = 'project';

/// The property of the project note that names its type.
const String projectTypeKey = 'project';

/// One project.
@immutable
final class Project {
  /// Creates the project of the note at [notePath].
  const new({required this.notePath, this.type});

  /// The library-relative path of its project note.
  final String notePath;

  /// The name of its type, a folder of templates; null when it says none.
  final String? type;

  /// Its folder, library-relative; empty for the library's own root.
  String get folder {
    final parent = p.posix.dirname(notePath);
    return parent == '.' ? '' : parent;
  }

  /// What it is called: the name of its note.
  String get name => p.posix.basenameWithoutExtension(notePath);

  @override
  bool operator ==(Object other) =>
      other is Project && other.notePath == notePath && other.type == type;

  @override
  int get hashCode => Object.hash(notePath, type);
}

/// Every project of a library, asked by path.
@immutable
final class LibraryProjects {
  /// The projects of the notes [found], leaving out those under
  /// [templateFolder]: the template of a project note says `type: project`
  /// too, and its folder is no project.
  ///
  /// Of two project notes in one folder the one named as the folder is meant,
  /// else the first by path.
  factory(Iterable<Project> found, {required String templateFolder}) {
    final byFolder = <String, Project>{};
    final sorted = found.toList()
      ..sort((a, b) => a.notePath.compareTo(b.notePath));
    for (final project in sorted) {
      if (templateFolder.isNotEmpty &&
          p.posix.isWithin(templateFolder, project.notePath)) {
        continue;
      }
      final folder = project.folder;
      final named = project.name == p.posix.basename(folder);
      if (named || !byFolder.containsKey(folder)) byFolder[folder] = project;
    }
    return LibraryProjects._(byFolder);
  }

  const new _(this._byFolder);

  /// A library with none.
  static const LibraryProjects none = LibraryProjects._({});

  final Map<String, Project> _byFolder;

  /// The projects, by the path of their folder.
  Iterable<Project> get all => _byFolder.values;

  /// The projects by name, each followed by the ones inside it, a step deeper.
  List<({Project project, int depth})> get nested {
    final inside = <String?, List<Project>>{};
    for (final project in all) {
      final outer = project.folder.isEmpty
          ? null
          : of(p.posix.dirname(project.folder));
      (inside[outer?.folder] ??= []).add(project);
    }
    final out = <({Project project, int depth})>[];
    void add(String? outer, int depth) {
      final projects = [...?inside[outer]]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      for (final project in projects) {
        out.add((project: project, depth: depth));
        add(project.folder, depth + 1);
      }
    }

    add(null, 0);
    return out;
  }

  /// Whether there is none.
  bool get isEmpty => _byFolder.isEmpty;

  /// The project the file or folder at [path] is in, or null. A folder that is
  /// a project is in itself.
  Project? of(String path) {
    if (_byFolder.isEmpty) return null;
    var folder = path == '.' ? '' : path;
    while (true) {
      if (_byFolder[folder] case final project?) return project;
      if (folder.isEmpty) return null;
      final parent = p.posix.dirname(folder);
      folder = parent == '.' ? '' : parent;
    }
  }
}
