/// The XML namespaces an OPDS 1.2 feed is written in.
library;

/// The namespace URIs the parser matches elements and attributes against.
abstract final class OpdsNamespaces {
  /// Atom, the feed's own vocabulary.
  static const String atom = 'http://www.w3.org/2005/Atom';

  /// OPDS: facets, indirect acquisition, prices.
  static const String opds = 'http://opds-spec.org/2010/catalog';

  /// The namespace OPDS 0.x and some servers still write for the same
  /// vocabulary (Ebooks libres et gratuits declares `xmlns:opds` so): read
  /// as [opds].
  static const String opdsLegacy = 'http://opds-spec.org/';

  /// Dublin Core terms: issued date, language, publisher.
  static const String dcTerms = 'http://purl.org/dc/terms/';

  /// Dublin Core elements, the older spelling of the same terms.
  static const String dcElements = 'http://purl.org/dc/elements/1.1/';

  /// OpenSearch: totals and the search description.
  static const String openSearch = 'http://a9.com/-/spec/opensearch/1.1/';

  /// OPDS-PSE, the Page Streaming Extension: the `count` and the `lastRead`
  /// of a stream link (#1526).
  static const String pse = 'http://vaemendis.net/opds-pse/ns';

  /// Atom threading: the `thr:count` of a facet.
  static const String thread = 'http://purl.org/syndication/thread/1.0';
}
