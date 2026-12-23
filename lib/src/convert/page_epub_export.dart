/// A web page built into an EPUB file directly, off the UI isolate: the page
/// is converted to its note and that note is built into its book in one
/// worker, without its text or pictures crossing the UI isolate between them.
library;

import 'package:niman/src/convert/convert_todo_sources.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/import/html/html_convert_types.dart';

/// Builds [page] as an EPUB file, answering its payload — named from the note
/// the page becomes — or null when [isCancelled] stopped it.
///
/// `onProgress` hears the page's conversion as its current step and a
/// fraction, 0..1 of the first half of the build. [todoBlocks] resolves any
/// `todo` fences the page's note carries, back on the isolate that called
/// this; null leaves them as source. [language] is the book's language and
/// [kanban] adds a board's style.
typedef PageEpubExport = Future<ExportPayload?> Function({
  required HtmlPageRequest page,
  required String language,
  required bool kanban,
  required bool Function() isCancelled,
  required ConvertTodoSources? todoBlocks,
  required void Function(String what, double? part) onProgress,
});
