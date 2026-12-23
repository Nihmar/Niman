/// The writing of an HTML book converted to notes (#1294), on the isolate of
/// `html_convert_job.dart` — which hands a request with a [HtmlBookSplit] to
/// [convertHtmlBook].
///
/// Everything is written into a hidden folder beside where the book goes, as
/// the page's is, and moved in at the end with one rename: until then the
/// library holds nothing of the book, and a cancel or a failure deletes the
/// hidden folder and leaves it as it was.
///
/// - **A note a chapter** is a folder named after the book (`Dune`, or
///   `Dune 2` beside one): a note a chapter as planned
///   (`import/book/book_plan.dart`), `index.md`, and the pictures in the
///   book's own attachments folder, each named by its content.
/// - **One note** is that note, beside the other notes of the folder, and its
///   pictures in the library's attachments folder, as a capture keeps them.
library;

import 'dart:io';

import 'package:niman/src/import/book/book_move_in.dart';
import 'package:niman/src/import/html/book/html_book_note.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_job_steps.dart';
import 'package:niman/src/import/html/html_picture_sink.dart';
import 'package:niman/src/import/html/html_picture_store.dart';
import 'package:path/path.dart' as p;

/// Converts the book [request] names, telling [progress] how far it has got;
/// stopped as `convertHtml` is. [fetch] brings the web pictures.
///
/// Throws [HtmlRefused] for a file that is not a book it can convert.
Future<HtmlConverted> convertHtmlBook(
  HtmlConvertRequest request, {
  PictureFetcher? fetch,
  void Function(HtmlConvertProgress progress)? progress,
  Future<bool> Function()? mayFinish,
  bool Function()? stopped,
}) async {
  final staging = Directory(request.staging);
  final steps = HtmlJobSteps(stopped: stopped, progress: progress);
  final write = request.page.book == HtmlBookSplit.oneNote
      ? _writeOneNote
      : _writeChapters;
  try {
    return await withHtmlPictures(
      (store) => write(request, store, steps, () async {
        await steps.step();
        if (!(await mayFinish?.call() ?? true)) {
          throw const HtmlConvertStopped();
        }
      }),
      sink: StagedPictures(
        staging: request.staging,
        attachments: request.page.attachments,
      ),
      attachments: request.page.attachments,
      fetch: fetch,
    );
  } finally {
    if (staging.existsSync()) staging.deleteSync(recursive: true);
  }
}

/// The book as one note, beside the other notes of its folder. [ready] is
/// awaited before anything is moved into the library, and throws to stop.
Future<HtmlConverted> _writeOneNote(
  HtmlConvertRequest request,
  HtmlPictureStore store,
  HtmlJobSteps steps,
  Future<void> Function() ready,
) async {
  final note = await makeBookNote(request.page, store, steps);
  final name = '${note.stem}.md';
  _stage(request, name, note.text);
  await ready();
  final moved = await moveNoteIn(
    libraryRoot: request.libraryRoot,
    parent: request.page.parent,
    staging: request.staging,
    attachments: request.page.attachments,
    note: name,
  );
  return (
    made: moved.made,
    open: moved.made,
    notes: 1,
    pictures: store.length,
    inAttachments: moved.pictures,
  );
}

/// The book as a folder, a note a chapter and `index.md`.
Future<HtmlConverted> _writeChapters(
  HtmlConvertRequest request,
  HtmlPictureStore store,
  HtmlJobSteps steps,
  Future<void> Function() ready,
) async {
  final (:writer, :written, :pictures) = await readyHtmlBook(
    request.page,
    store,
    steps,
    oneNote: false,
  );
  final total = pictures + written.length + 1;
  var done = pictures;
  for (final note in written) {
    await steps.step();
    steps.report(done++, total, note.path);
    _stage(request, note.path, writer.chapter(note, written));
  }
  await steps.step();
  steps.report(done, total, 'index.md');
  _stage(request, 'index.md', writer.index(written, words: request.page.words));
  await ready();
  final made = moveFolderIn(
    libraryRoot: request.libraryRoot,
    parent: request.page.parent,
    staging: request.staging,
    title: writer.book.title,
  );
  return (
    made: made,
    open: '$made/index.md',
    notes: written.length,
    pictures: store.length,
    inAttachments: false,
  );
}

/// Writes [text] at [path] (`/`-separated) in the hidden folder.
void _stage(HtmlConvertRequest request, String path, String text) =>
    File(p.joinAll([request.staging, ...path.split('/')]))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
