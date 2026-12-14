/// Whether a typed word is one the notes hold, and if it is not, the terms
/// near it (#1503).
library;

import 'package:niman/src/search/vocab/near_terms_request.dart';
import 'package:niman/src/search/vocab/suggestion.dart';
import 'package:niman/src/search/vocab/vocabulary_request.dart';
import 'package:niman/src/search/vocab/vocabulary_requests.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

/// What the vocabulary says about a typed word.
final class WordCheck {
  /// A word that is [known], or is not and has [suggestions].
  const new({required this.known, required this.suggestions});

  /// A word nothing is asked about.
  static const WordCheck unasked = WordCheck(known: false, suggestions: []);

  /// Whether the notes hold the word — as a term, or for a word still being
  /// typed, as the start of one. A word they hold is not mistyped, however
  /// near another term lies.
  final bool known;

  /// The terms near it, when it is not known.
  final List<Suggestion> suggestions;
}

/// Asks whether a word ([prefix]: as the start of a term) is in the
/// vocabulary, and only when it is not, which terms lie near it ([near]):
/// a word that is a term never costs the walk.
final class WordCheckRequest extends VocabularyRequest<WordCheck> {
  /// Checks the word [near] is about.
  const new(this.near, {required this.prefix});

  /// The question for the terms near the word.
  final NearTermsRequest near;

  /// Whether a term that starts with the word holds it.
  final bool prefix;

  @override
  Future<WordCheck> run(
    CommonDatabase db,
    VocabularyCancelCheck cancelled,
  ) async {
    ensureVocabulary(db);
    final word = near.word;
    final rows = db.select(
      prefix
          ? 'SELECT 1 FROM $vocabularyTable '
                'WHERE term >= ?1 AND term < ?2 LIMIT 1'
          : 'SELECT 1 FROM $vocabularyTable WHERE term = ?1 LIMIT 1',
      [word, if (prefix) pastPrefix(word)],
    );
    if (rows.isNotEmpty) {
      return const WordCheck(known: true, suggestions: []);
    }
    return WordCheck(known: false, suggestions: await near.run(db, cancelled));
  }
}
