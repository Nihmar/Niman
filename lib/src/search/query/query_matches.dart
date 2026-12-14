/// What the hits of a query matched, as the screen uses it (#1505).
library;

import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/query/query_needles.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_excerpt.dart' show wordTermsOf;

/// The `terms` an opened hit is shown at (#1045), and the `needles` its
/// passages are read for (#1505).
typedef QueryMatches = ({List<String> terms, List<PassageNeedle> needles});

/// What [query] matched: its words; the one piece of a [contains] search;
/// each word on its own when it was looked for [insideWords] (#1504); and
/// nothing when it has [filters] alone.
QueryMatches queryMatchesOf(
  SearchQuery query, {
  required bool filters,
  required bool contains,
  required bool insideWords,
}) {
  if (filters) return const (terms: [], needles: []);
  if (insideWords) {
    return (terms: insideWordsOf(query), needles: insideWordsNeedlesOf(query));
  }
  if (contains) {
    return (
      terms: [query.containsText],
      needles: containsNeedlesOf(query.containsText),
    );
  }
  return (
    terms: [
      for (final branch in query.branches)
        for (final word in branch)
          for (final part in queryPartsOf(word)) ...wordTermsOf(part),
    ],
    needles: passageNeedlesOf(query),
  );
}
