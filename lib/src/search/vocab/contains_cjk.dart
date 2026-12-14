/// A Contains piece of CJK characters, answered from the bigrams the index
/// holds them as (#1509).
library;

import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/vocab/contains_expression.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';

/// What the index says of [piece] when it has CJK characters, or null when it
/// has none and the terms answer it as any piece.
///
/// The index holds a run of CJK characters as overlapping bigrams, so no term
/// is longer than two of them: a piece of three or more is in no term, and the
/// terms would answer none. A piece that is one run — any length — is asked as
/// its bigrams (`CjkRun.match`: a character is a prefix over the bigrams that
/// start with it, two are one bigram, more a phrase of them), which finds the
/// notes that hold it as the scan does. A piece with anything else beside the
/// run — a letter, a space, punctuation — is no term and no bigram of the
/// index: the notes are read.
ContainsPlan? cjkContainsPlan(String piece, ContainsColumns columns) {
  if (!hasCjk(piece)) return null;
  final pieces = cjkQueryRuns(piece);
  if (pieces.length != 1 || pieces.single is! CjkRun) {
    return const ContainsFallback(ContainsFallbackReason.cjk);
  }
  final run = pieces.single as CjkRun;
  return ContainsExpansion(
    expression: columns.filter(run.match),
    termCount: run.length,
    exact: true,
  );
}
