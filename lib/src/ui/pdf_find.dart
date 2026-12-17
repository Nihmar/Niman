/// Finding text in a PDF (#1472): pdfrx's text search over the viewer's
/// controller, its hits painted on the pages, and the shape the find bar
/// reads.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/reader_find_bar.dart';
import 'package:pdfrx/pdfrx.dart';

/// The search of the PDF a viewer's controller shows.
///
/// pdfrx scans the pages one after the other and tells as hits turn up, so
/// a long PDF answers at once and goes on filling in; the hits are painted
/// by [paint], which the viewer takes as a page paint callback.
final class PdfFind extends ChangeNotifier implements ReaderFindSource {
  /// The search over [controller]'s document.
  new(PdfViewerController controller)
    : _searcher = PdfTextSearcher(controller) {
    _searcher.addListener(notifyListeners);
  }

  final PdfTextSearcher _searcher;
  String _query = '';

  @override
  int get count => _searcher.matches.length;

  @override
  int get current => (_searcher.currentIndex ?? -1) + 1;

  @override
  bool get searching => _searcher.isSearching;

  @override
  bool get truncated => false;

  @override
  String get query => _query;

  /// Paints the hits of a page.
  PdfViewerPagePaintCallback get paint => _searcher.pageTextMatchPaintCallback;

  @override
  void find(String text) {
    _query = text;
    if (text.isEmpty) {
      _searcher.resetTextSearch();
    } else {
      _searcher.startTextSearch(text);
    }
    notifyListeners();
  }

  /// Searches for [text] and shows the first hit at or after [page] (from 1),
  /// where a hit of the library search opened the PDF (#1510).
  void findFrom(String text, {required int page}) {
    _query = text;
    // The search for a text already searched goes on from where it is: it is
    // let go of, or the hit shown would stay the one of the place before.
    _searcher
      ..resetTextSearch()
      ..startTextSearch(text, startPageNumber: page, searchImmediately: true);
    notifyListeners();
  }

  @override
  void next() => _go(_searcher.goToNextMatch);

  @override
  void previous() => _go(_searcher.goToPrevMatch);

  void _go(Future<int> Function() move) {
    if (count == 0) return;
    unawaited(move().then((_) => notifyListeners(), onError: (_) {}));
  }

  /// Clears the hits, as the bar closes.
  void clear() {
    _query = '';
    _searcher.resetTextSearch();
    notifyListeners();
  }

  @override
  void dispose() {
    _searcher.dispose();
    super.dispose();
  }
}
