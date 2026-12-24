import 'package:flutter/material.dart';

/// The families of files the app tells apart by their icon.
///
/// Each has the outline glyph rows wear, and the filled one of a row that
/// says which file is current: a filled icon is a state that is on.
enum FileFamily {
  /// A Markdown note.
  note(Icons.description_outlined, Icons.description),

  /// Plain text.
  text(Icons.notes_outlined, Icons.notes),

  /// The task list: `todo.txt` and `done.txt`.
  todo(Icons.checklist_outlined, Icons.checklist),

  /// The events: `calendar.txt`.
  calendar(Icons.event_outlined, Icons.event),

  /// A web page.
  web(Icons.language_outlined, Icons.language),

  /// An EPUB book: closed, for the open one is a comic's.
  book(Icons.book_outlined, Icons.book),

  /// A PDF.
  pdf(Icons.picture_as_pdf_outlined, Icons.picture_as_pdf),

  /// A comic archive (`comicExtensions`, #1420).
  comic(Icons.auto_stories_outlined, Icons.auto_stories),

  /// A picture.
  image(Icons.image_outlined, Icons.image),

  /// A sound.
  audio(Icons.audiotrack_outlined, Icons.audiotrack),

  /// A video.
  video(Icons.movie_outlined, Icons.movie),

  /// A compressed archive: a box, for the zipped folder reads as a folder.
  archive(Icons.inventory_2_outlined, Icons.inventory_2),

  /// A spreadsheet or a table of values.
  table(Icons.table_chart_outlined, Icons.table_chart),

  /// Source code or structured data.
  code(Icons.code_outlined, Icons.code),

  /// A word processor's document.
  document(Icons.article_outlined, Icons.article),

  /// A whiteboard: a JSON Canvas file (`.canvas`).
  whiteboard(Icons.dashboard_outlined, Icons.dashboard),

  /// A presentation.
  slides(Icons.slideshow_outlined, Icons.slideshow),

  /// Anything else.
  other(Icons.insert_drive_file_outlined, Icons.insert_drive_file);

  new(this.outline, this.filled);

  /// The glyph a row wears.
  final IconData outline;

  /// The glyph of the current file's row.
  final IconData filled;
}
