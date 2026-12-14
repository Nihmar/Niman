import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';

/// One feed on the way down a catalog (#1521): the breadcrumb's step, the
/// entries read so far and where the next page is.
final class CatalogLevel {
  /// A step called [title], to be read at [url] — null for the root, which
  /// is read from the catalog's address — or the result of a search.
  new({required this.title, this.url, this.searchOf, this.searchTerms = ''});

  /// What the breadcrumb says.
  final String title;

  /// Where the feed is, null for the root.
  final Uri? url;

  /// The feed this level is the search results of, if it is.
  final OpdsFeed? searchOf;

  /// What was searched.
  final String searchTerms;

  /// The first page of the feed, once read.
  OpdsFeed? feed;

  /// The last page read: where the next one is.
  OpdsFeed? last;

  /// Every entry read, page after page.
  final List<OpdsEntry> entries = [];

  /// The facets of the first page: they do not change with the pages.
  List<OpdsFacetGroup> facets = const [];

  /// Which read of this level is the one that counts: each read takes the
  /// next number, and an answer that comes back under an older one is
  /// dropped.
  int reads = 0;

  /// Whether the first page is being read.
  bool loading = false;

  /// Whether a next page is being read.
  bool loadingMore = false;

  /// Why the first page could not be read.
  OpdsFailure? failure;

  /// Why a next page could not be read.
  OpdsFailure? moreFailure;

  /// Whether there is a next page to read.
  bool get hasMore => last?.next != null;
}
