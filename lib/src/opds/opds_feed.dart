/// A catalog page.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_search_template.dart';

/// One OPDS feed document: a page of entries with the links that lead on.
///
/// A feed has no kind of its own. Whether an entry is a publication or a
/// door to another feed is the entry's ([OpdsEntry.kind]): servers label
/// their feeds wrongly, and a page can mix both.
@immutable
final class OpdsFeed {
  /// A feed read from [url].
  const new({
    required this.url,
    required this.id,
    required this.title,
    this.subtitle,
    this.updated,
    this.entries = const [],
    this.links = const [],
    this.next,
    this.previous,
    this.first,
    this.last,
    this.start,
    this.up,
    this.searchTemplate,
    this.searchDescription,
    this.facetGroups = const [],
    this.totalResults,
    this.itemsPerPage,
    this.startIndex,
  });

  /// The address the feed was read from; its relative links resolve
  /// against it.
  final Uri url;

  /// The feed's `id`, or its address when it has none.
  final String id;

  /// The title.
  final String title;

  /// The subtitle.
  final String? subtitle;

  /// When the feed last changed.
  final DateTime? updated;

  /// The entries of this page, in the feed's order.
  final List<OpdsEntry> entries;

  /// Every link of the feed as written.
  final List<OpdsLink> links;

  /// The next page (`rel="next"`), loaded on demand.
  final Uri? next;

  /// The previous page (`rel="previous"`, or Kavita's `prev`).
  final Uri? previous;

  /// The first page.
  final Uri? first;

  /// The last page.
  final Uri? last;

  /// The catalog's root.
  final Uri? start;

  /// The parent feed.
  final Uri? up;

  /// A search template the feed carries itself (a `rel="search"` link whose
  /// address has a `{searchTerms}`), or null.
  final OpdsSearchTemplate? searchTemplate;

  /// The OpenSearch description to fetch for a template, or null.
  final Uri? searchDescription;

  /// The facets, grouped as the feed groups them.
  final List<OpdsFacetGroup> facetGroups;

  /// The total number of results (`opensearch:totalResults`).
  final int? totalResults;

  /// How many entries a page holds (`opensearch:itemsPerPage`).
  final int? itemsPerPage;

  /// The index of this page's first entry (`opensearch:startIndex`).
  final int? startIndex;

  /// Whether another page follows.
  bool get hasNext => next != null;

  /// Whether the catalog can be searched from here.
  bool get isSearchable => searchTemplate != null || searchDescription != null;

  /// Whether any entry of the page is a publication.
  bool get hasAcquisitions => entries.any((e) => e.isAcquisition);
}
