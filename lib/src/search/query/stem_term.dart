/// A word or phrase of a query as the two tables are asked it (#1508).
library;

import 'package:niman/src/search/query/query_stems.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/query/word_expression.dart';

/// One word or phrase of a branch of a query.
///
/// A word that has stems is asked of the exact columns as written and as each
/// stem (a note may hold the stem itself as a word), and of the stem table as
/// each stem; a phrase, and a word with no stem, only of the exact columns.
final class StemTerm {
  /// A term asked of the exact columns alone.
  const new exact(this.exact) : stem = null;

  /// A term asked of both tables.
  const new stemmed({required this.exact, required String this.stem});

  /// The expression for `notes_fts`.
  final String exact;

  /// The expression for `stems_fts`; null for a term of the exact columns
  /// alone.
  final String? stem;
}

/// The terms of each branch of [query], or null when no word of it has a
/// stem: then the words as written are all there is to ask.
///
/// The word still being typed keeps its `*` in the exact columns, and is
/// stemmed whole in the stem table, without one: the stem of half a word means
/// nothing, and its prefix already finds the forms that start with it.
List<List<StemTerm>>? stemTermsOf(SearchQuery query, QueryStems stems) {
  var any = false;
  final branches = <List<StemTerm>>[];
  for (final branch in query.branches) {
    final terms = <StemTerm>[];
    for (final word in branch) {
      final base = wordMatch(
        word.text,
        prefix: word.prefix,
        phrase: word.phrase,
      );
      final forms = stems.of(word);
      if (forms.isEmpty) {
        terms.add(StemTerm.exact(base));
        continue;
      }
      any = true;
      final indexed = QueryStems.indexed(word.text);
      final others = [
        for (final form in forms)
          if (form != indexed) wordExpression(form),
      ];
      terms.add(
        StemTerm.stemmed(
          exact: others.isEmpty ? base : '($base OR ${others.join(' OR ')})',
          stem: [for (final form in forms) wordExpression(form)].join(' OR '),
        ),
      );
    }
    branches.add(terms);
  }
  return any ? branches : null;
}
