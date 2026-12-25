/// A [SearchQuery] as SQL on the index (#1502).
///
/// The words are one full-text `MATCH` whose expression is built here, each
/// word and phrase quoted with its quotes doubled, so no typed character is
/// syntax of the index: `AND`, `NEAR(`, `*`, `^`, `title:` and a lone quote
/// are all words. The filters are conditions on `notes`
/// (`query_filter_sql.dart`). A query of filters has no `MATCH` and lists the
/// notes in path order; a query with words ranks them (`ranked_notes.dart`)
/// from their bm25, weighted by column (`db/notes_fts.dart`).
library;

import 'package:niman/src/db/notes_fts.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/search/note_scan.dart' show textFilesSql;
import 'package:niman/src/search/query/query_filter_sql.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/query/stem_queries.dart';
import 'package:niman/src/search/query/stem_term.dart';
import 'package:niman/src/search/query/word_expression.dart';

export 'package:niman/src/search/query/word_expression.dart';

/// A statement and the values it binds, in the order `?1`, `?2`, … name them.
typedef QueryStatement = ({String sql, List<Object?> args});

/// A row of a list in some order: its id, and its place in the order
/// (`order_key`). Paths are unique, so in path order the id is not read.
typedef OrderedRow = ({int id, Object orderKey});

/// How many words may stand between the words of a query for them to count as
/// close together (#1506).
const int nearWords = 10;

/// How many characters a prefix has at most for the word search to treat it
/// as short (#1039): `co*` over a large library has hundreds of thousands of
/// matches.
const int shortPrefixLength = 4;

/// Compiles [query] into the statements that answer it.
///
/// [folders] maps the folders typed in `in:` to the paths they name in the
/// library, in whatever case (`resolveFolders`); a folder it does not list is
/// taken as typed.
///
/// [wordsExpression] stands in for the words: a full-text expression the
/// engine has already built, joined as it is to the filters and to what the
/// query leaves out, and ranked like the words of a search (a Contains piece
/// answered from the index's terms, `vocab/contains_expander.dart`). It is
/// never made from typed text: the terms in it are quoted by whoever built
/// it. A query that has words of its own ignores its words then.
///
/// With [stems], each word of the query is also asked of the index as the
/// stems it has in those languages (#1508); [CompiledQuery.stemmed] has the
/// statements for it, and every other statement keeps to the words as written.
CompiledQuery compileQuery(
  SearchQuery query, {
  Map<String, List<String>> folders = const {},
  String? wordsExpression,
  QueryStems? stems,
}) => CompiledQuery._(query, folders, wordsExpression, stems);

/// A query ready to run: the full-text expression and the statements built
/// over it.
final class CompiledQuery {
  new _(this.query, this._folders, String? words, this._stems)
    : _raw = words != null,
      match = _match(query, words);

  final QueryStems? _stems;

  final bool _raw;

  final Map<String, List<String>> _folders;

  /// The query compiled.
  final SearchQuery query;

  /// The full-text expression of its words and what it leaves out, or null
  /// for a query of filters.
  final String? match;

  /// The statements for the notes that hold a form of each word, or null when
  /// the query has no word with a stem (#1508).
  late final StemQueries? stemmed = _stemmed();

  StemQueries? _stemmed() {
    final stems = _stems;
    // An expression the engine built is a list of whole terms.
    if (_raw || stems == null || match == null) return null;
    final terms = stemTermsOf(query, stems);
    return terms == null
        ? null
        : StemQueries(terms, (args) => _where(args, excludes: true));
  }

  /// Whether the last word is a prefix of at most [shortPrefixLength]
  /// characters: the case whose matches are most of the library, which the
  /// ranking cuts (#1039).
  bool get endsInShortPrefix {
    // An expression from the engine is a bounded list of whole terms.
    if (_raw) return false;
    for (final branch in query.branches) {
      for (final word in branch) {
        if (word.prefix &&
            !word.phrase &&
            word.text.runes.length <= shortPrefixLength) {
          return true;
        }
      }
    }
    return false;
  }

  static const String _hitColumns =
      'notes.id, notes.path, notes.name, notes.title';

  /// The ids of the best [limit] notes the words match, with the bm25 of each
  /// as `score`, the lower the better: what the ranking orders
  /// (`ranked_notes.dart`). With [upTo] only the notes up to that row id (the
  /// cut of a short prefix).
  QueryStatement best({required int limit, int? upTo}) {
    final args = SqlArgs();
    final matchRef = args.add(match);
    final bound = _upTo(upTo, args);
    final conditions = _where(args);
    return (
      sql:
          'SELECT notes.id, $notesBm25 AS score '
          'FROM notes_fts JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH $matchRef$bound$conditions '
          'ORDER BY score LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// Those of [ids] whose words stand close together, at most [nearWords]
  /// words apart; null when the query is not two or more words that go
  /// together.
  ///
  /// One pass over the index for the whole list: `+rowid` keeps SQLite from
  /// asking the index once per note, which at a million notes is 0.15 s
  /// against half a minute when the last word is a prefix.
  QueryStatement? near(Iterable<int> ids, {int? upTo}) {
    if (_raw || query.branches.length != 1) return null;
    final words = query.branches.single;
    if (words.length < 2 || ids.isEmpty) return null;
    final args = SqlArgs();
    final matchRef = args.add(
      'NEAR(${words.map(_term).join(' ')}, $nearWords)',
    );
    return (
      sql:
          'SELECT rowid AS id FROM notes_fts '
          'WHERE notes_fts MATCH $matchRef${_upTo(upTo, args)} '
          'AND +rowid IN (${ids.join(', ')})',
      args: args.values,
    );
  }

  /// The ids of the notes that [name] is the whole title, file name or alias
  /// of, case aside, among those the filters and the exclusions leave; the
  /// [limit] modified last. They are found by name, so one whose text does
  /// not hold the words (an alias) is found too.
  QueryStatement named(String name, {required int limit}) {
    final args = SqlArgs();
    final nameRef = args.add(name.toLowerCase());
    final conditions = _where(args, excludes: true);
    return (
      sql:
          'SELECT notes.id FROM notes WHERE notes.id IN '
          '(SELECT note_id FROM note_stems WHERE stem = $nameRef UNION '
          'SELECT note_id FROM frontmatter_fields '
          "WHERE key = 'title' AND value = $nameRef) "
          'AND notes.is_dir = 0$conditions '
          'ORDER BY notes.modified DESC LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// The rows of the notes [ids], in no order, with what the ranking reads
  /// of each: `modified`, and `links`, the links to it up to [mostLinks].
  static QueryStatement signals(Iterable<int> ids, {required int mostLinks}) =>
      (
        sql:
            'SELECT $_hitColumns, notes.modified, '
            '(SELECT count(*) FROM (SELECT 1 FROM note_links '
            'WHERE to_note = notes.id AND kind IN ${LinkKind.linksSql} '
            'LIMIT $mostLinks)) AS links '
            'FROM notes WHERE notes.id IN (${ids.join(', ')})',
        args: const [],
      );

  /// The notes the words match, in [order], at most [limit]: by date or by
  /// name every match counts, so a short prefix is not cut.
  ///
  /// The join is a `CROSS JOIN`, which SQLite never turns around: walking the
  /// notes by date and asking the word index about each is half a minute
  /// where reading the matches and sorting them is 0.2 s.
  QueryStatement ordered(SearchOrder order, {required int limit}) {
    final args = SqlArgs();
    final matchRef = args.add(match);
    final conditions = _where(args);
    return (
      sql:
          'SELECT $_hitColumns '
          'FROM notes_fts CROSS JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH $matchRef$conditions '
          'ORDER BY ${_over(order, args)} LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// The order over rows found by their words: the one the query asks for, or
  /// else [order].
  String _over(SearchOrder order, SqlArgs args) =>
      query.sort?.over(args) ?? _by(order).sql;

  /// The notes that hold a form of each word, in [order], at most [limit]:
  /// what by date or by name stands for [ordered] when the query has stems
  /// ([stemmed]), the notes with the words as written among them.
  QueryStatement stemmedOrdered(SearchOrder order, {required int limit}) =>
      stemmed!.ordered(_hitColumns, (args) => _over(order, args), limit: limit);

  static String _upTo(int? upTo, SqlArgs args) =>
      upTo == null ? '' : ' AND notes_fts.rowid <= ${args.add(upTo)}';

  /// How [order] reads in SQL: the column, whether it goes down, and the
  /// whole `ORDER BY`, the row id last where two notes can tie.
  static ({String column, bool down, String sql}) _by(SearchOrder order) =>
      switch (order) {
        SearchOrder.relevance => (
          column: 'notes.path',
          down: false,
          sql: 'notes.path',
        ),
        SearchOrder.modified => (
          column: 'notes.modified',
          down: true,
          sql: 'notes.modified DESC, notes.id DESC',
        ),
        SearchOrder.name => (
          column: 'notes.name_key',
          down: false,
          sql: 'notes.name_key, notes.id',
        ),
      };

  /// The row id of the [rank]-th match in id order: where the ranking of a
  /// short prefix stops.
  QueryStatement edge(int rank) {
    final args = SqlArgs();
    final matchRef = args.add(match);
    final conditions = _where(args);
    return (
      sql:
          'SELECT notes_fts.rowid AS rowid '
          'FROM notes_fts JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH $matchRef$conditions '
          'ORDER BY notes_fts.rowid LIMIT 1 OFFSET ${args.add(rank - 1)}',
      args: args.values,
    );
  }

  /// The notes of a query of filters, in [order] (`relevance` is path order,
  /// there being no words): [limit] of them after the row [after], the last
  /// of the page before. Each row has its place in the order as `order_key`.
  /// With [textOnly], only the Markdown notes, and the [whiteboards] if asked.
  QueryStatement listed({
    required int limit,
    SearchOrder order = SearchOrder.relevance,
    OrderedRow? after,
    bool textOnly = false,
    bool whiteboards = false,
  }) {
    final args = SqlArgs();
    final texts = _texts(only: textOnly, whiteboards: whiteboards);
    final conditions = _where(args);
    final by = _by(order);
    // The place is what the row had when its page was read: a note edited
    // since moves in the list, and the next page still starts where the last
    // one ended.
    final cursor = after == null
        ? ''
        : order == SearchOrder.relevance
        ? ' AND notes.path > ${args.add(after.orderKey)}'
        : ' AND (${by.column}, notes.id) ${by.down ? '<' : '>'} '
              '(${args.add(after.orderKey)}, ${args.add(after.id)})';
    return (
      sql:
          'SELECT $_hitColumns, ${by.column} AS order_key FROM notes '
          'WHERE notes.is_dir = 0'
          '$texts$conditions$cursor '
          'ORDER BY ${by.sql} LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// The notes of a query of filters, in the order it asks for (`sort:`):
  /// [limit] of those that have what it orders by, after the first [skip]; with
  /// [lacking], of those that do not, by path, after the one at [path].
  // ponytail: a page past the first walks those before it again; a keyset over
  // the three columns of a value if lists of a hundred thousand are scrolled.
  QueryStatement sorted({
    required int limit,
    bool lacking = false,
    int skip = 0,
    String? path,
    bool textOnly = false,
    bool whiteboards = false,
  }) {
    final args = SqlArgs();
    final sort = query.sort!;
    final texts = _texts(only: textOnly, whiteboards: whiteboards);
    final conditions = _where(args);
    if (lacking) {
      final after = path == null ? '' : ' AND notes.path > ${args.add(path)}';
      return (
        sql:
            'SELECT $_hitColumns FROM notes '
            'WHERE notes.is_dir = 0 AND ${sort.lacking(args)}'
            '$texts$conditions$after '
            'ORDER BY notes.path LIMIT ${args.add(limit)}',
        args: args.values,
      );
    }
    final (:from, :where, :by) = sort.having(args);
    return (
      sql:
          'SELECT $_hitColumns FROM $from '
          'WHERE notes.is_dir = 0 AND $where$texts$conditions '
          'ORDER BY $by LIMIT ${args.add(limit)} OFFSET ${args.add(skip)}',
      args: args.values,
    );
  }

  static String _texts({required bool only, required bool whiteboards}) =>
      only ? ' AND ${textFilesSql(whiteboards: whiteboards)}' : '';

  /// How many notes a query of filters lists.
  QueryStatement count({bool textOnly = false, bool whiteboards = false}) {
    final args = SqlArgs();
    final texts = _texts(only: textOnly, whiteboards: whiteboards);
    final conditions = _where(args);
    return (
      sql:
          'SELECT count(*) AS c FROM notes WHERE notes.is_dir = 0'
          '$texts$conditions',
      args: args.values,
    );
  }

  /// How many of the notes the query names have each value of the field [key],
  /// the most first, at most [limit] values; those with none are under null.
  QueryStatement tally(String key, {required int limit}) {
    final args = SqlArgs();
    final from = match == null
        ? 'notes WHERE notes.is_dir = 0'
        : 'notes_fts JOIN notes ON notes.id = notes_fts.rowid '
              'WHERE notes_fts MATCH ${args.add(match)}';
    final conditions = _where(args);
    return (
      sql:
          'SELECT f.value AS value, count(*) AS c '
          'FROM (SELECT notes.id AS id FROM $from$conditions) AS found '
          'LEFT JOIN frontmatter_fields f '
          'ON f.note_id = found.id AND f.key = ${args.add(key)} '
          'GROUP BY f.value ORDER BY c DESC LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// The paths of every note and whiteboard the query names, in path order:
  /// what a replace reads when the query has words.
  QueryStatement paths() {
    final args = SqlArgs();
    final matchRef = args.add(match);
    final conditions = _where(args);
    return (
      sql:
          'SELECT notes.path AS path '
          'FROM notes_fts JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH $matchRef AND '
          '${textFilesSql(whiteboards: true)}$conditions '
          'ORDER BY notes.path',
      args: args.values,
    );
  }

  /// ` AND …` for each condition the filters put on `notes`, and for what
  /// the query leaves out when there is no `MATCH` to carry it.
  ///
  /// What the query leaves out is asked of the word index once per statement,
  /// `NOT IN` its matches: the index reads them in one pass, from about 2 ms
  /// for a word in a thousandth of a million notes to 300 ms for one in all of
  /// them. Asked note by note (`NOT EXISTS … rowid = notes.id`) a page of a
  /// rare word costs about the same, but a word that nearly every note has
  /// reads every note to find the few without it: 31 s at a million notes, with
  /// the one connection held all the while.
  ///
  /// With [excludes] it is asked for even when there is a `MATCH`.
  String _where(SqlArgs args, {bool excludes = false}) {
    String one(QueryFilter filter) =>
        filterSql(filter, args, folders: _folders);
    final conditions = <String>[
      for (final group in query.filterGroups)
        '(${group.map(one).join(' OR ')})',
    ];
    if ((match == null || excludes) && query.excluded.isNotEmpty) {
      final words = args.add(_alternatives(query.excluded));
      conditions.add(
        'notes.id NOT IN (SELECT rowid FROM notes_fts '
        'WHERE notes_fts MATCH $words)',
      );
    }
    return [for (final condition in conditions) ' AND $condition'].join();
  }

  static String? _match(SearchQuery query, String? words) {
    if (words != null) {
      if (query.excluded.isEmpty) return words;
      return '($words) NOT (${_alternatives(query.excluded)})';
    }
    if (query.branches.isEmpty) return null;
    final single = query.branches.length == 1;
    final positive = query.branches
        .map((branch) {
          final terms = branch.map(_term).join(' ');
          return single || branch.length == 1 ? terms : '($terms)';
        })
        .join(' OR ');
    if (query.excluded.isEmpty) return positive;
    return '($positive) NOT (${_alternatives(query.excluded)})';
  }

  static String _alternatives(List<QueryWord> words) =>
      words.map(_term).join(' OR ');

  /// A word or phrase as the index holds it (`word_expression.dart`): quoted,
  /// the quotes in it doubled, `*` after the closing one for the word still
  /// growing, and a run of CJK characters as its bigrams.
  static String _term(QueryWord word) =>
      wordMatch(word.text, prefix: word.prefix, phrase: word.phrase);
}
