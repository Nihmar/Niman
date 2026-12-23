/// What a conversion is, once the choices are made (#1548): a list of jobs,
/// each for one engine. Plain data; the run turns each into work.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/convert/convert_choices.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_source.dart';
import 'package:path/path.dart' as p;

/// One job of a conversion.
@immutable
sealed class ConvertSpec {
  const new();

  /// How many files it makes, as far as the choices know.
  int get files;
}

/// One note, exported by itself: asked where it goes with the system's
/// dialogs, or written into a folder of the library.
final class OneNoteSpec extends ConvertSpec {
  /// Makes the note at [path] a [format] file.
  const new({
    required this.path,
    required this.format,
    required this.where,
    required this.folder,
  });

  /// The note, library-relative.
  final String path;

  /// What it becomes.
  final ConvertNoteFormat format;

  /// Where the file goes; for [ConvertWhere.beside] it is [folder].
  final ConvertWhere where;

  /// The library folder for [ConvertWhere.library] and [ConvertWhere.beside].
  final String folder;

  @override
  int get files => 1;
}

/// Where the notes of several jobs are, and what they are called.
mixin ConvertTreeScope {
  /// The folder walked, library-relative; '' is the library.
  String get dir;

  /// The notes and folders converted, library-relative, or null for all of
  /// [dir].
  List<String>? get paths;

  /// What the folder, zip or book is called.
  String get name;

  /// How many notes it holds, as counted.
  int get notes;
}

/// Several notes made into one loose file each.
final class LooseNotesSpec extends ConvertSpec with ConvertTreeScope {
  /// Makes the notes of [dir], or [paths], [format] files.
  const new({
    required this.format,
    required this.dir,
    required this.paths,
    required this.name,
    required this.ownFolder,
    required this.notes,
    required this.where,
    required this.folder,
  });

  /// What each becomes.
  final ConvertNoteFormat format;
  @override
  final String dir;
  @override
  final List<String>? paths;
  @override
  final String name;
  @override
  final int notes;

  /// Whether the files get a new folder named [name] where they go: those of
  /// a folder or of the library do, and those of a selection, which has no
  /// name of its own, go straight into the place picked.
  final bool ownFolder;

  /// Where the files go: [ConvertWhere.library] in [folder],
  /// [ConvertWhere.outside] at a place picked, and [ConvertWhere.beside] each
  /// next to its note.
  final ConvertWhere where;

  /// The library folder for [ConvertWhere.library].
  final String folder;

  @override
  int get files => notes;
}

/// Several notes made one zip, or one book.
final class TreeSpec extends ConvertSpec with ConvertTreeScope {
  /// Makes the notes of [dir], or [paths], a zip of [format] files — an EPUB
  /// book when [book].
  const new({
    required this.format,
    required this.book,
    required this.dir,
    required this.paths,
    required this.name,
    required this.notes,
    required this.where,
    required this.folder,
  });

  /// What the notes become inside a zip; EPUB for a book.
  final ConvertNoteFormat format;

  /// Whether it is one EPUB book.
  final bool book;
  @override
  final String dir;
  @override
  final List<String>? paths;
  @override
  final String name;
  @override
  final int notes;

  /// Where the file goes.
  final ConvertWhere where;

  /// The library folder for [ConvertWhere.library].
  final String folder;

  @override
  int get files => 1;
}

/// A book made into notes.
final class BookSpec extends ConvertSpec {
  /// Makes [source] notes, in the library folder [parent].
  const new({required this.source, required this.split, required this.parent});

  /// The book.
  final ConvertSource source;

  /// A note a chapter, or one note.
  final ConvertSplit split;

  /// The library folder the notes go in.
  final String parent;

  @override
  int get files => 1;
}

/// A web page made into notes: one note, or a book's chapters.
final class PageNotesSpec extends ConvertSpec {
  /// Makes [source] a note in the library folder [parent]; [split] says how a
  /// page that is a book is cut, null for a page as an article.
  const new({required this.source, required this.split, required this.parent});

  /// The page.
  final ConvertSource source;

  /// How a book is cut; null for a page converted as a page.
  final ConvertSplit? split;

  /// The library folder the note goes in.
  final String parent;

  @override
  int get files => 1;
}

/// A web page made an EPUB or a PDF file.
final class PageFileSpec extends ConvertSpec {
  /// Makes [source] a [format] file.
  const new({
    required this.source,
    required this.format,
    required this.where,
    required this.folder,
    required this.oneOfSeveral,
    required this.asBook,
  });

  /// The page.
  final ConvertSource source;

  /// Whether the page is read as a book, which an EPUB or a PDF makes one
  /// note of.
  final bool asBook;

  /// EPUB or PDF.
  final ConvertNoteFormat format;

  /// Where the file goes.
  final ConvertWhere where;

  /// The library folder for [ConvertWhere.library] and
  /// [ConvertWhere.beside].
  final String folder;

  /// Whether the file is one of several: outside the app they go in the one
  /// folder picked for the run rather than each being asked for.
  final bool oneOfSeveral;

  @override
  int get files => 1;
}

/// Makes the jobs of a set of choices.
abstract final class ConvertSpecs {
  /// The jobs of [choices] for the library at [root].
  ///
  /// [libraryName] and [selectionName] name what the notes' folder, zip or
  /// book is called when it is the library, or a selection of several things.
  static List<ConvertSpec> of(
    ConvertChoices choices, {
    required String root,
    required String libraryName,
    required String selectionName,
  }) {
    final sources = choices.sources;
    final specs = <ConvertSpec>[];
    if (choices.hasNotes) {
      specs.add(_notes(choices, libraryName, selectionName));
    }
    for (final book in sources.books) {
      specs.add(
        BookSpec(
          source: book,
          split: choices.split,
          parent: _parent(choices, book, root),
        ),
      );
    }
    final several = sources.pages.length > 1;
    for (final page in sources.pages) {
      switch (choices.pageFormat) {
        case ConvertPageFormat.note:
          specs.add(
            PageNotesSpec(
              source: page,
              split: several || !choices.pageIsBook ? null : choices.split,
              parent: _parent(choices, page, root),
            ),
          );
        case ConvertPageFormat.epub:
        case ConvertPageFormat.pdf:
          specs.add(
            PageFileSpec(
              source: page,
              format: choices.pageFormat == ConvertPageFormat.epub
                  ? ConvertNoteFormat.epub
                  : ConvertNoteFormat.pdf,
              where: choices.where,
              folder: choices.where == ConvertWhere.beside
                  ? _parent(choices, page, root)
                  : choices.folder,
              oneOfSeveral: several,
              asBook: !several && choices.pageIsBook,
            ),
          );
      }
    }
    return specs;
  }

  static ConvertSpec _notes(
    ConvertChoices choices,
    String libraryName,
    String selectionName,
  ) {
    final sources = choices.sources;
    final format = choices.noteFormat;
    if (sources.isOneFile) {
      final path = sources.notes.single.path;
      return OneNoteSpec(
        path: path,
        format: format,
        where: choices.where,
        folder: choices.where == ConvertWhere.beside
            ? sources.defaultFolder
            : choices.folder,
      );
    }
    // A folder alone is walked whole; anything else is a selection.
    final whole = sources.isOneFolder;
    final dir = whole ? sources.folders.single.path : '';
    final paths = whole ? null : sources.notePaths;
    final name = whole
        ? (dir.isEmpty ? libraryName : p.posix.basename(dir))
        : selectionName;
    final how = choices.asksHow ? choices.how : ConvertHow.file;
    if (how == ConvertHow.file) {
      return LooseNotesSpec(
        format: format,
        dir: dir,
        paths: paths,
        name: name,
        ownFolder: whole,
        notes: sources.noteCount,
        where: choices.where,
        folder: choices.folder,
      );
    }
    return TreeSpec(
      format: how == ConvertHow.book ? ConvertNoteFormat.epub : format,
      book: how == ConvertHow.book,
      dir: dir,
      paths: paths,
      name: name,
      notes: sources.noteCount,
      where: choices.where,
      folder: choices.folder,
    );
  }

  /// The library folder a book's or page's notes go in: its own, beside it.
  static String _parent(
    ConvertChoices choices,
    ConvertSource file,
    String root,
  ) {
    if (choices.where != ConvertWhere.beside) return choices.folder;
    final relative = p.relative(p.dirname(file.path), from: root);
    return relative == '.' ? '' : p.split(relative).join('/');
  }
}
