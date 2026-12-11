/// Finding words in the book on screen (#1498): the search over the whole
/// book, the hit being shown, and the marks the read view paints for them.
///
/// The book's text is read once, off the UI isolate, when the first query is
/// asked, and every query is run over it on an isolate too
/// (`epub/book_find.dart`); the pane only hears that the hits changed.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/epub/book_find.dart';
import 'package:niman/src/epub/book_text.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/render/range_highlight.dart';
import 'package:niman/src/markdown/render/scroll_anchor.dart';
import 'package:niman/src/ui/reader_find_bar.dart';

/// Reads a book's text for the search, away from the UI isolate.
typedef BookIndexer = Future<BookText> Function(String markdown);

/// Runs a query over a book's text, away from the UI isolate.
typedef BookSearcher = Future<BookFound> Function(BookText book, String query);

/// How long a query rests before it is searched: a word typed is not
/// searched a letter at a time over a long book.
const Duration epubFindDelay = Duration(milliseconds: 250);

/// The search of one book.
final class EpubFind extends ChangeNotifier implements ReaderFindSource {
  /// The search of [document]. [topLine] tells the line at the top of the
  /// view, where the first hit is looked for, and [show] brings a line to
  /// the top of it. [index] and [search] are the isolates' work, replaced in
  /// a test.
  new({
    required this.document,
    required this.topLine,
    required this.show,
    BookIndexer? index,
    BookSearcher? search,
    this.delay = epubFindDelay,
  }) : _index = index ?? indexBook,
       _search = search ?? searchBook;

  /// The book searched.
  final EpubDocument document;

  /// The line at the top of the view; null while there is none.
  final int? Function() topLine;

  /// Brings the line to the top of the view.
  final void Function(ScrollAnchor place) show;

  /// How long a query rests before it is searched.
  final Duration delay;

  final BookIndexer _index;
  final BookSearcher _search;

  Future<BookText>? _text;
  BookText? _book;
  BookFound _found = BookFound.none;
  int _at = -1;
  String _query = '';
  bool _searching = false;
  Timer? _timer;
  int _runs = 0;
  bool _disposed = false;

  /// The book's text, once it is read; null before the first query.
  BookText? get book => _book;

  /// The hits of the query, in the order the book is read.
  List<BookHit> get hits => _found.hits;

  @override
  int get count => _found.hits.length;

  /// The hit being shown, from 0; -1 while none is.
  int get index => _at;

  @override
  int get current => _at + 1;

  @override
  bool get truncated => _found.truncated;

  @override
  bool get searching => _searching;

  @override
  bool get hasQuery => _query.isNotEmpty;

  @override
  void find(String text) {
    _query = text;
    _timer?.cancel();
    _runs++;
    if (text.isEmpty) {
      _searching = false;
      _found = BookFound.none;
      _at = -1;
      notifyListeners();
      return;
    }
    _searching = true;
    notifyListeners();
    final run = _runs;
    _timer = Timer(delay, () => unawaited(_run(text, run)));
  }

  Future<void> _run(String query, int run) async {
    try {
      final book = await (_text ??= _index(document.markdown));
      if (_disposed || run != _runs) return;
      _book = book;
      final found = await _search(book, query);
      if (_disposed || run != _runs) return;
      _found = found;
      _at = found.hits.isEmpty ? -1 : _firstFrom(book, found, topLine() ?? 0);
    } on Object {
      // A book that cannot be read for the search has no hits.
      if (_disposed || run != _runs) return;
      _found = BookFound.none;
      _at = -1;
    }
    _searching = false;
    notifyListeners();
    _goTo(_at);
  }

  /// The first hit at or below [line], else the first of the book.
  int _firstFrom(BookText book, BookFound found, int line) {
    final at = found.hits.indexWhere(
      (hit) => book.lines[hit.paragraph] >= line,
    );
    return at == -1 ? 0 : at;
  }

  @override
  void next() => _step(1);

  @override
  void previous() => _step(-1);

  void _step(int by) {
    if (count == 0) return;
    _goTo((_at + by) % count);
  }

  /// Shows hit [hit] (from 0): marked as the current one, and the view
  /// brought to it.
  void goTo(int hit) => _goTo(hit);

  void _goTo(int hit) {
    final book = _book;
    if (book == null || hit < 0 || hit >= count) return;
    _at = hit;
    notifyListeners();
    show((line: book.lines[_found.hits[hit].paragraph], fraction: 0));
  }

  /// Puts the hits away, as the bar closes.
  void clear() {
    _timer?.cancel();
    _runs++;
    _query = '';
    _searching = false;
    _found = BookFound.none;
    _at = -1;
    notifyListeners();
  }

  List<BlockMark> _marks = const [];
  BookFound? _marked;
  int _markedAt = -2;

  /// What the read view paints for the hits: each in its characters where
  /// the block is only that text, else as the block, the one being shown in
  /// another colour.
  List<BlockMark> get marks {
    final book = _book;
    if (book == null || _found.hits.isEmpty) return const [];
    if (!identical(_marked, _found) || _markedAt != _at) {
      _marked = _found;
      _markedAt = _at;
      _marks = [
        for (final (i, hit) in _found.hits.indexed)
          (
            line: book.lines[hit.paragraph],
            chars: book.alone[hit.paragraph] == 1
                ? (start: hit.start, end: hit.end)
                : null,
            highlight: i == _at ? HighlightColour.pink : HighlightColour.yellow,
          ),
      ];
    }
    return _marks;
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
