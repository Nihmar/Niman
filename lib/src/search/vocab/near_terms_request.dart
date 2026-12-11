/// The terms of the vocabulary near a typed word (#1503).
library;

import 'package:niman/src/search/vocab/edit_distance.dart';
import 'package:niman/src/search/vocab/suggestion.dart';
import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:niman/src/search/vocab/vocabulary_requests.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

/// The terms within [maxDistance] edits of [word] (already folded), the
/// nearest and then the most frequent first, at most [limit] of them.
///
/// A term can only be that near if it starts with the word's first letter
/// and is no more than [maxDistance] letters longer or shorter, which the
/// term index answers as one range: the walk is a share of the vocabulary,
/// and the edit distance runs on the terms of the right length alone.
final class NearTermsRequest extends VocabularyRequest<List<Suggestion>> {
  /// Asks for the terms near [word].
  const new(this.word, this.maxDistance, this.minDocs, this.limit);

  /// The typed word, folded.
  final String word;

  /// The most edits a term may be from it.
  final int maxDistance;

  /// The fewest notes a term may be held by.
  final int minDocs;

  /// How many terms at most.
  final int limit;

  @override
  Future<List<Suggestion>> run(
    CommonDatabase db,
    VocabularyCancelCheck cancelled,
  ) async {
    ensureVocabulary(db);
    final measure = EditDistance(word);
    final first = String.fromCharCode(word.runes.first);
    final near = <Suggestion>[];
    final statement = db.prepare(
      'SELECT term, doc FROM $vocabularyTable '
      'WHERE term >= ?1 AND term < ?2 '
      'AND length(term) BETWEEN ?3 AND ?4 AND doc >= ?5',
    );
    try {
      final cursor = statement.selectCursor([
        first,
        pastPrefix(first),
        measure.length - maxDistance,
        measure.length + maxDistance,
        minDocs,
      ]);
      var seen = 0;
      while (cursor.moveNext()) {
        // The letter's terms are one range: look for a cancellation as the
        // rows go by, and give the event loop its turn.
        if (++seen % 4096 == 0) {
          if (cancelled()) throw const VocabularyCancelled();
          await Future<void>.delayed(Duration.zero);
        }
        final term = cursor.current['term'] as String;
        final distance = measure.to(term, maxDistance);
        if (distance == 0 || distance > maxDistance) continue;
        near.add(Suggestion(term, cursor.current['doc'] as int, distance));
      }
    } finally {
      statement.close();
    }
    near.sort();
    return near.length > limit ? near.sublist(0, limit) : near;
  }
}
