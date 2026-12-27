import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/epub/rewrite/epub_rewrite_result.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/shelf/book/local_book.dart';
import 'package:niman/src/shelf/covers/cover_request.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/shelf/book/local_book_page.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';

import 'fake_local_book_source.dart';
import 'fake_shelf_timers.dart';

/// A highlight of the sample book at page [i].
AnnotationMark fakeHighlight(
  int i, {
  HighlightColour colour = HighlightColour.yellow,
  String? quote,
  String? label,
}) => AnnotationMark(
  note: 'Annotations/Dune - Annotation.md',
  offset: i,
  place: PdfLocation(page: i + 1),
  highlight: colour,
  quote: quote ?? 'Highlighted passage $i',
  label: label,
);

/// An annotation of the sample book at page [i].
AnnotationMark fakeAnnotation(
  int i, {
  String quote = '',
  String? title,
  String comment = '',
  String? label,
}) => AnnotationMark(
  note: 'Annotations/Dune - Annotation.md',
  offset: i,
  place: PdfLocation(page: i + 1),
  title: title,
  quote: quote,
  comment: comment,
  label: label,
);

/// A bookmark of the sample book at page [i].
AnnotationMark fakeBookmark(int i, {String? label, String quote = ''}) =>
    AnnotationMark(
      note: 'Annotations/Dune - Annotation.md',
      offset: i,
      place: PdfLocation(page: i + 1),
      bookmark: true,
      label: label,
      quote: quote,
    );

/// A book of the library with whatever its reader left on it.
LocalBook fakeLocalBook({
  int? rating,
  DateTime? finished,
  double? progress,
  String review = '',
  String? companion = 'Annotations/Dune - Annotation.md',
  String? catalogId,
  List<AnnotationMark> marks = const [],
  List<AnnotationMark> bookmarks = const [],
  String? series,
  String? seriesIndex,
  int? year,
  String? publisher,
  String? language,
  String? fingerprint = 'f1',
  String? title = 'Dune',
  List<String> authors = const ['Frank Herbert'],
  EpubNotRewritten? rewriteBar,
}) => LocalBook(
  fakeShelfBook(
    title: title,
    authors: authors,
    series: series,
    seriesIndex: seriesIndex,
    year: year,
    publisher: publisher,
    language: language,
    fingerprint: fingerprint,
  ),
  state: finished != null
      ? ShelfReadState.read
      : progress != null
      ? ShelfReadState.reading
      : ShelfReadState.unread,
  progress: progress,
  verdict: FileVerdict(rating: rating, finished: finished, review: review),
  companion: companion,
  catalogId: catalogId,
  marks: marks,
  bookmarks: bookmarks,
  rewriteBar: rewriteBar,
);

/// A library book's page on a screen, and what it was asked to do.
final class LocalBookHarness {
  new(
    this.tester, {
    FakeLocalBookSource? source,
    this.catalogs = const {},
    this.onAuthor = true,
    this.covers,
    this.rewrites = false,
    this.incognito = false,
  }) : source = source ?? FakeLocalBookSource(book: fakeLocalBook());

  final WidgetTester tester;
  final FakeLocalBookSource source;
  final Map<String, String> catalogs;
  final bool onAuthor;
  final BookCoverSource? covers;

  /// Whether the page offers to edit the details and set the cover.
  final bool rewrites;

  /// Whether the page offers to read in incognito.
  final bool incognito;
  final ChangeNotifier changed = ChangeNotifier();
  final FakeShelfTimers timers = FakeShelfTimers();
  final ShelfBack back = ShelfBack();

  /// Deletes the book, saying whether it went; the page has no **Delete**
  /// while null.
  Future<bool> Function()? delete;

  /// What the page was asked to do: `open`, `again`, `incognito`,
  /// `note:<path>`, `place:<page>`, `author:<name>`, `edit:<path>`,
  /// `cover:<path>`, `close`.
  final List<String> log = [];

  int get closed => log.where((e) => e == 'close').length;

  Future<void> open({
    Size size = const Size(1060, 800),
    double textScale = 1,
    bool pushed = false,
    TextDirection direction = TextDirection.ltr,
    bool tickers = true,
    bool withBack = false,
    Brightness brightness = Brightness.light,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(changed.dispose);
    final page = LocalBookPage(
      source: source,
      book: fakeShelfBook(),
      changed: changed,
      covers: covers,
      catalogName: (id) => catalogs[id],
      onOpen: () => log.add('open'),
      onReadAgain: () => log.add('again'),
      onReadIncognito: incognito ? () => log.add('incognito') : null,
      onOpenNote: (path) => log.add('note:$path'),
      onOpenPlace: (place) => log.add('place:${(place as PdfLocation).page}'),
      onAuthor: onAuthor ? (name) => log.add('author:$name') : null,
      onEditDetails: rewrites
          ? (_, book) => log.add('edit:${book.path}')
          : null,
      onSetCover: rewrites ? (_, book) => log.add('cover:${book.path}') : null,
      onDelete: delete,
      onClose: () => log.add('close'),
      pushed: pushed,
      back: withBack ? back : null,
      reviewTimer: timers.call,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        builder: (context, child) => Directionality(
          textDirection: direction,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
        home: TickerMode(
          enabled: tickers,
          child: pushed ? page : Scaffold(body: page),
        ),
      ),
    );
    if (settle) {
      await tester.pump();
      await tester.pump();
    }
  }

  Finder key(String key) => find.byKey(Key(key));
}
