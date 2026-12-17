/// The search over the books' index (#1510): the books that hold the words of
/// a query, a page of them in the order asked, and the places of one of them
/// with their passages.
///
/// The index holds words and no text: a book's passages are read from the file
/// when its row is built, cut as the notes' are (`passagesInText`).
library;

import 'dart:async';

import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/book_index_database.dart';
import 'package:niman/src/search/books/book_columns.dart';
import 'package:niman/src/search/books/book_queries.dart';
import 'package:niman/src/search/books/book_texts.dart';
import 'package:niman/src/search/books/epub_texts.dart';
import 'package:niman/src/search/books/pdf_parts.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_reader.dart';
import 'package:niman/src/search/query/query_needles.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:path/path.dart' as p;

/// A book the query found.
final class BookHit {
  /// The book at [path] with [title], found in [places] of its parts, the best
  /// of them [place] (a link's fragment), called [label].
  const new({
    required this.id,
    required this.path,
    required this.title,
    required this.places,
    required this.place,
    required this.label,
    this.language,
  });

  /// The book's row.
  final int id;

  /// The file's library-relative path.
  final String path;

  /// The book's own title, else its file's name.
  final String title;

  /// How many of its parts hold the words.
  final int places;

  /// Where the best of them is: `page=34`, `chapter=OEBPS/ch5.xhtml&line=0`.
  final String place;

  /// What that part is called: the page number, the chapter's title.
  final String label;

  /// The language the book says it is in, when it does.
  final String? language;
}

/// A place of a book that holds the words, with its passage.
final class BookPlace {
  /// The place [place], called [label], whose best passage is [passage] with
  /// its words between `<mark>` and `</mark>`; empty when the file no longer
  /// holds them there.
  const new({required this.place, required this.label, required this.passage});

  /// A link's fragment.
  final String place;

  /// The page number or the chapter's title.
  final String label;

  /// The passage, marked.
  final String passage;
}

/// What the search over the books is asked.
abstract interface class BookSearchSource {
  /// The books that hold the words of [query], at most [limit], in [order];
  /// none for a query a file cannot answer. [current] says whether the answer
  /// is still wanted: a statement that was superseded is not run.
  Future<List<BookHit>> search(
    SearchQuery query, {
    SearchOrder order = SearchOrder.relevance,
    int limit = 30,
    bool Function()? current,
  });

  /// The places of [hit] that hold the words of [query], each with its passage
  /// read from the file: the first is [BookHit.place], the one the row opens,
  /// whatever the order of the results, then the best of the others.
  /// [current] says whether the answer is still wanted: a conversion of an
  /// EPUB that is not is not started.
  Future<List<BookPlace>> places(
    BookHit hit,
    SearchQuery query, {
    bool Function()? current,
  });

  /// Fires with the library-relative path of a book that was read again: what
  /// was read of that book is old, and of no other.
  Stream<String> get changes;
}

/// [BookSearchSource] over the books' index file.
final class BookSearch implements BookSearchSource {
  /// Searches [_db], the library at [root]; [stems] and [folders] are the
  /// library's languages and folders as a query reads them, [library] the
  /// library's languages for stemming a passage.
  new(
    this._db, {
    required this.root,
    required this.stems,
    required this.folders,
    required this.library,
    required this.startPdfium,
    required this.cacheDir,
    this.changes = const Stream<String>.empty(),
    this.onClose,
    EpubTexts? epubs,
  }) : epubs = epubs ?? EpubTexts();

  /// The conversions of the EPUBs the rows read, and what they made.
  final EpubTexts epubs;

  /// What the owner of the search does when it closes.
  final Future<void> Function()? onClose;

  final BookIndexDatabase _db;

  /// The library's root, absolute.
  final String root;

  /// The stems a query's words are also asked as.
  final Future<QueryStems> Function() stems;

  /// The real paths of the folders typed in `in:`.
  final Future<Map<String, List<String>>> Function(SearchQuery query) folders;

  /// The languages of the library.
  final Set<StemLanguage> Function() library;

  /// Starts pdfium.
  final PdfiumStarter startPdfium;

  /// Where the converted EPUBs are.
  final Future<String> Function() cacheDir;

  @override
  final Stream<String> changes;

  /// Closes the connection.
  Future<void> close() async {
    await onClose?.call();
    await _db.close();
  }

  static const AppLogger _log = AppLogger(name: 'books');

  Future<BookQueries> _queries(SearchQuery query) async =>
      BookQueries(query, stems: await stems(), folders: await folders(query));

  Future<List<QueryRow>> _run(BookStatement statement) => _db
      .customSelect(
        statement.sql,
        variables: [
          for (final arg in statement.args)
            switch (arg) {
              final int value => Variable<int>(value),
              final String value => Variable<String>(value),
              _ => throw ArgumentError('cannot bind $arg'),
            },
        ],
      )
      .get();

  @override
  Future<List<BookHit>> search(
    SearchQuery query, {
    SearchOrder order = SearchOrder.relevance,
    int limit = 30,
    bool Function()? current,
  }) async {
    try {
      final queries = await _queries(query);
      if (queries.isEmpty || !(current?.call() ?? true)) return const [];
      final clock = Stopwatch()..start();
      final rows = await _run(queries.hits(order: order, limit: limit));
      _log.debug(
        'books "${query.text}" -> ${rows.length} book(s) '
        'in ${clock.elapsedMilliseconds} ms',
      );
      return [
        for (final row in rows)
          BookHit(
            id: row.read<int>('id'),
            path: row.read<String>('path'),
            title:
                row.read<String?>('title') ??
                p.basenameWithoutExtension(row.read<String>('path')),
            places: row.read<int>('places'),
            place: row.read<String>('place'),
            label: row.read<String>('label'),
            language: row.read<String?>('lang'),
          ),
      ];
    } on Object catch (error) {
      // A closed index (the switch went off, the library closed) or a query
      // the index cannot read: no books, and the notes are shown.
      _log.warning('books search failed for "${query.text}": $error');
      return const [];
    }
  }

  @override
  Future<List<BookPlace>> places(
    BookHit hit,
    SearchQuery query, {
    bool Function()? current,
  }) async {
    try {
      if (!(current?.call() ?? true)) return const [];
      final queries = await _queries(query);
      final range = await _run((
        sql:
            'SELECT min(id) AS low, max(id) AS high FROM book_parts '
            'WHERE book_id = ?',
        args: [hit.id],
      ));
      final low = range.single.read<int?>('low');
      final high = range.single.read<int?>('high');
      if (low == null || high == null) return const [];
      final rows = await _run(queries.places(low, high, first: hit.place));
      final found = [
        for (final row in rows)
          (place: row.read<String>('place'), label: row.read<String>('label')),
      ];
      if (found.isEmpty) return const [];
      final texts = await readPartTexts(
        p.join(root, hit.path),
        [for (final f in found) f.place],
        startPdfium: startPdfium,
        cacheDir: cacheDir,
        epubs: epubs,
        wanted: current,
      );
      final needles = await _needles(query);
      final stemmers = needles.any((needle) => needle.stems.isNotEmpty)
          ? bookStemmers(hit.language, library())
          : null;
      return [
        for (final f in found)
          BookPlace(
            place: f.place,
            label: f.label,
            passage: switch (texts[f.place]) {
              final text? =>
                passagesInText(text, needles, stemmers: stemmers)?.best ?? '',
              null => '',
            },
          ),
      ];
    } on Object catch (error) {
      _log.warning('places of ${hit.path} failed: $error');
      return const [];
    }
  }

  /// The needles of [query], each with the stems its word has.
  Future<List<PassageNeedle>> _needles(SearchQuery query) async {
    final forms = await stems();
    return [
      for (final needle in passageNeedlesOf(query))
        if (needle.mode == PassageMode.contains || forms.isEmpty)
          needle
        else
          PassageNeedle(
            needle.text,
            mode: needle.mode,
            stems: forms.ofText(needle.text).toSet(),
          ),
    ];
  }
}
