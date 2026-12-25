/// A [SearchQuery] as SQL on the books' index (#1510).
///
/// The words, phrases, `OR` and exclusions of the query apply to a part; the
/// words are asked of the two full-text tables as the notes' are, by sets of
/// rowids (`StemQueries.sets`), so a word finds the parts that hold another
/// form of it too. The filters apply to the file: `in:`, `modified:` and
/// `created:` to its row; a filter a file cannot answer (a tag, a field, the
/// links) is false for a file when it asks for one, and true when it asks for
/// the file to lack one.
///
/// The statements give a page of books — each with the number of its parts that
/// match and the best of them — and, for one book, its best matching parts.
library;

import 'package:niman/src/search/query/query_filter_sql.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/query/stem_queries.dart';
import 'package:niman/src/search/query/stem_term.dart';
import 'package:niman/src/search/query/word_expression.dart';

/// A statement and the values it binds.
typedef BookStatement = ({String sql, List<Object?> args});

/// How many matching parts the ranking looks at, in the order of the index: a
/// word in most of the shelf has more than ranking them is worth.
const int bookRankedParts = 20000;

/// How many places of a book are read for its row at most.
const int bookPlacesShown = 8;

/// The statements of one query over the books.
final class BookQueries {
  /// [query] over the books, its words asked in the forms [stems] gives and
  /// its `in:` folders read as [folders] says (`FolderIndex.resolve`).
  new(this.query, {required this.stems, required this.folders});

  /// The query.
  final SearchQuery query;

  /// The stems the words are also asked as.
  final QueryStems stems;

  /// The real paths of each folder typed in an `in:`.
  final Map<String, List<String>> folders;

  /// Whether no book can answer: the query has no word, or a filter group of
  /// it asks of a file what a file does not have.
  bool get isEmpty =>
      !query.hasWords || query.filterGroups.any((group) => group.every(_never));

  /// A positive filter of a kind a file has no answer to.
  static bool _unanswerable(QueryFilter filter) => switch (filter.kind) {
    FilterKind.tag ||
    FilterKind.field ||
    FilterKind.hasLinks ||
    FilterKind.hasTasks ||
    FilterKind.linksTo => true,
    FilterKind.folder || FilterKind.modified || FilterKind.created => false,
  };

  static bool _never(QueryFilter filter) =>
      _unanswerable(filter) && !filter.negated;

  late final List<List<StemTerm>> _terms =
      stemTermsOf(query, stems) ??
      [
        for (final branch in query.branches)
          [
            for (final word in branch)
              StemTerm.exact(
                wordMatch(word.text, prefix: word.prefix, phrase: word.phrase),
              ),
          ],
      ];

  late final StemQueries _sets = StemQueries(
    _terms,
    (_) => '',
    exactTable: 'parts_fts',
    stemTable: 'part_stems_fts',
  );

  Iterable<StemTerm> get _all => [for (final branch in _terms) ...branch];

  /// The condition a filter puts on `books b`, binding its values in [args].
  String _filter(QueryFilter filter, SqlArgs args) {
    final condition = switch (filter.kind) {
      FilterKind.folder => _folder(filter, args),
      FilterKind.modified => _dates('b.modified', filter, args),
      FilterKind.created => _dates('b.created', filter, args),
      // A file has no tags, fields or links: asking for one finds nothing
      // (`(0)`), asking it be without finds every file, as `NOT (0)` does.
      _ => '(0)',
    };
    return filter.negated ? 'NOT $condition' : condition;
  }

  String _folder(QueryFilter filter, SqlArgs args) {
    final real = folders[filter.value] ?? [filter.value];
    if (real.isEmpty) return '(0)';
    final ranges = <String>[];
    for (final path in real) {
      final from = args.add('$path/');
      final to = args.add('${path}0');
      ranges.add('(b.path >= $from AND b.path < $to)');
    }
    return '(${ranges.join(' OR ')})';
  }

  static String _dates(String column, QueryFilter filter, SqlArgs args) {
    int seconds(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;
    final parts = <String>[
      if (filter.from case final from?) '$column >= ${args.add(seconds(from))}',
      if (filter.until case final until?)
        '$column < ${args.add(seconds(until))}',
    ];
    return '(${parts.join(' AND ')})';
  }

  /// ` AND …` for the filters of the query, on `books b`.
  String _conditions(SqlArgs args) => [
    for (final group in query.filterGroups)
      ' AND (${group.map((filter) => _filter(filter, args)).join(' OR ')})',
  ].join();

  /// ` AND <part> NOT IN (…)` for what the query leaves out: asked of the word
  /// index once, in one pass.
  String _exclusions(SqlArgs args, String part) {
    if (query.excluded.isEmpty) return '';
    final words = query.excluded
        .map(
          (word) =>
              wordMatch(word.text, prefix: word.prefix, phrase: word.phrase),
        )
        .join(' OR ');
    return ' AND $part NOT IN (SELECT rowid FROM parts_fts '
        'WHERE parts_fts MATCH ${args.add(words)})';
  }

  /// The `exact` and `stemmed` scores of the parts in `candidates`: the
  /// weighted `bm25` of each table, which stop at the last candidate.
  String _scores(SqlArgs args) {
    const inCandidates =
        'rowid <= (SELECT max(id) FROM candidates) '
        'AND +rowid IN (SELECT id FROM candidates)';
    final exact = args.add(_all.map((term) => term.exact).join(' OR '));
    final scores =
        ', exact AS MATERIALIZED (SELECT rowid AS id, bm25(parts_fts) AS s '
        'FROM parts_fts WHERE parts_fts MATCH $exact AND $inCandidates)';
    if (!_hasStems) return scores;
    final stem = args.add(
      [
        for (final term in _all)
          if (term.stem != null) term.stem,
      ].join(' OR '),
    );
    return '$scores, stemmed AS MATERIALIZED (SELECT rowid AS id, '
        'bm25(part_stems_fts) AS s FROM part_stems_fts '
        'WHERE part_stems_fts MATCH $stem AND $inCandidates)';
  }

  String get _score =>
      'COALESCE(e.s, 0)${_hasStems ? ' + COALESCE(s.s, 0)' : ''}';

  bool get _hasStems => _all.any((term) => term.stem != null);

  String get _joinScores =>
      'LEFT JOIN exact e ON e.id = c.id'
      '${_hasStems ? ' LEFT JOIN stemmed s ON s.id = c.id' : ''}';

  static const String _columns =
      'b.id AS id, b.path AS path, b.title AS title, b.lang AS lang, '
      'bp.id AS part, bp.place AS place, bp.label AS label, '
      'count(*) AS places';

  /// The first [limit] books the query finds, in [order], each with how many
  /// of its parts match and the best of them (the first in the book when the
  /// order is not by relevance).
  ///
  /// By relevance the parts are ranked over the first [cap] matches in the
  /// index's order, as a short prefix's notes are (#1039); by date or by name
  /// every match counts.
  BookStatement hits({
    required SearchOrder order,
    required int limit,
    int cap = bookRankedParts,
  }) {
    final args = SqlArgs();
    final byRelevance = order == SearchOrder.relevance;
    final candidates =
        'SELECT bp.id AS id, bp.book_id AS book_id '
        'FROM (${_sets.sets(args)}) AS found '
        'CROSS JOIN book_parts bp ON bp.id = found.id '
        'CROSS JOIN books b ON b.id = bp.book_id '
        'WHERE b.parts > 0${_conditions(args)}${_exclusions(args, 'found.id')}'
        '${byRelevance ? ' ORDER BY bp.id LIMIT ${args.add(cap)}' : ''}';
    final scores = byRelevance ? _scores(args) : '';
    final String pick;
    final String ordered;
    if (byRelevance) {
      pick = 'min($_score) AS score';
      ordered = 'score, b.modified DESC, b.id';
    } else {
      pick = 'min(bp.ordinal) AS first';
      ordered = order == SearchOrder.modified
          ? 'b.modified DESC, b.id DESC'
          : 'b.name_key, b.id';
    }
    return (
      sql:
          'WITH candidates AS MATERIALIZED ($candidates)$scores '
          'SELECT $_columns, $pick FROM candidates c '
          'JOIN book_parts bp ON bp.id = c.id '
          'JOIN books b ON b.id = c.book_id '
          '${byRelevance ? '$_joinScores ' : ''}'
          'GROUP BY b.id ORDER BY $ordered LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// The best [limit] parts of one book, whose parts are those from [low] to
  /// [high], that match, each with its `score`: the part at [first] — the one
  /// the book's row opens — before the others, which come by score and then by
  /// place in the book.
  BookStatement places(
    int low,
    int high, {
    required String first,
    int limit = bookPlacesShown,
  }) {
    final args = SqlArgs();
    final candidates =
        'SELECT found.id AS id FROM '
        '(${_sets.sets(args, within: (low: low, high: high))}) AS found '
        'WHERE 1${_exclusions(args, 'found.id')} '
        'ORDER BY found.id LIMIT $bookRankedParts';
    return (
      sql:
          'WITH candidates AS MATERIALIZED ($candidates)${_scores(args)} '
          'SELECT bp.id AS part, bp.place AS place, bp.label AS label, '
          '$_score AS score FROM candidates c '
          'JOIN book_parts bp ON bp.id = c.id $_joinScores '
          'ORDER BY (bp.place = ${args.add(first)}) DESC, score, bp.ordinal '
          'LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }
}
