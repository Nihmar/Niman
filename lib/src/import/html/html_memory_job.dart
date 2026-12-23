/// An HTML page converted to one note in memory (#1548), on its own isolate:
/// what a page made an EPUB or a PDF is built from. The page is read and
/// written as a note of the library is, and nothing is written to a disk.
library;

import 'package:niman/src/import/html/book/html_book_note.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_job_steps.dart';
import 'package:niman/src/import/html/html_page_note.dart';
import 'package:niman/src/import/html/html_picture_sink.dart';
import 'package:niman/src/import/html/html_picture_store.dart';
import 'package:niman/src/links/held_pictures.dart';

/// A page converted to a note that is on no disk: the name its file would
/// have (`Dune review.md`), its text, and its pictures.
typedef HtmlNoteInMemory = ({String path, String text, HeldPictures pictures});

/// Converts the page [request] names, telling [progress] how far it has got;
/// a page that is a book is one note, however [request] says it is cut.
/// [fetch] brings the web pictures; null downloads them as a capture does.
///
/// Stopped as `convertHtml` is, with nothing to clean up. Throws
/// `HtmlRefused` for a file it cannot convert.
Future<HtmlNoteInMemory> convertHtmlInMemory(
  HtmlPageRequest request, {
  PictureFetcher? fetch,
  void Function(HtmlConvertProgress progress)? progress,
  bool Function()? stopped,
}) {
  final steps = HtmlJobSteps(stopped: stopped, progress: progress);
  final sink = PicturesInMemory(attachments: request.attachments);
  return withHtmlPictures(
    (store) async {
      final make = request.book == null ? makePageNote : makeBookNote;
      final note = await make(request, store, steps);
      await steps.step();
      return (path: '${note.stem}.md', text: note.text, pictures: sink.held);
    },
    sink: sink,
    attachments: request.attachments,
    fetch: fetch,
  );
}
