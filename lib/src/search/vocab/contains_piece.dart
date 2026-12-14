/// A Contains piece as the index's terms can answer it: its words, folded.
library;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';
import 'package:niman/src/search/vocab/index_token_chars.dart';

/// How many words a piece may span.
const int maxPieceWords = 4;

/// What a piece is made of, or why the terms cannot answer it.
final class ContainsPiece {
  const new _(this.words, this.declined);

  const new _declined(this.declined) : words = const [];

  /// Reads [piece] as typed: folded the way the index folds, then cut at
  /// its spaces into words, every one a run of token characters.
  factory parse(String piece) {
    final folded = foldForIndex(piece);
    if (folded.isEmpty) {
      return const ContainsPiece._declined(ContainsFallbackReason.empty);
    }
    for (final rune in folded.runes) {
      if (rune != 0x20 && !isIndexTokenChar(rune)) {
        return const ContainsPiece._declined(
          ContainsFallbackReason.punctuation,
        );
      }
    }
    final words = folded.split(' ');
    if (words.any((word) => word.isEmpty)) {
      // Nothing between two spaces, or before the first and after the last.
      return ContainsPiece._declined(
        words.every((word) => word.isEmpty)
            ? ContainsFallbackReason.empty
            : ContainsFallbackReason.spacing,
      );
    }
    if (words.length > maxPieceWords) {
      return const ContainsPiece._declined(ContainsFallbackReason.tooManyWords);
    }
    if (words.length > 1 && words.last.runes.length < 2) {
      return const ContainsPiece._declined(ContainsFallbackReason.shortPrefix);
    }
    return ContainsPiece._(words, null);
  }

  /// The words, folded; empty when [declined].
  final List<String> words;

  /// Why the terms cannot answer the piece, or null when they can.
  final ContainsFallbackReason? declined;
}
