import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';

/// Whether [query] is a search worth running, in Contains mode when
/// [contains] is set.
///
/// A one-character FTS prefix (words mode) expands to every term starting
/// with that letter — a multi-second MATCH on a real library, with every
/// query typed after it queueing behind it (T-M3-09 device report: `"e"*`/
/// `"p"*` took 9–18 s and the follow-up queries "returned nothing"). Two
/// characters is the floor for both modes; in words mode the last (growing)
/// word must be two characters too, whatever came before it. A CJK character
/// is a word by itself (#1509), and runs from one.
///
/// A query of filters and exclusions alone has no prefix to expand: it is an
/// indexed lookup, and `x:1` runs. In Contains mode the filters narrow the
/// scan and the words are what it looks for.
bool canSearchQuery(SearchQuery query, {required bool contains}) {
  final text = query.text.trim();
  if (text.length < 2 && !hasCjk(text)) return false;
  if (contains) {
    final pattern = query.containsText;
    if (pattern.isEmpty) return query.hasRestrictions;
    return pattern.length >= 2 || hasCjk(pattern);
  }
  return !query.isEmpty && !query.endsInTinyPrefix;
}

/// Whether the screen scans the notes for [query]: Contains mode, with
/// something to look for.
bool scansNotes(SearchQuery query, {required bool contains}) =>
    contains && query.containsText.isNotEmpty;

/// Whether a word search of [query] that found nothing is run again inside
/// words by itself (#1504): one run of words (alternatives have no single
/// piece of text to look for) that Contains would run too.
bool retriesInsideWords(SearchQuery query) =>
    query.branches.length == 1 && canSearchQuery(query, contains: true);
