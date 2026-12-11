/// "Did you mean…" from the index's vocabulary (#1503): the terms the
/// notes hold that lie near a word that found little or nothing.
///
/// Meant for a word search with zero or few results, once the typist has
/// paused — not for every keystroke. The question runs where
/// `VocabularyRunner` runs it, off the UI isolate, and a job the typist
/// has moved on from is cancelled.
library;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/vocab/index_token_chars.dart';
import 'package:niman/src/search/vocab/near_terms_request.dart';
import 'package:niman/src/search/vocab/suggestion.dart';
import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';
import 'package:niman/src/search/vocab/word_check_request.dart';

export 'package:niman/src/search/vocab/word_check_request.dart' show WordCheck;

/// The shortest word that is offered suggestions: below it, any two words
/// are an edit or two apart.
const int suggestMinLength = 3;

/// The longest word that is held to one edit; a longer one may be two.
const int suggestShortLength = 5;

/// Suggests terms of the library's index for the words typed.
final class WordSuggester {
  /// A suggester asking `runner`; up to [limit] suggestions to a word, of
  /// terms held by [minDocs] notes at least.
  const new(this._runner, {this.limit = 5, this.minDocs = 1});

  final VocabularyRunner _runner;

  /// How many suggestions at most.
  final int limit;

  /// The fewest notes a suggested term is held by. A term in one note is
  /// as likely another typo as a word: raise it on a library that has many.
  final int minDocs;

  /// How many edits a word of [length] letters may be from a suggestion.
  static int maxDistanceOf(int length) =>
      length < suggestMinLength ? 0 : (length <= suggestShortLength ? 1 : 2);

  /// The suggestions for [word]: terms that start with its letter, at most
  /// [maxDistanceOf] edits from it, the nearest first and then the one most
  /// notes hold. None for a word that is not made of letters and digits
  /// (the caller suggests one word at a time), for a short one, or for a
  /// word that is itself a term and has no other near it.
  ///
  /// A word whose first letter is mistyped is not corrected: the terms are
  /// read as one range of the term index, from that letter.
  VocabularyJob<List<Suggestion>> suggest(String word) {
    final folded = foldForIndex(word);
    final length = folded.runes.length;
    if (!isIndexWord(folded) || maxDistanceOf(length) == 0) {
      return VocabularyJob<List<Suggestion>>.done(const []);
    }
    return _runner.start(
      NearTermsRequest(folded, maxDistanceOf(length), minDocs, limit),
    );
  }

  /// The same for a word of a query that found little, asked of the notes
  /// first: a word they hold (when [prefix], one a term starts with — the
  /// word still being typed) is not mistyped, and has no suggestion, however
  /// near another term lies.
  VocabularyJob<WordCheck> check(String word, {bool prefix = false}) {
    final folded = foldForIndex(word);
    final length = folded.runes.length;
    if (!isIndexWord(folded) || maxDistanceOf(length) == 0) {
      return VocabularyJob<WordCheck>.done(WordCheck.unasked);
    }
    return _runner.start(
      WordCheckRequest(
        NearTermsRequest(folded, maxDistanceOf(length), minDocs, limit),
        prefix: prefix,
      ),
    );
  }
}
