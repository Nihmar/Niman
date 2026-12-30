/// The book of a project, ready to be read or converted (#1594).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/projects/book_text.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_sections.dart' show sceneNoteType;
import 'package:niman/src/projects/projects_state.dart';

/// The key of the Manuscript that puts the names of the scenes in the book.
const String sceneTitlesKey = 'scene_titles';

/// A Manuscript, with what its scenes are.
@immutable
final class ProjectBook {
  const new _({
    required this.path,
    required this.project,
    required this.pieces,
    required this.titles,
    required this.loose,
    required this.gone,
    required this._root,
  });

  /// The Manuscript's note, library-relative.
  final String path;

  /// The project.
  final Project project;

  /// The book, in order.
  final List<BookPiece> pieces;

  /// Whether a scene opens with its name.
  final bool titles;

  /// The scenes of the project that are in no chapter, by name: not in the
  /// book.
  final List<String> loose;

  /// The lines of the Manuscript that name a note there is not, as written.
  final List<String> gone;

  final String _root;

  /// The text of the book, with the links written against the note at [at].
  Future<String> text({required String at, String front = ''}) {
    final job = (
      root: _root,
      at: at,
      front: front,
      pieces: pieces,
      titles: titles,
    );
    return runApart(() => bookTextOf(job));
  }

  /// The text of the book as a file of its own: written against the project
  /// note, with its title, its author, its cover.
  Future<String> file(LibrarySession session) async {
    final note = await session.ops!.readNote(project.notePath);
    return await text(at: project.notePath, front: bookFront(note));
  }
}

/// The frontmatter of the book of the project [note]: the note's own, said to
/// be a manuscript's, which is what cuts the file at its parts and chapters.
String bookFront(String note) {
  final block = frontmatterBlock(note)?.text;
  return setFrontmatterKey(
    block == null ? '---\n---\n' : '---\n$block\n---\n',
    'type',
    manuscriptNoteType,
  );
}

/// The book the Manuscript at [path] is; [text] is what its note holds, read
/// from the disk when null. Null for a note that is no Manuscript of a project.
Future<ProjectBook?> projectBookOf(
  ProjectsState state,
  String path, {
  String? text,
}) async {
  final session = state.session;
  final root = session.root;
  final ops = session.ops;
  final links = await session.linkSource;
  final project = state.projects.of(path);
  if (root == null || ops == null || links == null || project == null) {
    return null;
  }
  final source = text ?? await ops.readNote(path);
  final head = parseFrontmatter(source);
  if (head?.type != manuscriptNoteType) return null;
  final manuscript = await readManuscript(source);
  final found = await scenesOf(manuscript, path, links);
  final pieces = <BookPiece>[];
  var part = -1;
  void open(int to) {
    // A part with no chapter is in the book all the same.
    while (part < to) {
      part++;
      pieces.add((
        heading: '# ${manuscript.parts[part].name}',
        scene: null,
        title: '',
      ));
    }
  }

  for (final chapter in manuscript.chapters) {
    open(chapter.part);
    pieces.add((heading: '## ${chapter.name}', scene: null, title: ''));
    for (final line in chapter.scenes) {
      if (found[line]?.note case final note?) {
        pieces.add((
          heading: null,
          scene: note.path,
          title: note.name.replaceFirst(RegExp(r'\.md$'), ''),
        ));
      }
    }
  }
  open(manuscript.parts.length - 1);
  final inBook = {for (final note in found.values) ?note?.note.path};
  return ProjectBook._(
    path: path,
    project: project,
    pieces: pieces,
    titles: head?.fields[sceneTitlesKey]?.firstOrNull?.trim() == 'true',
    root: root,
    loose: [
      for (final note in await state.notesOf(project))
        if (note.type == sceneNoteType && !inBook.contains(note.path))
          note.name,
    ],
    gone: [
      for (final MapEntry(key: line, value: note) in found.entries)
        if (note == null) line.text,
    ],
  );
}

/// [projectBookOf] for a caller with no projects at hand, as a conversion.
Future<ProjectBook?> libraryBookOf(LibrarySession session, String path) async {
  if (!session.librarySettings.features.value.isOn(LibraryFeature.projects)) {
    return null;
  }
  final state = ProjectsState(session);
  try {
    await state.refresh();
    return await projectBookOf(state, path);
  } finally {
    state.dispose();
  }
}
