/// Contains answered from the index's vocabulary (#1504).
///
/// A piece typed in a Contains search (`ell`) is looked up among the terms
/// the word index holds (`hello`, `bello`, `cell`…); the notes that hold
/// any of them are one `MATCH` away, ranked like any word search. This
/// turns a piece into that sub-expression — or says the notes have to be
/// read instead, and why.
///
/// A piece across two words (`lo wor`) is a phrase: a term that ends in
/// `lo`, then a term that starts with `wor`. The words in between, if any,
/// stand whole.
///
/// The questions run where `VocabularyRunner` runs them, off the UI isolate.
/// The last answer is kept for a few seconds: a piece typed on from the
/// one before it (`ell`, `ello`) holds only terms the earlier one found, so
/// it is answered from them, with no new walk.
library;

import 'package:niman/src/search/vocab/contains_cjk.dart';
import 'package:niman/src/search/vocab/contains_expression.dart';
import 'package:niman/src/search/vocab/contains_lookup.dart';
import 'package:niman/src/search/vocab/contains_piece.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';
import 'package:niman/src/search/vocab/vocabulary_cancelled.dart';
import 'package:niman/src/search/vocab/vocabulary_job.dart';
import 'package:niman/src/search/vocab/vocabulary_requests.dart';
import 'package:niman/src/search/vocab/vocabulary_runner.dart';

/// How many terms a piece may stand for before the notes are read instead.
const int defaultMaxTerms = 500;

/// How long the terms of one piece are reused for the next.
const Duration termsKept = Duration(seconds: 10);

/// Expands Contains pieces into sub-expressions of the library's index.
final class ContainsExpander {
  /// An expander asking `runner`; no more than [maxTerms] terms to a piece.
  new(
    this._runner, {
    this.maxTerms = defaultMaxTerms,
    this.columns = ContainsColumns.body,
    this._now = DateTime.now,
  });

  final VocabularyRunner _runner;
  final DateTime Function() _now;

  /// How many terms a piece may stand for.
  final int maxTerms;

  /// Where the notes are looked in; the text, as the disk scan does.
  final ContainsColumns columns;

  _Kept? _kept;

  /// Forgets the terms kept: the index has changed.
  void invalidate() => _kept = null;

  /// Looks up [piece], as typed (spaces and all: trim it first if the
  /// spaces at its ends are not part of it).
  ContainsLookup expand(String piece) {
    if (cjkContainsPlan(piece, columns) case final plan?) {
      return ContainsLookup.done(plan);
    }
    final parsed = ContainsPiece.parse(piece);
    if (parsed.declined case final reason?) {
      return ContainsLookup.done(ContainsFallback(reason));
    }
    final words = parsed.words;
    final match = words.length == 1 ? TermMatch.contains : TermMatch.suffix;
    final word = words.first;
    final kept = _kept?.answer(match, word, _now());
    final VocabularyJob<List<String>> job;
    try {
      job = kept != null
          ? VocabularyJob<List<String>>.done(kept)
          : _runner.start(TermsRequest(word, match, maxTerms + 1));
    } on Object {
      return ContainsLookup.done(
        const ContainsFallback(ContainsFallbackReason.unavailable),
      );
    }
    return ContainsLookup(_plan(job, match, word, words), onCancel: job.cancel);
  }

  Future<ContainsPlan> _plan(
    VocabularyJob<List<String>> job,
    TermMatch match,
    String word,
    List<String> words,
  ) async {
    final List<String> terms;
    try {
      terms = await job.result;
    } on VocabularyCancelled {
      return const ContainsFallback(ContainsFallbackReason.cancelled);
    } on Object {
      return const ContainsFallback(ContainsFallbackReason.unavailable);
    }
    if (terms.length > maxTerms) {
      return const ContainsFallback(ContainsFallbackReason.tooManyTerms);
    }
    _kept = _Kept(match, word, terms, _now());
    if (terms.isEmpty) return const ContainsExpansion.none();
    if (words.length == 1) {
      return ContainsExpansion(
        expression: anyTermExpression(terms, columns),
        termCount: terms.length,
        exact: true,
      );
    }
    return ContainsExpansion(
      expression: phraseExpression(
        terms,
        words.sublist(1, words.length - 1),
        words.last,
        columns,
      ),
      termCount: terms.length,
      exact: false,
    );
  }
}

/// The complete terms of the last piece looked up.
final class _Kept {
  new(this.match, this.word, this.terms, this.at);

  final TermMatch match;
  final String word;
  final List<String> terms;
  final DateTime at;

  /// The terms that hold [wanted], when the ones kept hold every one of
  /// them: a piece that holds the kept one holds only terms that did.
  List<String>? answer(TermMatch wanted, String piece, DateTime now) {
    if (wanted != match || now.difference(at) > termsKept) return null;
    final holds = switch (match) {
      TermMatch.contains => piece.contains(word),
      TermMatch.suffix => piece.endsWith(word),
    };
    if (!holds) return null;
    return [
      for (final term in terms)
        if (match == TermMatch.contains
            ? term.contains(piece)
            : term.endsWith(piece))
          term,
    ];
  }
}
