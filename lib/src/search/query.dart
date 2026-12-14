/// User text → a safe FTS5 query for the callers that want plain words: the
/// wikilink suggester (`links/note_finder.dart`). The search box has a
/// grammar of its own (`query/query_parser.dart`, #1502).
///
/// User input is **never** a raw FTS expression: every token is quoted
/// (internal quotes doubled), so quotes, hyphens, parentheses, wildcards
/// and FTS operators in the input are literals, not syntax. Only the last
/// token gets the `*` prefix-match suffix (the type-as-you-grow case). A token
/// with CJK characters is asked as the bigrams the index holds them as
/// (`query/word_expression.dart`, #1509).
library;

import 'package:niman/src/search/query/word_expression.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';

/// Builds an FTS5 MATCH expression from [userText], or null when there is
/// no query (empty or whitespace-only input).
///
/// Rules (T-M3-04): split on whitespace; quote each token, doubling
/// internal quotes; append `*` to the last (non-empty) token only. Tokens
/// that are only quote characters are dropped — a plain `"` is not a
/// searchable term and would produce a malformed phrase.
String? buildFtsQuery(String userText) {
  final tokens = userText
      .trim()
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
  if (tokens.isEmpty) return null;
  final out = <String>[];
  for (var i = 0; i < tokens.length; i++) {
    if (hasCjk(tokens[i])) {
      out.add(wordMatch(tokens[i], prefix: i == tokens.length - 1));
      continue;
    }
    final quoted = tokens[i].replaceAll('"', '""');
    // Quote-only tokens cannot name a term — drop them rather than emit a
    // malformed phrase.
    final hasTerm = quoted.contains(RegExp('[^"]'));
    if (!hasTerm) continue;
    out.add(i == tokens.length - 1 ? '"$quoted"*' : '"$quoted"');
  }
  if (out.isEmpty) return null;
  return out.join(' ');
}
