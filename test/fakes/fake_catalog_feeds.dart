import 'dart:async';

import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_acquisition_kind.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';

/// A catalog held in memory (#1521): the feed at each address, a search, and
/// answers a test holds back until it releases them — so that what is on
/// screen while a feed is being read, or when two reads cross, is the
/// test's to decide and never a matter of timing.
final class FakeCatalogFeeds implements CatalogFeeds {
  /// A catalog whose root is [root].
  new(this.rootFeed);

  /// The root feed.
  final OpdsFeed rootFeed;

  /// The feeds by address, or the failure that address answers with.
  final Map<Uri, Object> answers = {};

  /// The results of a search, by terms.
  final Map<String, Object> searches = {};

  /// Every address asked for, in order.
  final List<Uri> asked = [];

  /// The terms searched, in order.
  final List<String> searched = [];

  /// What the root answers with instead of its feed, when set.
  Object? rootFailure;

  /// Whether the catalog was let go of.
  bool closed = false;

  final Map<Uri, List<Completer<OpdsFeed>>> _held = {};
  final Set<Uri> _holding = {};

  /// The next answer for [url] waits for [release].
  void hold(Uri url) => _holding.add(url);

  /// Answers the [index]th held read of [url], the oldest by default, with
  /// [feed] (or fails it with a failure).
  void release(Uri url, Object feed, {int index = 0}) {
    final waiting = _held[url]!.removeAt(index);
    if (feed is OpdsFeed) {
      waiting.complete(feed);
    } else {
      waiting.completeError(feed);
    }
  }

  /// How many reads of [url] wait.
  int waiting(Uri url) => _held[url]?.length ?? 0;

  Future<OpdsFeed> _answer(Uri url, Object? known) {
    if (_holding.contains(url)) {
      final completer = Completer<OpdsFeed>();
      (_held[url] ??= []).add(completer);
      return completer.future;
    }
    return switch (known) {
      final OpdsFeed feed => Future.value(feed),
      final Object failure => Future.error(failure),
      null => throw StateError('no feed at $url'),
    };
  }

  @override
  Future<OpdsFeed> root() => _answer(rootFeed.url, rootFailure ?? rootFeed);

  @override
  Future<OpdsFeed> feed(Uri url) {
    asked.add(url);
    return _answer(url, answers[url]);
  }

  @override
  Future<OpdsFeed> search(OpdsFeed from, String terms) {
    searched.add(terms);
    final url = Uri.parse('https://books.test/search?q=$terms');
    return _answer(url, searches[terms]);
  }

  @override
  void close() => closed = true;
}

/// A feed at [path] of the fake catalog.
OpdsFeed catalogFeed(
  String path, {
  String? title,
  List<OpdsEntry> entries = const [],
  String? next,
  List<OpdsFacetGroup> facets = const [],
  bool searchable = false,
}) => OpdsFeed(
  url: Uri.parse('https://books.test$path'),
  id: 'feed:$path',
  title: title ?? path,
  entries: entries,
  next: next == null ? null : Uri.parse('https://books.test$next'),
  facetGroups: facets,
  searchTemplate: searchable
      ? const OpdsSearchTemplate('https://books.test/search?q={searchTerms}')
      : null,
);

/// A sub-feed row, walked into.
OpdsEntry catalogFolder(String path, String title) => OpdsEntry(
  id: 'folder:$path',
  title: title,
  kind: OpdsEntryKind.navigation,
  navigation: OpdsLink(
    href: path,
    url: Uri.parse('https://books.test$path'),
    rel: 'subsection',
  ),
);

/// An acquisition link of [format].
OpdsAcquisition catalogFormat(
  OpdsFormat format, {
  String? type,
  List<String> indirect = const [],
  int? length,
}) {
  final media =
      type ??
      switch (format) {
        OpdsFormat.epub => 'application/epub+zip',
        OpdsFormat.pdf => 'application/pdf',
        OpdsFormat.azw3 => 'application/x-mobi8-ebook',
        _ => 'application/octet-stream',
      };
  return OpdsAcquisition(
    link: OpdsLink(
      href: '/get/${format.name}',
      url: Uri.parse('https://books.test/get/${format.name}'),
      rel: 'http://opds-spec.org/acquisition',
      type: media,
      length: length,
    ),
    kind: OpdsAcquisitionKind.generic,
    format: format,
    indirectTypes: indirect,
  );
}

/// A book offered in [formats].
OpdsEntry catalogBook(
  String id,
  String title, {
  List<OpdsAcquisition>? formats,
  List<String> authors = const ['Italo Svevo'],
  String? summary,
  OpdsPageStream? pageStream,
}) => OpdsEntry(
  id: id,
  title: title,
  kind: OpdsEntryKind.acquisition,
  authors: authors,
  summary: summary,
  acquisitions: formats ?? [catalogFormat(OpdsFormat.epub)],
  pageStream: pageStream,
);
