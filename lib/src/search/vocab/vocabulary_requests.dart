/// The questions the search engines ask of the vocabulary: which terms
/// hold a piece (and `NearTermsRequest`, which terms lie near a word).
///
/// Both read `notes_vocab`, a per-connection `fts5vocab` table over
/// `notes_fts`, made on the connection that asks and gone with it: the
/// index file gets no new table and no schema bump. Its rows are `term`,
/// `doc` (the notes that hold it) and `cnt` (its occurrences); a note's
/// rewrite or deletion takes its terms off the counts, and a term no note
/// holds any longer is not listed.
library;

import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

/// The vocabulary of the library's notes, as the connection sees it.
const String vocabularyTable = 'temp.notes_vocab';

/// Makes the vocabulary table on [db], if it is not there yet.
void ensureVocabulary(CommonDatabase db) => db.execute(
  'CREATE VIRTUAL TABLE IF NOT EXISTS $vocabularyTable USING '
  "fts5vocab(main, 'notes_fts', 'row')",
);

/// A string past every term that starts with [prefix].
String pastPrefix(String prefix) => '$prefix${String.fromCharCode(0x10FFFF)}';

/// How many rows a walk reads between two looks at its cancellation.
const int cancelCheckRows = 4096;

/// How many slices a walk reads between two turns of the event loop, which
/// is when a cancellation can reach the isolate.
const int slicesPerTurn = 32;

/// The slices a walk of the whole vocabulary goes by, each a range of the
/// term index small enough to be read in a millisecond or two: a letter or
/// a digit and the one after it (`ea`, `eb`…), then every 256 code points
/// of the other scripts. A walk cannot be stopped inside a statement that
/// returns no row, so it is the slice that sets how soon it can be stopped.
/// Terms are folded, so there is no capital; every term is in one slice.
final List<(String, String)> vocabularySlices = () {
  const alnum = '0123456789abcdefghijklmnopqrstuvwxyz';
  final bounds = <String>[
    for (final first in alnum.split(''))
      for (final second in ['', ...alnum.split('')]) '$first$second',
    '{',
    for (var c = 0x80; c < 0x20000; c += 0x100)
      if (c < 0xD800 || c >= 0xE000) String.fromCharCode(c),
  ];
  return [
    for (var i = 0; i + 1 < bounds.length; i++) (bounds[i], bounds[i + 1]),
    (bounds.last, pastPrefix('')),
  ];
}();

/// Where in a term a piece of text is looked for.
enum TermMatch {
  /// Anywhere in the term.
  contains,

  /// At the end of the term.
  suffix,
}

/// The terms that hold [word] — folded as the index folds, a run of token
/// characters — in the way [match] says; at most [limit] of them, in term
/// order.
final class TermsRequest extends VocabularyRequest<List<String>> {
  /// Asks for up to [limit] terms, walking [slices] (the whole vocabulary
  /// when not given).
  const new(this.word, this.match, this.limit, {this.slices});

  /// What the terms hold.
  final String word;

  /// Where in a term.
  final TermMatch match;

  /// How many terms at most; the walk stops at the last.
  final int limit;

  /// The ranges of the term index to walk, in order; null for all of them.
  final List<(String, String)>? slices;

  @override
  Future<List<String>> run(
    CommonDatabase db,
    VocabularyCancelCheck cancelled,
  ) async {
    ensureVocabulary(db);
    final length = word.runes.length;
    final statement = db.prepare(switch (match) {
      TermMatch.contains =>
        'SELECT term FROM $vocabularyTable '
            'WHERE term >= ?1 AND term < ?2 AND instr(term, ?3) > 0 '
            'LIMIT ?4',
      TermMatch.suffix =>
        'SELECT term FROM $vocabularyTable '
            'WHERE term >= ?1 AND term < ?2 AND substr(term, ?5) = ?3 '
            'AND length(term) >= ?6 LIMIT ?4',
    });
    final terms = <String>[];
    var sliceCount = 0;
    var rows = 0;
    try {
      for (final (from, to) in slices ?? vocabularySlices) {
        if (cancelled()) throw const VocabularyCancelled();
        final left = limit - terms.length;
        final cursor = statement.selectCursor(switch (match) {
          TermMatch.contains => [from, to, word, left],
          TermMatch.suffix => [from, to, word, left, -length, length],
        });
        while (cursor.moveNext()) {
          terms.add(cursor.current['term'] as String);
          if (++rows % cancelCheckRows == 0) {
            if (cancelled()) throw const VocabularyCancelled();
            await Future<void>.delayed(Duration.zero);
          }
        }
        if (terms.length >= limit) break;
        if (++sliceCount % slicesPerTurn == 0) {
          await Future<void>.delayed(Duration.zero);
        }
      }
    } finally {
      statement.close();
    }
    return terms;
  }
}
