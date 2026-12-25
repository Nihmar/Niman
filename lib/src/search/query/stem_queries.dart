/// The statements that find the notes holding a form of each word (#1508).
///
/// A note matches when, for each word, it holds the word as written or one of
/// its stems. Full-text cannot AND across two tables in one `MATCH`, so the
/// answer is sets of rowids: for each word the union of what its two tables
/// say, the words intersected, the alternatives of an `OR` joined. Each set
/// comes off the index in rowid order and the compound select is a merge, so
/// the cost is the sets' reading, never a question per note: asked note by
/// note (`rowid IN (...)`, or one `MATCH` per candidate) it took half a minute
/// at a million notes (`docs/records/search-rework.md`).
library;

import 'package:niman/src/db/notes_fts.dart';
import 'package:niman/src/search/query/query_filter_sql.dart';
import 'package:niman/src/search/query/stem_term.dart';

/// A statement and the values it binds.
typedef StemStatement = ({String sql, List<Object?> args});

/// The statements over the terms of a query that has stems.
final class StemQueries {
  /// Statements over [_branches]; [_conditions] is what the filters and the
  /// exclusions of the query put on `notes`, each as ` AND …`.
  ///
  /// The words are asked of [exactTable] and [stemTable]: the notes' two
  /// full-text tables, or the books' (`parts_fts`, `part_stems_fts`), whose
  /// parts are asked by the same sets (#1510).
  const new(
    this._branches,
    this._conditions, {
    this.exactTable = 'notes_fts',
    this.stemTable = 'stems_fts',
  });

  /// The full-text table of the words as written.
  final String exactTable;

  /// The full-text table of the stems.
  final String stemTable;

  final List<List<StemTerm>> _branches;
  final String Function(SqlArgs args) _conditions;

  /// The notes that are not found as written — they hold a form of a word,
  /// not the word — best first, [limit] of them, each with its `score`: the
  /// weighted `bm25` of both tables, lower the better.
  ///
  /// Never the notes of [exclude], which the exact search has given already.
  /// The matches are ranked over the first [cap] of them in the index's own
  /// order, as a short prefix's are (#1039): a word whose forms fill most of
  /// a library has more matches than ranking them is worth.
  StemStatement best({
    required int limit,
    required Iterable<int> exclude,
    required int cap,
  }) {
    final args = SqlArgs();
    final skipped = exclude.isEmpty
        ? ''
        : ' AND notes.id NOT IN (${exclude.join(', ')})';
    final candidates =
        'SELECT notes.id AS id FROM (${_sets(args)}) AS found '
        'CROSS JOIN notes ON notes.id = found.id '
        'WHERE 1$skipped${_conditions(args)} '
        'ORDER BY notes.id LIMIT ${args.add(cap)}';
    // The candidates are the first matches in rowid order, so the passes that
    // score them stop at the last one.
    const inCandidates =
        'rowid <= (SELECT max(id) FROM candidates) '
        'AND +rowid IN (SELECT id FROM candidates)';
    final exactMatch = args.add(_terms.map((term) => term.exact).join(' OR '));
    final stemMatch = args.add(
      [
        for (final term in _terms)
          if (term.stem != null) term.stem,
      ].join(' OR '),
    );
    return (
      sql:
          'WITH candidates AS MATERIALIZED ($candidates), '
          'exact AS MATERIALIZED (SELECT rowid AS id, $notesBm25 AS s '
          'FROM notes_fts WHERE notes_fts MATCH $exactMatch '
          'AND $inCandidates), '
          'stemmed AS MATERIALIZED (SELECT rowid AS id, $stemsBm25 AS s '
          'FROM stems_fts WHERE stems_fts MATCH $stemMatch '
          'AND $inCandidates) '
          'SELECT candidates.id AS id, '
          'COALESCE(exact.s, 0) + COALESCE(stemmed.s, 0) AS score '
          'FROM candidates '
          'LEFT JOIN exact ON exact.id = candidates.id '
          'LEFT JOIN stemmed ON stemmed.id = candidates.id '
          'ORDER BY score LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// The notes holding a form of each word, [columns] of each, by [orderBy]:
  /// by date or by name every match counts, the ones with the words as
  /// written among them, which the sets hold as well.
  StemStatement ordered(
    String columns,
    String Function(SqlArgs args) orderBy, {
    required int limit,
  }) {
    final args = SqlArgs();
    return (
      sql:
          'SELECT $columns FROM (${_sets(args)}) AS found '
          'CROSS JOIN notes ON notes.id = found.id '
          'WHERE 1${_conditions(args)} '
          'ORDER BY ${orderBy(args)} LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  Iterable<StemTerm> get _terms => [for (final branch in _branches) ...branch];

  /// The rowids that match, from the exact table alone for the terms with no
  /// stem and from both for the others; with [within], only those of the rows
  /// from `low` to `high`, which each table seeks to by its rowid.
  String sets(SqlArgs args, {({int low, int high})? within}) =>
      _sets(args, within == null ? '' : _range(within));

  static String _range(({int low, int high}) within) =>
      ' AND rowid BETWEEN ${within.low} AND ${within.high}';

  String _sets(SqlArgs args, [String bound = '']) {
    final branches = [
      for (final branch in _branches) _branch(branch, args, bound),
    ];
    if (branches.length == 1) return branches.single;
    return branches.map((set) => 'SELECT id FROM ($set)').join(' UNION ');
  }

  String _exactSet(String match, String bound) =>
      'SELECT rowid AS id FROM $exactTable '
      'WHERE $exactTable MATCH $match$bound';

  String _union(String exact, String stem, String bound) =>
      '${_exactSet(exact, bound)} UNION '
      'SELECT rowid FROM $stemTable WHERE $stemTable MATCH $stem$bound';

  String _branch(List<StemTerm> terms, SqlArgs args, String bound) {
    final plain = [
      for (final term in terms)
        if (term.stem == null) term.exact,
    ].join(' ');
    final sets = [
      if (plain.isNotEmpty) _exactSet(args.add(plain), bound),
      for (final term in terms)
        if (term.stem != null)
          _union(args.add(term.exact), args.add(term.stem), bound),
    ];
    if (sets.length == 1) return sets.single;
    return sets.map((set) => 'SELECT id FROM ($set)').join(' INTERSECT ');
  }
}
