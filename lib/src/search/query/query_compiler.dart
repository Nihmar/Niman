/// A [SearchQuery] as SQL on the index (#1502).
///
/// The words are one full-text `MATCH` whose expression is built here, each
/// word and phrase quoted with its quotes doubled, so no typed character is
/// syntax of the index: `AND`, `NEAR(`, `*`, `^`, `title:` and a lone quote
/// are all words. The filters are conditions on `notes`
/// (`query_filter_sql.dart`). A query of filters has no `MATCH` and lists the
/// notes in path order; a query with words ranks them by bm25, the title ten
/// times the body, as the search always has.
library;

import 'package:niman/src/search/query/query_filter_sql.dart';
import 'package:niman/src/search/query/search_query.dart';

/// A statement and the values it binds, in the order `?1`, `?2`, … name them.
typedef QueryStatement = ({String sql, List<Object?> args});

/// How many characters a prefix has at most for the word search to treat it
/// as short (#1039): `co*` over a large library has hundreds of thousands of
/// matches.
const int shortPrefixLength = 4;

/// [text] as a quoted full-text phrase, the quotes in it doubled, so that no
/// character of it is syntax; with [prefix] the words it starts too.
String wordExpression(String text, {bool prefix = false}) =>
    '"${text.replaceAll('"', '""')}"${prefix ? '*' : ''}';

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
CompiledQuery compileQuery(
  SearchQuery query, {
  Map<String, List<String>> folders = const {},
  String? wordsExpression,
}) => CompiledQuery._(query, folders, wordsExpression);

/// A query ready to run: the full-text expression and the statements built
/// over it.
final class CompiledQuery {
  new _(this.query, this._folders, String? words)
    : _raw = words != null,
      match = _match(query, words);

  final bool _raw;

  final Map<String, List<String>> _folders;

  /// The query compiled.
  final SearchQuery query;

  /// The full-text expression of its words and what it leaves out, or null
  /// for a query of filters.
  final String? match;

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

  static const String _markdown = "lower(substr(notes.name, -3)) = '.md'";

  /// The notes the words match, best first, at most [limit]. With [upTo]
  /// only the notes up to that row id (the cut of a short prefix).
  QueryStatement ranked({required int limit, int? upTo}) {
    final args = SqlArgs();
    final matchRef = args.add(match);
    final bound = upTo == null
        ? ''
        : ' AND notes_fts.rowid <= ${args.add(upTo)}';
    final conditions = _where(args);
    return (
      sql:
          'SELECT notes.id, notes.path, notes.name, notes.title '
          'FROM notes_fts JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH $matchRef$bound$conditions '
          'ORDER BY bm25(notes_fts, 10.0, 1.0) LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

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

  /// The notes of a query of filters, in path order: [limit] of them after
  /// the path [after]. With [markdownOnly], only the Markdown notes.
  QueryStatement listed({
    required int limit,
    String? after,
    bool markdownOnly = false,
  }) {
    final args = SqlArgs();
    final conditions = _where(args);
    final cursor = after == null ? '' : ' AND notes.path > ${args.add(after)}';
    return (
      sql:
          'SELECT notes.id, notes.path, notes.name, notes.title FROM notes '
          'WHERE notes.is_dir = 0'
          '${markdownOnly ? ' AND $_markdown' : ''}$conditions$cursor '
          'ORDER BY notes.path LIMIT ${args.add(limit)}',
      args: args.values,
    );
  }

  /// How many notes a query of filters lists.
  QueryStatement count({bool markdownOnly = false}) {
    final args = SqlArgs();
    final conditions = _where(args);
    return (
      sql:
          'SELECT count(*) AS c FROM notes WHERE notes.is_dir = 0'
          '${markdownOnly ? ' AND $_markdown' : ''}$conditions',
      args: args.values,
    );
  }

  /// The paths of every Markdown note the query names, in path order: what a
  /// replace reads when the query has words.
  QueryStatement paths() {
    final args = SqlArgs();
    final matchRef = args.add(match);
    final conditions = _where(args);
    return (
      sql:
          'SELECT notes.path AS path '
          'FROM notes_fts JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH $matchRef AND $_markdown$conditions '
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
  String _where(SqlArgs args) {
    String one(QueryFilter filter) =>
        filterSql(filter, args, folders: _folders);
    final conditions = <String>[
      for (final group in query.filterGroups)
        '(${group.map(one).join(' OR ')})',
    ];
    if (match == null && query.excluded.isNotEmpty) {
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

  /// A word or phrase as a quoted full-text phrase: in quotes, the quotes in
  /// it doubled, and `*` after the closing one for the word still growing.
  static String _term(QueryWord word) =>
      wordExpression(word.text, prefix: word.prefix && !word.phrase);
}
