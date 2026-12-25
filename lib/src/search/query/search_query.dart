/// A typed search, parsed (#1502): the words it asks for and the filters
/// that go with them.
library;

import 'package:niman/src/search/query/query_filter.dart';
import 'package:niman/src/search/query/query_sort.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';

export 'package:niman/src/search/query/query_filter.dart';
export 'package:niman/src/search/query/query_sort.dart';

/// One word or phrase of a query.
final class QueryWord {
  /// A word, or with `phrase` a `"quoted phrase"`, as [text].
  const new(this.text, {this.phrase = false, this.prefix = false, this.span});

  /// What was typed, without the quotes of a phrase.
  final String text;

  /// Whether it was in quotes: the words have to follow one another.
  final bool phrase;

  /// Whether it also matches the words that start with it: the last word
  /// typed, which grows as the box is typed in.
  final bool prefix;

  /// Where it stands in the text typed, quotes and sign included; null for
  /// a word the parser made up.
  final QuerySpan? span;
}

/// What a typed search asks, in the shape the compiler reads
/// (`query_compiler.dart`).
///
/// The words are alternatives of words that go together (`branches`: the
/// query `a b OR c` has two); what is excluded and the filters apply to every
/// alternative. The filters are groups too: the filters of a group are
/// alternatives (`#a OR #b`), the groups go together.
final class SearchQuery {
  /// A query for [text] with the parts the parser found.
  const new({
    required this.text,
    this.branches = const [],
    this.excluded = const [],
    this.filterGroups = const [],
    this.containsText = '',
    this.sort,
  });

  /// No query at all.
  static const SearchQuery none = SearchQuery(text: '');

  /// The text typed, as it was.
  final String text;

  /// The alternatives of words that go together; none for a query of
  /// filters alone.
  final List<List<QueryWord>> branches;

  /// The words and phrases the notes must not hold (`-draft`).
  final List<QueryWord> excluded;

  /// The filters, grouped: a note passes every group, and a group when it
  /// passes one of its filters.
  final List<List<QueryFilter>> filterGroups;

  /// The words as plain text, what a Contains search looks for.
  final String containsText;

  /// The order it asks for, `sort:when` (#1598); null for the one the screen
  /// has.
  final QuerySort? sort;

  /// Every filter, in the order they were typed.
  List<QueryFilter> get filters =>
      [for (final group in filterGroups) ...group]
        ..sort((a, b) => a.span.start.compareTo(b.span.start));

  /// Whether the query asks for words.
  bool get hasWords => branches.isNotEmpty;

  /// Whether there is nothing to ask: no word, no exclusion, no filter.
  bool get isEmpty =>
      branches.isEmpty && excluded.isEmpty && filterGroups.isEmpty;

  /// Whether the query holds a filter or an exclusion.
  bool get hasRestrictions => excluded.isNotEmpty || filterGroups.isNotEmpty;

  /// Whether the word being typed is a single character: a prefix as wide
  /// as a letter, which the search does not run (`canSearchQuery`). A CJK
  /// character is a word of its own (#1509): it is asked as the bigrams that
  /// start with it, a short list, and never tiny.
  bool get endsInTinyPrefix {
    for (final branch in branches) {
      for (final word in branch) {
        if (word.prefix &&
            !word.phrase &&
            word.text.runes.length < 2 &&
            !hasCjk(word.text)) {
          return true;
        }
      }
    }
    return false;
  }

  /// What a replace puts its replacement in place of: the words as typed,
  /// when the query is one run of them — a query of alternatives has no
  /// single text to replace; null then, and for a query without words.
  String? get replaceTerm {
    if (branches.length != 1) return null;
    return [for (final word in branches.single) word.text].join(' ');
  }

  /// The same filters and exclusions without the words: the notes a Contains
  /// search or a replace looks through.
  SearchQuery get withoutWords => SearchQuery(
    text: text,
    excluded: excluded,
    filterGroups: filterGroups,
    sort: sort,
  );

  /// Whether the notes it names are decided by the filters and exclusions
  /// alone, with no word to match.
  bool get isFiltersOnly => branches.isEmpty && !isEmpty;

  /// [text] with the filter at [span] taken out, and the space it leaves.
  String without(QuerySpan span) {
    var start = span.start;
    var end = span.end;
    if (end < text.length && text[end] == ' ') {
      end++;
    } else if (start > 0 && text[start - 1] == ' ') {
      start--;
    }
    return text.substring(0, start) + text.substring(end);
  }
}
