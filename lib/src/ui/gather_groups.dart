/// What a place of a book or a PDF is gathered under (#1474): the chapter of
/// the book's contents, or the PDF's outline entry, else the page.
library;

import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/epub_find_results.dart';
import 'package:niman/src/ui/pdf_contents.dart';
import 'package:niman/src/ui/strings.dart';

/// Where a place falls after every chapter of a book: one the book no
/// longer has.
const int _lost = 1 << 30;

/// The group of [place] in [document]: the contents entry its line falls
/// under, the places of one in the order of the book's text.
GatherGroup epubGatherGroup(EpubDocument document, BookLocation place) {
  final line = place is EpubLocation ? document.lineOfLocation(place) : null;
  if (line == null) {
    return (
      order: _lost,
      title: place is EpubLocation ? place.chapter : '',
      position: _lost,
    );
  }
  return (
    order: document.entryAt(line),
    title: epubChapterTitleAt(document, line),
    position: line,
  );
}

/// The group of [place] in a PDF with [contents], its outline: the entry its
/// page falls under; the page itself where there is none to fall under.
GatherGroup pdfGatherGroup(
  List<PdfContentsEntry> contents,
  BookLocation place,
) {
  final page = place is PdfLocation ? place.page : 0;
  final entry = pdfContentsEntryAt(contents, page);
  if (entry == null) {
    // Before the first entry or with no outline at all: a page a group, ahead
    // of every entry's.
    return (
      order: page - _lost,
      title: AppStrings.comicPageLabel(page),
      position: page,
    );
  }
  return (order: entry, title: contents[entry].title, position: page);
}
