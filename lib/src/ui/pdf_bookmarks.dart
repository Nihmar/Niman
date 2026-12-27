/// What a PDF's bookmarks (#1574) ask of the pane that shows it: the first
/// words on screen, whether a bookmark is there, and going to one.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:niman/src/annotations/bookmark_quote.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/page_bookmarks.dart';
import 'package:niman/src/ui/pdf_contents.dart';
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:niman/src/ui/pdf_mark_layer.dart';
import 'package:pdfrx/pdfrx.dart';

/// The first words of [text], a page whose lines begin at [topOf], that are
/// not above [from]: a line cut by the view's top is passed
/// over. Null when there are none from there.
({int start, int end, String quote})? pdfWordsFrom(
  PdfPageText text,
  double from,
  double Function(PdfRect bounds) topOf,
) {
  for (final fragment in text.fragments) {
    if (topOf(fragment.bounds) < from - _slack) continue;
    if (fragment.text.trim().isEmpty) continue;
    final at = fragment.index;
    // More than enough of the page for the words quoted.
    final rest = text.fullText.substring(
      at,
      math.min(text.fullText.length, at + _reach),
    );
    final words = firstWordsOf(rest);
    if (words == null) continue;
    return (start: at + words.start, end: at + words.end, quote: words.quote);
  }
  return null;
}

/// How far above the view's top, in the page's points, a line still counts as
/// under it: the view brought to a bookmark settles on it give or take.
const double _slack = 2;

const int _reach = 400;

/// The PDF one pane shows, as its bookmarks see it.
final class PdfBookmarkPages implements BookmarkedPages {
  /// The PDF [pane] shows through [controller], its marks drawn by [layer]
  /// and its contents [contents]. [show] goes to a place of it.
  new({
    required this.pane,
    required this.controller,
    required this.layer,
    required this.contents,
    required this.show,
    required this.isReady,
  });

  /// The pane, as it is now.
  final PdfDocumentView Function() pane;

  /// What the pages are laid out by.
  final PdfViewerController controller;

  /// Where the marks are on the pages.
  final PdfMarkLayer layer;

  /// The PDF's contents, once read.
  final List<PdfContentsEntry> Function() contents;

  /// Goes to a place of the PDF.
  final ValueChanged<PdfLocation> show;

  /// Whether the PDF is laid out.
  final bool Function() isReady;

  @override
  String get path => pane().path;

  @override
  String? get key => pane().positions?.keyOf(path);

  @override
  bool get annotates => pane().marks != null;

  @override
  LinkType get linkType => pane().linkType;

  @override
  int get pageCount =>
      isReady() && controller.isReady ? controller.pageCount : 0;

  @override
  String? titleOf(int page) {
    final entries = contents();
    final at = pdfContentsEntryAt(entries, page);
    return at == null ? null : entries[at].title;
  }

  /// How far down its page [bookmark] is: at its words, or at the page's top.
  double _down(PageBookmark bookmark) => layer.shareOf(bookmark.mark) ?? 0;

  @override
  bool sees(PageBookmark bookmark) {
    if (pageCount == 0) return false;
    final page = controller.layout.pageLayouts[bookmark.page - 1];
    final seen = controller.visibleRect;
    if (layer.shareOf(bookmark.mark) == null) return page.overlaps(seen);
    final at = page.top + _down(bookmark) * page.height;
    return at >= seen.top - _slack && at < seen.bottom;
  }

  @override
  Future<PagePlace?> read() async {
    if (pageCount == 0) return null;
    final pages = controller.layout.pageLayouts;
    final seen = controller.visibleRect;
    final top = pdfLocationAt(pages, seen.top);
    if (top == null) return null;
    final document = controller.document;
    // The page at the top, then the ones under it that are on screen: the
    // first with words from there on.
    for (var page = top.page; page <= pages.length; page++) {
      final rect = pages[page - 1];
      if (rect.top >= seen.bottom) break;
      final text = await layer.textOf(document, page);
      if (text == null) continue;
      final of = document.pages[page - 1];
      final words = pdfWordsFrom(
        text,
        (seen.top - rect.top) * of.height / rect.height,
        (bounds) => bounds
            .toRect(page: of, scaledPageSize: Size(of.width, of.height))
            .top,
      );
      if (words == null) continue;
      final start = passageRects(text, words.start, words.end).firstOrNull;
      if (start != null) {
        final down = start.toRect(page: of, scaledPageSize: rect.size).top;
        if (rect.top + down >= seen.bottom) break;
      }
      return (page: page, words: words);
    }
    // No words on screen, as in a scan: the page read, unless more than half
    // of it has gone past and the next one shows.
    final page = pages[top.page - 1];
    final gone = seen.top > page.center.dy && top.page < pages.length;
    return (
      page: gone && pages[top.page].top < seen.bottom ? top.page + 1 : top.page,
      words: null,
    );
  }

  @override
  void goTo(PageBookmark bookmark) =>
      show(PdfLocation(page: bookmark.page, fraction: _down(bookmark)));
}
