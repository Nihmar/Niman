/// What the Convert dialog asks, and what each answer changes (#1548).
///
/// Pure: the sources and what the machine can do go in, and out come the
/// choices on offer, the ones made, and the ones that are kept consistent
/// whenever another changes — a book is not offered for a web page's or a
/// Markdown note's format, a result cannot go beside a file that is outside
/// the library.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/export/export_tree_pdf.dart' show onePdfMaxNotes;

/// The choices of one dialog.
@immutable
final class ConvertChoices {
  const new _({
    required this.sources,
    required this.pdfAvailable,
    required this.pageIsBook,
    required this.noteFormat,
    required this.pageFormat,
    required this.how,
    required this.split,
    required this.where,
    required this.folder,
  });

  /// The choices to start from for [sources].
  ///
  /// [pdfAvailable] says a print engine is there, so that many files can be
  /// made PDFs; one file can always be, drawn when there is none. A single
  /// web page is a book when [pageIsBook] says so.
  factory start(
    ConvertSources sources, {
    required bool pdfAvailable,
    bool pageIsBook = false,
  }) => ConvertChoices._(
    sources: sources,
    pdfAvailable: pdfAvailable,
    pageIsBook: pageIsBook,
    noteFormat: pdfAvailable || sources.isOneFile
        ? ConvertNoteFormat.pdf
        : ConvertNoteFormat.html,
    pageFormat: ConvertPageFormat.note,
    how: ConvertHow.file,
    split: ConvertSplit.chapters,
    where: sources.onlyNotes || sources.isEmpty
        ? ConvertWhere.outside
        : ConvertWhere.library,
    folder: sources.defaultFolder,
  )._fit();

  /// What is converted.
  final ConvertSources sources;

  /// Whether the machine has a print engine.
  final bool pdfAvailable;

  /// Whether the single web page is a book.
  final bool pageIsBook;

  /// What the notes become.
  final ConvertNoteFormat noteFormat;

  /// What the web pages become.
  final ConvertPageFormat pageFormat;

  /// How several notes come out; [ConvertHow.file] when not asked.
  final ConvertHow how;

  /// How a book is cut into notes.
  final ConvertSplit split;

  /// Where the results go.
  final ConvertWhere where;

  /// The library folder for [ConvertWhere.library], library-relative.
  final String folder;

  /// Whether there are notes.
  bool get hasNotes => sources.notes.isNotEmpty || sources.folders.isNotEmpty;

  /// Whether there are books.
  bool get hasBooks => sources.books.isNotEmpty;

  /// Whether there are web pages.
  bool get hasPages => sources.pages.isNotEmpty;

  /// How many kinds of source there are.
  int get kinds => (hasNotes ? 1 : 0) + (hasBooks ? 1 : 0) + (hasPages ? 1 : 0);

  /// Whether a PDF can be made: with an engine for any number of files, with
  /// none for one, which the app draws.
  bool get pdfOffered => pdfAvailable || sources.isOneFile;

  /// The formats a note can become, in the order shown.
  List<ConvertNoteFormat> get noteFormats => [
    ConvertNoteFormat.html,
    if (pdfOffered) ConvertNoteFormat.pdf,
    ConvertNoteFormat.epub,
    ConvertNoteFormat.markdown,
  ];

  /// The formats a web page can become, in the order shown.
  List<ConvertPageFormat> get pageFormats => [
    ConvertPageFormat.note,
    ConvertPageFormat.epub,
    if (pdfOffered) ConvertPageFormat.pdf,
  ];

  /// Whether the notes' format is asked.
  bool get asksNoteFormat => hasNotes;

  /// Whether the web pages' format is asked.
  bool get asksPageFormat => hasPages;

  /// Whether the books' format is shown: there is one, notes, so it is named
  /// only beside other kinds.
  bool get asksBookFormat => hasBooks && kinds > 1;

  /// Whether how the notes come out is asked: not for one note, and not
  /// beside books or pages, whose notes are loose files.
  bool get asksHow => sources.onlyNotes && !sources.isOneFile;

  /// The ways several notes can come out.
  List<ConvertHow> get hows => [
    ConvertHow.file,
    if (_bookOffered(noteFormat)) ConvertHow.book,
    ConvertHow.zip,
  ];

  /// Whether the notes can be one document in [format]: a PDF is laid out
  /// whole by the machine's browser, which takes only so many (#1457).
  bool _bookOffered(ConvertNoteFormat format) =>
      format == ConvertNoteFormat.epub ||
      (format == ConvertNoteFormat.pdf && sources.noteCount <= onePdfMaxNotes);

  /// Whether a book — or a page that is one, made into notes — is cut one way
  /// or the other.
  bool get asksSplit =>
      hasBooks ||
      (hasPages &&
          pageIsBook &&
          pageFormat == ConvertPageFormat.note &&
          sources.pages.length == 1);

  /// Whether every result is a note of the library.
  bool get allToNotes =>
      !hasNotes &&
      (hasBooks || hasPages) &&
      (!hasPages || pageFormat == ConvertPageFormat.note);

  /// Whether the results are separate files — loose, or notes — and not a zip
  /// or a book.
  bool get separate =>
      !sources.isOneFile && (how == ConvertHow.file || !asksHow);

  /// The places the results can go.
  List<ConvertWhere> get wheres => [
    if (!allToNotes) ConvertWhere.outside,
    ConvertWhere.library,
    if (_besideOffered) ConvertWhere.beside,
  ];

  // A note made Markdown beside itself is a copy and nothing more.
  bool get _besideOffered =>
      sources.allInLibrary &&
      (separate || allToNotes) &&
      !(hasNotes && noteFormat == ConvertNoteFormat.markdown);

  /// Whether the results can be made at all: something to convert, counted.
  bool get canConvert => !sources.counting && sources.fileCount > 0;

  /// These choices for [sources] once the folders are counted.
  ConvertChoices withSources(ConvertSources sources) => _with(sources: sources);

  /// These choices when it is known whether the single page is a book.
  ConvertChoices withPageIsBook({required bool isBook}) =>
      _with(pageIsBook: isBook);

  /// The notes made [format].
  ConvertChoices withNoteFormat(ConvertNoteFormat format) =>
      _with(noteFormat: format);

  /// The web pages made [format].
  ConvertChoices withPageFormat(ConvertPageFormat format) =>
      _with(pageFormat: format);

  /// The notes coming out [how].
  ConvertChoices withHow(ConvertHow how) => _with(how: how);

  /// The books cut [split].
  ConvertChoices withSplit(ConvertSplit split) => _with(split: split);

  /// The results going [where].
  ConvertChoices withWhere(ConvertWhere where) => _with(where: where);

  /// The results going into the library folder [folder].
  ConvertChoices withFolder(String folder) => _with(folder: folder);

  ConvertChoices _with({
    ConvertSources? sources,
    bool? pdfAvailable,
    bool? pageIsBook,
    ConvertNoteFormat? noteFormat,
    ConvertPageFormat? pageFormat,
    ConvertHow? how,
    ConvertSplit? split,
    ConvertWhere? where,
    String? folder,
  }) => ConvertChoices._(
    sources: sources ?? this.sources,
    pdfAvailable: pdfAvailable ?? this.pdfAvailable,
    pageIsBook: pageIsBook ?? this.pageIsBook,
    noteFormat: noteFormat ?? this.noteFormat,
    pageFormat: pageFormat ?? this.pageFormat,
    how: how ?? this.how,
    split: split ?? this.split,
    where: where ?? this.where,
    folder: folder ?? this.folder,
  )._fit();

  /// The same choices made consistent: each one that the others no longer
  /// allow gives way to the nearest that they do.
  ConvertChoices _fit() {
    var note = noteFormat;
    var page = pageFormat;
    if (!pdfOffered) {
      if (note == ConvertNoteFormat.pdf) note = ConvertNoteFormat.html;
      if (page == ConvertPageFormat.pdf) page = ConvertPageFormat.note;
    }
    var chosenHow = how;
    if (!sources.onlyNotes || sources.isOneFile) chosenHow = ConvertHow.file;
    if (chosenHow == ConvertHow.book && !_bookOffered(note)) {
      chosenHow = ConvertHow.file;
    }
    final fitted = ConvertChoices._(
      sources: sources,
      pdfAvailable: pdfAvailable,
      pageIsBook: pageIsBook,
      noteFormat: note,
      pageFormat: page,
      how: chosenHow,
      split: split,
      where: where,
      folder: folder,
    );
    final offered = fitted.wheres;
    if (offered.contains(where)) return fitted;
    final nearest =
        where == ConvertWhere.beside && offered.contains(ConvertWhere.outside)
        ? ConvertWhere.outside
        : ConvertWhere.library;
    return fitted._withWhereOnly(nearest);
  }

  ConvertChoices _withWhereOnly(ConvertWhere place) => ConvertChoices._(
    sources: sources,
    pdfAvailable: pdfAvailable,
    pageIsBook: pageIsBook,
    noteFormat: noteFormat,
    pageFormat: pageFormat,
    how: how,
    split: split,
    where: place,
    folder: folder,
  );
}
