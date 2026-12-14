/// The facets that go together.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_facet.dart';

/// The facets of one `opds:facetGroup`, such as the languages or the
/// categories of a feed.
@immutable
final class OpdsFacetGroup {
  /// A group called [name] holding [facets].
  const new({required this.name, required this.facets});

  /// The group's name; empty when the feed gave its facets none.
  final String name;

  /// The facets, in the feed's order.
  final List<OpdsFacet> facets;

  /// The active facet, or null when none is.
  OpdsFacet? get active {
    for (final facet in facets) {
      if (facet.isActive) return facet;
    }
    return null;
  }
}
