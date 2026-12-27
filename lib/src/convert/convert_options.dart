/// What the Convert dialog lets a person choose (#1548): one small enum for
/// each question.
library;

import 'package:niman/src/export/export_note.dart';

/// The kinds of file a conversion starts from.
enum ConvertKind {
  /// A Markdown note of the library.
  note,

  /// An EPUB book, in the library or outside it.
  book,

  /// A web page (`.html`, `.htm`, `.xhtml`), in the library or outside it.
  page,
}

/// What a note becomes.
enum ConvertNoteFormat {
  /// One self-contained HTML page.
  html,

  /// A PDF.
  pdf,

  /// An EPUB.
  epub,

  /// Markdown: the note's own bytes.
  markdown;

  /// The format the export engines know it as.
  ExportFormat get export => switch (this) {
    ConvertNoteFormat.html => ExportFormat.html,
    ConvertNoteFormat.pdf => ExportFormat.pdf,
    ConvertNoteFormat.epub => ExportFormat.epub,
    ConvertNoteFormat.markdown => ExportFormat.markdown,
  };
}

/// What a web page becomes.
enum ConvertPageFormat {
  /// A Markdown note, or notes when the page is a book.
  note,

  /// An EPUB file.
  epub,

  /// A PDF file.
  pdf,
}

/// How several notes come out.
enum ConvertHow {
  /// One file a note, loose.
  file,

  /// One document of them all: an EPUB book, a chapter a note, or a PDF
  /// (#1457).
  book,

  /// One zip.
  zip,
}

/// How a book, or a page that is a book, is cut into notes.
enum ConvertSplit {
  /// A folder with a note a chapter.
  chapters,

  /// One note of the whole book.
  oneNote,
}

/// Where the results go.
enum ConvertWhere {
  /// Outside the app, where the system's dialogs say.
  outside,

  /// A folder of the library.
  library,

  /// Next to the file each came from.
  beside,
}
