/// One choice of a facet group.
library;

import 'package:meta/meta.dart';

/// A `rel="http://opds-spec.org/facet"` link: a subset or another order of
/// the feed's publications.
@immutable
final class OpdsFacet {
  /// A facet that leads to [url].
  const new({
    required this.title,
    required this.url,
    this.count,
    this.isActive = false,
  });

  /// What the facet is called.
  final String title;

  /// The feed with the facet applied.
  final Uri url;

  /// How many publications the facet holds (`thr:count`), when the feed
  /// says.
  final int? count;

  /// Whether the feed being read is this facet (`opds:activeFacet`).
  final bool isActive;
}
