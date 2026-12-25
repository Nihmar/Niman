/// What a search answers with, and the source the UI asks (design.md:
/// search/search_source.dart).
library;

import 'dart:async';

import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/query/search_order.dart';
import 'package:niman/src/search/query/search_query.dart';
import 'package:niman/src/search/search_repo.dart' show SearchRepo;
import 'package:niman/src/search/vocab/suggestion.dart';

/// One ranked search hit.
final class SearchHit {
  /// Creates a hit.
  const new({
    required this.noteId,
    required this.path,
    required this.title,
    required this.snippet,
    this.orderKey,
  });

  /// The note row id (also the FTS rowid).
  final int noteId;

  /// Library-relative note path.
  final String path;

  /// The frontmatter title, or the name without its `.md` or `.canvas`.
  final String title;

  /// The text around the first match, with `<mark>`/`</mark>` around it;
  /// empty when there is none to show, or none yet — a word result's
  /// passage is read on demand ([SearchSource.passages]).
  final String snippet;

  /// The note's place in the list it was read from, for a list read a page
  /// at a time: what the next page starts after (`SearchSource.search`).
  final Object? orderKey;
}

/// How far a contains scan has got (#1038): the hits so far, in path
/// order, and how many of the library's notes it has read.
final class ContainsProgress {
  /// A scan that has read [scanned] of [total] notes and found [hits].
  const new({
    required this.hits,
    required this.scanned,
    required this.total,
    this.done = false,
    this.looking = false,
    this.needsScan = false,
    this.ordered = false,
  });

  /// Every hit found so far, in path order.
  final List<SearchHit> hits;

  /// How many notes have been read.
  final int scanned;

  /// How many notes the scan reads in all.
  final int total;

  /// Whether the scan is over: it found enough hits, or read every note.
  final bool done;

  /// Whether the index's terms are still being looked up, before any note is
  /// read (#1504): the answer is the index's, or else the scan starts.
  final bool looking;

  /// Whether the index could not answer, and nothing was read: only a scan of
  /// the notes can (`SearchSource.searchInsideWords`, #1504). Always with
  /// [done] and no hits.
  final bool needsScan;

  /// Whether [hits] are in the order asked for: the index's answer is, a scan
  /// of the notes gives them in path order as it reads.
  final bool ordered;
}

/// The search data source the UI talks to: FTS word search and the
/// contains scan, both with the invocation-id guard.
///
/// [SearchRepo] is the production implementation over drift; widget tests
/// inject a fake.
abstract interface class SearchSource {
  /// Starts a new query; the previous one's results are superseded.
  int begin();

  /// Whether [id] is still the latest query (results are still wanted).
  bool isCurrent(int id);

  /// The notes [query] names in [order]: with words, the first [limit] of
  /// them; without, the filters' notes, [limit] of them after [after], the
  /// last hit of the page before. [id] from [begin]; superseded queries return
  /// no hits. A null [id] is a read outside the typed sequence — the Home's
  /// search tile (#535) — which supersedes nothing and is never superseded.
  Future<List<SearchHit>> search(
    SearchQuery query, {
    required int? id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchHit? after,
  });

  /// How many notes a query of filters, without words, names in all; null
  /// when [id] — from [begin], or null for a read outside the typed sequence
  /// — is superseded before it runs or while it runs, or it fails.
  Future<int?> count(SearchQuery query, {required int? id});

  /// How many of the notes [query] names have each value of the field [key],
  /// the value as it is written, null for those that have none; the most
  /// first, at most [limit] of them (#1599).
  Future<List<({String? value, int count})>> tally(
    SearchQuery query,
    String key, {
    int limit = 50,
  });

  /// The frontmatter keys the notes of the library have, lowercased: the
  /// names a `name:value` of the query box can be a filter of.
  Future<Set<String>> fieldKeys();

  /// The contains-mode hits: notes whose text contains [pattern]
  /// (case- and accent-insensitive, a literal string), in path order, each
  /// with an excerpt cut around the first match; with [within], only the
  /// notes its filters and exclusions name. [id] from [begin]; superseded
  /// queries return no hits.
  Future<List<SearchHit>> searchContains(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  });

  /// The contains scan as it goes (#1038): an event after each step with the
  /// hits found so far and how far the scan has read, the last one with
  /// [ContainsProgress.done]. Ends without one when [id] is superseded —
  /// by a new query, or by `begin()` as Stop — within a step of it.
  Stream<ContainsProgress> searchContainsStream(
    String pattern, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
    SearchQuery? within,
  });

  /// A word search that found nothing, run again inside words from the index
  /// alone (#1504): each positive word of [query] is looked up as its own
  /// piece among the index's terms, the notes holding all of them are ranked
  /// like a word search's, and the filters and exclusions narrow them. A word
  /// inside too many terms to list is looked for as typed beside the others. It
  /// never
  /// reads a note: when the index cannot answer for a word (punctuation, a
  /// piece too short, an unreadable vocabulary…) the one event is
  /// [ContainsProgress.needsScan], and the scan is the user's to ask for.
  /// Ends without one when [id] is superseded — by a new query, or by
  /// `begin()` as Stop — which also drops the lookup on.
  Stream<ContainsProgress> searchInsideWords(
    SearchQuery query, {
    required int id,
    int limit = 200,
    SearchOrder order = SearchOrder.relevance,
  });

  /// The best passage of [hit] for [needles], and how many matches it holds
  /// (#1505): read from the note when a row asks for it, so a search answers
  /// with its list and reads only the notes whose rows are shown. Null when
  /// the note has no match (the words are only in the title) or cannot be
  /// read.
  Future<PassageSet?> passages(SearchHit hit, List<PassageNeedle> needles);

  /// Fires when the index changed: notes were written, renamed or deleted.
  /// What was read of the notes for results on screen is old after it.
  Stream<void> get changes;

  /// The terms of the index's vocabulary near [word] (#1503), the nearest
  /// first, for a query that found little: none when the notes hold the word
  /// itself — as the start of a term when [prefix], the word still being
  /// typed — when nothing lies near it, when the vocabulary cannot be read,
  /// and when the question is dropped: a new `begin()` ends the ones on.
  Future<List<Suggestion>> suggest(String word, {bool prefix = false});
}
