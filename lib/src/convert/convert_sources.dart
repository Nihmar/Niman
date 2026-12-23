/// What a conversion starts from, by kind (#1548): the notes, the folders of
/// notes, the books, the web pages, and the files that have nothing to become.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_source.dart';
import 'package:path/path.dart' as p;

/// A row of the tree, or a file handed in: where it is and whether it is a
/// folder.
typedef ConvertPick = ({String path, bool isDir});

/// The sources of a conversion, sorted by what they are.
@immutable
final class ConvertSources {
  const new _({
    required this.notes,
    required this.folders,
    required this.books,
    required this.pages,
    required this.leftOut,
    required this.folderNotes,
  });

  /// The sources of the library-relative [picks] — a note, a folder, the
  /// library itself as '' — under the library at [root].
  ///
  /// A pick inside another pick's folder is that folder's already, and is
  /// dropped; a file that is not a note, a book or a page is named in
  /// [leftOut]; what a folder holds that is not a note is not.
  factory fromLibrary(List<ConvertPick> picks, {required String root}) {
    final folders = <String, ConvertSource>{};
    for (final pick in picks) {
      if (pick.isDir) {
        folders.putIfAbsent(
          pick.path,
          () => ConvertSource(
            kind: ConvertKind.note,
            path: pick.path,
            isFolder: true,
          ),
        );
      }
    }
    final folderPaths = folders.keys.toSet();
    final kept = [
      for (final entry in folders.entries)
        if (!_underAny(folderPaths, entry.key)) entry.value,
    ];
    final notes = <ConvertSource>[];
    final books = <ConvertSource>[];
    final pages = <ConvertSource>[];
    final leftOut = <String>[];
    for (final pick in picks) {
      if (pick.isDir) continue;
      if (_underAny(folderPaths, pick.path)) continue;
      final kind = convertKindOf(pick.path);
      switch (kind) {
        case ConvertKind.note:
          notes.add(ConvertSource(kind: kind!, path: pick.path));
        case ConvertKind.book:
          books.add(ConvertSource(kind: kind!, path: p.join(root, pick.path)));
        case ConvertKind.page:
          pages.add(ConvertSource(kind: kind!, path: p.join(root, pick.path)));
        case null:
          leftOut.add(p.posix.basename(pick.path));
      }
    }
    return ConvertSources._(
      notes: notes,
      folders: kept,
      books: books,
      pages: pages,
      leftOut: leftOut,
      folderNotes: kept.isEmpty ? 0 : null,
    );
  }

  /// The sources of the absolute [files], which a drop, a share or a picker
  /// handed in; those under [root], the open library's, are in it.
  ///
  /// A note outside the library has nothing to become: the engines read the
  /// notes of the library.
  ///
  /// A single file is told by its [name] when its path does not say — a share's
  /// cache copy — and, past that, by [kind], what the caller found it to be.
  factory fromFiles(
    List<String> files, {
    String? root,
    String? name,
    ConvertKind? kind,
  }) {
    final books = <ConvertSource>[];
    final pages = <ConvertSource>[];
    final leftOut = <String>[];
    for (final file in files) {
      final inLibrary = root != null && p.isWithin(root, file);
      final named = files.length == 1 ? name : null;
      final found =
          convertKindOf(file) ??
          (named == null ? null : convertKindOf(named)) ??
          (files.length == 1 ? kind : null);
      final parent = inLibrary
          ? _parentOf(p.posix.joinAll(p.split(p.relative(file, from: root))))
          : null;
      switch (found) {
        case ConvertKind.book:
          books.add(
            ConvertSource(
              kind: found!,
              path: file,
              inLibrary: inLibrary,
              name: named,
              parent: parent,
            ),
          );
        case ConvertKind.page:
          pages.add(
            ConvertSource(
              kind: found!,
              path: file,
              inLibrary: inLibrary,
              name: named,
              parent: parent,
            ),
          );
        case ConvertKind.note:
        case null:
          leftOut.add(named ?? p.basename(file));
      }
    }
    return ConvertSources._(
      notes: const [],
      folders: const [],
      books: books,
      pages: pages,
      leftOut: leftOut,
      folderNotes: 0,
    );
  }

  /// The notes picked one by one, library-relative.
  final List<ConvertSource> notes;

  /// The folders picked, whole, and not inside one another; the library is
  /// the one with path ''.
  final List<ConvertSource> folders;

  /// The books.
  final List<ConvertSource> books;

  /// The web pages.
  final List<ConvertSource> pages;

  /// The names of the files that have nothing to become.
  final List<String> leftOut;

  /// How many notes the folders hold; null until they are counted
  /// ([withFolderNotes]).
  final int? folderNotes;

  /// The same sources, the folders holding [count] notes.
  ConvertSources withFolderNotes(int count) => ConvertSources._(
    notes: notes,
    folders: folders,
    books: books,
    pages: pages,
    leftOut: leftOut,
    folderNotes: count,
  );

  /// Whether the folders still have to be counted.
  bool get counting => folderNotes == null;

  /// How many notes will be converted; 0 while [counting].
  int get noteCount => notes.length + (folderNotes ?? 0);

  /// How many files will be made, once everything is counted.
  int get fileCount => noteCount + books.length + pages.length;

  /// Whether the whole library is one of the sources.
  bool get isLibrary => folders.any((folder) => folder.path.isEmpty);

  /// Whether nothing at all can be converted.
  bool get isEmpty =>
      notes.isEmpty && folders.isEmpty && books.isEmpty && pages.isEmpty;

  /// Whether the sources are notes and nothing else.
  bool get onlyNotes =>
      (notes.isNotEmpty || folders.isNotEmpty) &&
      books.isEmpty &&
      pages.isEmpty;

  /// Whether the sources are one file that a single export takes: a note, or
  /// a web page — not a folder, which is made as many notes.
  bool get isOneFile =>
      folders.isEmpty && notes.length + books.length + pages.length == 1;

  /// Whether the notes are those of one folder, or of the library: they are
  /// converted under its name, where a selection has none.
  bool get isOneFolder => notes.isEmpty && folders.length == 1;

  /// Whether every source is in the open library, so that a result can go
  /// beside it.
  bool get allInLibrary =>
      !isEmpty &&
      books.every((book) => book.inLibrary) &&
      pages.every((page) => page.inLibrary);

  /// The library folder results go into to start with: where the first
  /// source is, as the dialogs it replaces started.
  String get defaultFolder {
    final first = notes.isNotEmpty
        ? notes.first.path
        : folders.isNotEmpty
        ? folders.first.path
        : null;
    if (first != null) return _parentOf(first);
    // A book or a page in the library goes beside it, where it was put.
    for (final file in [...books, ...pages]) {
      final parent = file.parent;
      if (parent != null) return parent;
    }
    return '';
  }

  static String _parentOf(String path) {
    final parent = p.posix.dirname(path);
    return parent == '.' ? '' : parent;
  }

  /// The folders and notes together, library-relative: the paths a
  /// conversion walks.
  List<String> get notePaths => [
    for (final folder in folders) folder.path,
    for (final note in notes) note.path,
  ];

  /// Whether [path] is inside one of [folders], at any depth: the root ('')
  /// holds every path but itself.
  static bool _underAny(Set<String> folders, String path) {
    if (path.isEmpty) return false;
    if (folders.contains('')) return true;
    for (var cut = path.lastIndexOf('/'); cut > 0;) {
      if (folders.contains(path.substring(0, cut))) return true;
      cut = path.lastIndexOf('/', cut - 1);
    }
    return false;
  }
}
