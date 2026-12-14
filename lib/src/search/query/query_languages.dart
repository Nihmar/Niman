/// The languages a query is stemmed in (#1508).
library;

import 'package:drift/drift.dart' show QueryRow;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/tokens/stem_language.dart';

/// The library's languages together with those its notes name.
///
/// A note is stemmed in its own `lang:` when it has one, so a query has to
/// ask for the stems of every language a note was stemmed in: the library's
/// spell-check languages and the `lang:` values the notes have. They are one
/// skip scan of the frontmatter fields, kept until the index changes.
final class QueryLanguages {
  /// Reads the notes' languages from [_db]; [_library] says the library's.
  new(this._db, this._library);

  final IndexDatabase _db;
  final Set<StemLanguage> Function() _library;

  Set<StemLanguage>? _notes;

  /// Counts the changes of the index: a read of the notes' languages that
  /// began before one is old when it lands, and is not kept.
  int _generation = 0;

  /// The library's own languages: the ones a note that names none is stemmed
  /// in.
  Set<StemLanguage> library() => _library();

  /// The index changed: a note may have gained or lost a language.
  void invalidate() {
    _generation++;
    _notes = null;
  }

  /// The languages the library's notes are stemmed in, in the order of
  /// [StemLanguage]: where there are none, a query is asked of the words as
  /// written alone.
  Future<List<StemLanguage>> all() async {
    final library = _library();
    var notes = _notes;
    if (notes == null) {
      final generation = _generation;
      notes = await _noteLanguages();
      // Used by this query, kept only if the index has not changed since the
      // read began.
      if (generation == _generation) _notes = notes;
    }
    return [
      for (final language in StemLanguage.values)
        if (library.contains(language) || notes.contains(language)) language,
    ];
  }

  /// The stems of a query's words in [all].
  Future<QueryStems> stems() async {
    final languages = await all();
    return languages.isEmpty ? QueryStems.none : QueryStems(languages);
  }

  Future<Set<StemLanguage>> _noteLanguages() async {
    final List<QueryRow> rows;
    try {
      rows = await _db
          .customSelect(
            'WITH RECURSIVE v(value) AS '
            "(SELECT min(value) FROM frontmatter_fields WHERE key = 'lang' "
            'UNION ALL SELECT (SELECT min(value) FROM frontmatter_fields '
            "WHERE key = 'lang' AND value > v.value) FROM v "
            'WHERE v.value IS NOT NULL) '
            'SELECT value FROM v WHERE value IS NOT NULL',
          )
          .get();
    } on Object {
      // No field table to read: the library's languages alone.
      return const {};
    }
    return {
      for (final row in rows) ?StemLanguage.fromTag(row.read<String>('value')),
    };
  }
}
