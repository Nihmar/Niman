import 'dart:async';

import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';

/// A word search that ends with fewer results than this is offered a
/// correction (#1503): none or a couple are what a typo gives, and a page of
/// results is a search that worked.
const int suggestBelowResults = 3;

/// How long the results stay as they are before the vocabulary is asked: a
/// keystroke in that time ends the wait, so typing on never starts an
/// isolate.
const Duration suggestSettle = Duration(milliseconds: 400);

/// How many words of the query are asked about at most, an isolate each.
const int suggestMostWords = 4;

/// A correction of a query: its text with the words that were not in the
/// notes replaced by the nearest that are.
final class DidYouMean {
  /// The corrected [text], whose words at [changed] are the replacements.
  const new(this.text, this.changed);

  /// The whole query, corrected.
  final String text;

  /// Where the replaced words stand in [text].
  final List<QuerySpan> changed;
}

/// "Did you mean…" for the results on screen (#1503): once a word search has
/// ended with few results and the query has settled, each of its words —
/// not the filters, not the phrases — is asked of the index's vocabulary; a
/// word the notes do not hold is replaced by its nearest term, and the whole
/// corrected query is offered.
///
/// A new query, a keystroke or a Stop ends the questions on, in the source
/// (`SearchSource.begin`), and a correction that no longer fits the results
/// is dropped.
final class SearchSuggestions {
  /// Offers corrections; [onChanged] is told when [current] changes.
  new({required this.onChanged});

  /// Called when [current] changed.
  final void Function() onChanged;

  DidYouMean? _current;
  Timer? _timer;
  SearchSource? _asking;
  int _generation = 0;

  /// The correction on offer, or null.
  DidYouMean? get current => _current;

  /// The results of [query] have landed, [results] of them: offers a
  /// correction when they are few.
  void consider(SearchSource source, SearchQuery query, int results) {
    _drop();
    final words = _wordsOf(query);
    if (results >= suggestBelowResults || words.isEmpty) return;
    final generation = ++_generation;
    _timer = Timer(suggestSettle, () {
      _timer = null;
      unawaited(_ask(source, query, words, generation));
    });
  }

  /// Drops the correction and the questions on.
  void cancel() {
    final asking = _asking;
    _drop();
    // The source ends its questions with a new query.
    asking?.begin();
  }

  void _drop() {
    _generation++;
    _timer?.cancel();
    _timer = null;
    _asking = null;
    if (_current != null) {
      _current = null;
      onChanged();
    }
  }

  /// Stops asking, with no one to tell.
  void dispose() {
    _generation++;
    _timer?.cancel();
    _asking?.begin();
  }

  Future<void> _ask(
    SearchSource source,
    SearchQuery query,
    List<QueryWord> words,
    int generation,
  ) async {
    _asking = source;
    final nearest = await Future.wait([
      for (final word in words) source.suggest(word.text, prefix: word.prefix),
    ]);
    if (generation != _generation) return;
    _asking = null;
    final mean = _correct(query.text, words, [
      for (final found in nearest)
        if (found.isEmpty) null else found.first.term,
    ]);
    if (mean == null) return;
    _current = mean;
    onChanged();
  }

  /// The words that can be corrected: every word of every alternative, not a
  /// phrase, first ones first.
  static List<QueryWord> _wordsOf(SearchQuery query) => [
    for (final branch in query.branches)
      for (final word in branch)
        // The index holds a CJK word as bigrams, none of them a word to
        // correct (#1509).
        if (!word.phrase && word.span != null && !hasCjk(word.text)) word,
  ].take(suggestMostWords).toList();

  /// [typed] with [words] replaced by [terms], null where a word has none;
  /// null when none has.
  static DidYouMean? _correct(
    String typed,
    List<QueryWord> words,
    List<String?> terms,
  ) {
    final swaps = <(QuerySpan, String)>[
      for (var i = 0; i < words.length; i++)
        if (terms[i] case final term?) (words[i].span!, term),
    ]..sort((a, b) => a.$1.start.compareTo(b.$1.start));
    if (swaps.isEmpty) return null;
    final out = StringBuffer();
    final changed = <QuerySpan>[];
    var at = 0;
    for (final (span, term) in swaps) {
      out.write(typed.substring(at, span.start));
      changed.add((start: out.length, end: out.length + term.length));
      out.write(term);
      at = span.end;
    }
    out.write(typed.substring(at));
    // The box's text may start with spaces; the corrected one does not.
    final lead = out.length - out.toString().trimLeft().length;
    return DidYouMean(out.toString().trim(), [
      for (final span in changed)
        (start: span.start - lead, end: span.end - lead),
    ]);
  }
}
