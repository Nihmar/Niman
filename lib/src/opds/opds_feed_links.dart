/// Finding a feed's own links by relation.
library;

import 'package:niman/src/opds/opds_link.dart';

/// What both versions of OPDS read the same way from a feed's links.
abstract final class OpdsFeedLinks {
  /// The address of the first link that is not a template and whose
  /// relation is [rels]' first, then its second…
  static Uri? rel(List<OpdsLink> links, List<String> rels) {
    for (final rel in rels) {
      for (final link in links) {
        if (link.hasRel(rel) && !link.isTemplate) return link.url;
      }
    }
    return null;
  }
}
