/// A page that is a book (#1294), read, planned and with its pictures kept,
/// ready to be written: what its notes in a library and the one note a file
/// is built from (#1548) are both made by. Nothing is written here but
/// through the store.
library;

import 'package:niman/src/import/book/book_plan.dart';
import 'package:niman/src/import/book/book_render.dart';
import 'package:niman/src/import/html/book/html_book_reader.dart';
import 'package:niman/src/import/html/book/html_book_render.dart';
import 'package:niman/src/import/html/book/html_book_text.dart';
import 'package:niman/src/import/html/html_convert_failures.dart';
import 'package:niman/src/import/html/html_convert_types.dart';
import 'package:niman/src/import/html/html_job_steps.dart';
import 'package:niman/src/import/html/html_page.dart';
import 'package:niman/src/import/html/html_picture_pool.dart';
import 'package:niman/src/import/html/html_picture_source.dart';
import 'package:niman/src/import/html/html_picture_store.dart';
import 'package:path/path.dart' as p;

/// The notes of [plan] that have text.
List<BookPlannedNote> writtenNotes(BookPlan plan) => [
  for (final note in plan.notes)
    if (noteBody(plan, note).trim().isNotEmpty) note,
];

/// The plan of [book]'s [text]: one note, or a note a chapter.
BookPlan planHtmlBook(
  HtmlBook book,
  HtmlBookText text, {
  required bool oneNote,
  required BookWords words,
}) => oneNote
    ? BookPlan.single(title: book.title, lines: text.lines)
    : BookPlan.split(
        title: book.title,
        lines: text.lines,
        entries: text.entries,
        words: words,
        nameOf: chapterFileTitle,
      );

/// A book ready to be written: what writes its notes (`writer`), which of
/// them have text (`written`), and how many pictures were looked for
/// (`pictures`), the steps already done.
typedef HtmlBookReady = ({
  HtmlBookWriter writer,
  List<BookPlannedNote> written,
  int pictures,
});

/// Reads the book of [request] and keeps its pictures in [store]; [oneNote]
/// plans one note, else a note a chapter.
///
/// Throws [HtmlRefused] for a file that is not a book it can convert.
Future<HtmlBookReady> readyHtmlBook(
  HtmlPageRequest request,
  HtmlPictureStore store,
  HtmlJobSteps steps, {
  required bool oneNote,
}) async {
  await steps.step();
  final bytes = await readHtmlSource(request.source);
  await steps.step();
  final page = readHtmlPage(
    bytes,
    fileName: htmlDisplayName(request.source, request.name),
    extent: HtmlExtent.body,
  );
  final book = readHtmlBook(page);
  if (book == null) {
    throw const HtmlRefused(HtmlRefusal.notABook, 'the page is no book');
  }
  final base = page.baseUrl ?? Uri.file(request.source);
  final text = convertBookText(
    book,
    base: base,
    oneNote: oneNote,
    words: request.words,
  );
  final plan = planHtmlBook(book, text, oneNote: oneNote, words: request.words);
  final written = writtenNotes(plan);

  // Each picture once, whichever `src`s name it.
  final sources = <String, PictureSource>{};
  final addressOf = <String, String>{};
  for (final src in text.pictureSrcs) {
    final source = PictureSource.parse(src, base);
    if (source == null) continue;
    addressOf[src] = source.address;
    sources.putIfAbsent(source.address, () => source);
  }
  final total = sources.length + written.length + (oneNote ? 0 : 1);
  final kept = await keepPictures(
    store,
    sources.values.toList(),
    step: steps.step,
    stopped: steps.stopped,
    progress: (done, what) => steps.report(done, total, what),
  );
  final writer = HtmlBookWriter(
    book: book,
    text: text,
    plan: plan,
    day: importedDay(request.importedOn ?? DateTime.now()),
    pictures: (index) {
      if (index >= text.pictureSrcs.length) return null;
      final address = addressOf[text.pictureSrcs[index]];
      return (
        kept: address == null ? null : kept[address],
        web: address != null && sources[address]!.kind == PictureKind.web
            ? address
            : null,
      );
    },
  );
  return (writer: writer, written: written, pictures: sources.length);
}

/// The one note of the whole book [request] names, its pictures kept in
/// [store].
Future<HtmlPageNote> makeBookNote(
  HtmlPageRequest request,
  HtmlPictureStore store,
  HtmlJobSteps steps,
) async {
  final (:writer, :written, :pictures) = await readyHtmlBook(
    request,
    store,
    steps,
    oneNote: true,
  );
  await steps.step();
  steps.report(pictures, pictures + written.length, writer.book.title);
  return (
    stem: p.posix.basenameWithoutExtension(writer.plan.notes.single.path),
    text: writer.single(linkType: request.linkType, folder: request.parent),
  );
}
