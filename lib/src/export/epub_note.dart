/// One note as an EPUB (#303): a book of its chapters — one, or as many as
/// its headings say (`epub_note_chapters.dart`) — its pictures inside the
/// container.
///
/// The page is the exported page the other formats use — `NoteHtml` for
/// the body, `MathSvg` for the formulas — wrapped in the XHTML an EPUB
/// chapter must be and packaged with [EpubBook]. A link out has nothing
/// to point at, exactly as on a page exported on its own.
library;

import 'dart:isolate';

import 'package:meta/meta.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/export/epub_book.dart';
import 'package:niman/src/export/epub_note_writer.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/export/whiteboard_pictures.dart';
import 'package:niman/src/links/held_pictures.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:path/path.dart' as p;

export 'package:niman/src/export/epub_note_writer.dart'
    show EpubExportCancelled, EpubExportFailed;

const AppLogger _log = AppLogger(name: 'export');

/// The note at [path] (relative to [root]) as an EPUB payload.
///
/// What only the UI isolate can do happens here — resolving the cover and
/// the pictures against the link index ([linkSource]) — and the container is
/// made on a background isolate (#1305), in memory: the pictures are read and
/// stored and the page typeset and cut into chapters there, never here.
///
/// [held] are the pictures of a note that is on no disk (a web page made a
/// book, #1548): they are its only ones, and [root] and [linkSource] are not
/// looked in. The export spends them.
///
/// [isCancelled] is asked before the pictures are resolved and again while
/// the container is made, at the stages a stop can land between — before the
/// book, between its pictures, after the page is built — and answers with
/// [EpubExportCancelled] rather than a file.
/// [todoBlocks] are the lists the note's `todo` fences are at this moment
/// (#1152). [writerProbe] is told, by a test, which isolate writes.
Future<ExportPayload> exportNoteEpub({
  required String text,
  required String title,
  required String path,
  required String root,
  required String language,
  LinkSource? linkSource,
  WhiteboardPictures? whiteboards,
  HeldPictures? held,
  bool Function()? isCancelled,
  PrintedTodoBlocks todoBlocks = const <String, PrintedTodoBlock>{},
  bool kanban = false,
  @visibleForTesting SendPort? writerProbe,
}) async {
  if (isCancelled?.call() ?? false) throw const EpubExportCancelled();
  final coverTarget = epubMetadataOf(text).cover;
  final cover = coverTarget == null
      ? null
      : await ExportSources.picturePath(
          target: coverTarget,
          notePath: p.join(root, path),
          root: root,
          linkSource: linkSource,
          whiteboards: whiteboards,
          held: held,
        );
  if (isCancelled?.call() ?? false) throw const EpubExportCancelled();
  final pictures = await ExportSources.imagePaths(
    text: text,
    notePath: p.join(root, path),
    root: root,
    linkSource: linkSource,
    whiteboards: whiteboards,
    held: held,
  );
  final written = await writeNoteEpubInBackground(
    (
      text: text,
      title: title,
      libraryPath: path,
      language: language,
      cover: cover,
      pictures: pictures,
      held: held,
      todoBlocks: todoBlocks,
      kanban: kanban,
    ),
    isCancelled: isCancelled,
    probe: writerProbe,
  );
  // A diagnostic for a formula that never shows (#303): what the chapter
  // written into the container carries.
  _log.info(
    'epub "$title": ${written.formulas} formulas drawn, '
    '${written.sources} left as source',
  );
  if (isCancelled?.call() ?? false) throw const EpubExportCancelled();
  return (
    name: '${p.basenameWithoutExtension(path)}.epub',
    bytes: written.bytes.materialize().asUint8List(),
    mimeType: 'application/epub+zip',
  );
}
