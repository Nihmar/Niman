/// Reading a feed document, whichever version of OPDS it is.
library;

import 'dart:convert';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_parser.dart';
import 'package:niman/src/opds/opds_facet.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/opds/opds_feed_links.dart';
import 'package:niman/src/opds/opds_json_feed_parser.dart';
import 'package:niman/src/opds/opds_link_parser.dart';
import 'package:niman/src/opds/opds_namespaces.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:niman/src/opds/opds_xml.dart';
import 'package:xml/xml.dart';

/// Turns the bytes of an OPDS document into an [OpdsFeed]: an Atom feed
/// (OPDS 1.2) or a JSON one (OPDS 2.0), told apart by what the answer is.
abstract final class OpdsFeedParser {
  static const String _facetRel = 'http://opds-spec.org/facet';
  static const String _descriptionType =
      'application/opensearchdescription+xml';

  /// Reads [bytes], the document served at [url] as [contentType], on a
  /// background isolate, so a large feed does not hold up the UI isolate.
  static Future<OpdsFeed> parseInBackground(
    List<int> bytes,
    Uri url, {
    String? contentType,
  }) => runApart(() => parse(bytes, url, contentType: contentType));

  /// Reads [bytes], the document served at [url] as [contentType], here.
  ///
  /// What the document is comes from its first character, not from the
  /// `Content-Type`, which servers get wrong (OPDS 2.0 arrives as
  /// `application/json`, an Atom feed as `text/xml`): `{` is JSON, anything
  /// else is read as XML. [contentType] only tells a single publication from
  /// a feed.
  ///
  /// A document that is a single entry (an OPDS catalog entry document, or a
  /// single publication) comes back as a feed of that one entry. Anything
  /// else that is not a feed throws [OpdsParseFailure].
  static OpdsFeed parse(List<int> bytes, Uri url, {String? contentType}) {
    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    if (text.trimLeft().startsWith('{')) {
      return OpdsJsonFeedParser.parse(text, url, contentType: contentType);
    }
    final XmlDocument document;
    try {
      document = XmlDocument.parse(text);
    } on XmlException catch (e) {
      throw OpdsParseFailure('the answer is not an XML document: ${e.message}');
    }
    final root = document.rootElement;
    return switch (root.localName) {
      'feed' => _feed(root, url),
      'entry' => _single(root, url),
      _ => throw OpdsParseFailure(
        'the answer is not an OPDS feed (a <${root.localName}> document)',
      ),
    };
  }

  static OpdsFeed _single(XmlElement root, Uri url) {
    final entry = OpdsEntryParser.parse(root, url);
    return OpdsFeed(
      url: url,
      id: entry.id,
      title: entry.title,
      updated: entry.updated,
      entries: [entry],
    );
  }

  static OpdsFeed _feed(XmlElement root, Uri url) {
    final links = OpdsLinkParser.all(root, url);
    final entries = <OpdsEntry>[
      for (final entry in root.atoms('entry'))
        OpdsEntryParser.parse(entry, url),
    ];
    OpdsSearchTemplate? template;
    Uri? description;
    for (final link in links) {
      if (!link.hasRel('search')) continue;
      if (link.isTemplate && link.href.contains('{searchTerms')) {
        template ??= OpdsSearchTemplate(link.href, type: link.type);
      } else if ((link.type ?? '').toLowerCase().startsWith(_descriptionType)) {
        description ??= link.url;
      }
    }
    const search = OpdsNamespaces.openSearch;
    return OpdsFeed(
      url: url,
      id: root.atomText('id') ?? url.toString(),
      title: root.atomText('title') ?? '',
      subtitle: root.atomText('subtitle'),
      updated: parseOpdsDate(root.atomText('updated')),
      entries: entries,
      links: links,
      next: OpdsFeedLinks.rel(links, const ['next']),
      previous: OpdsFeedLinks.rel(links, const ['previous', 'prev']),
      first: OpdsFeedLinks.rel(links, const ['first']),
      last: OpdsFeedLinks.rel(links, const ['last']),
      start: OpdsFeedLinks.rel(links, const ['start']),
      up: OpdsFeedLinks.rel(links, const ['up']),
      searchTemplate: template,
      searchDescription: description,
      facetGroups: _facets(root, url),
      totalResults: _count(root, 'totalResults', search),
      itemsPerPage: _count(root, 'itemsPerPage', search),
      startIndex: _count(root, 'startIndex', search),
    );
  }

  static int? _count(XmlElement root, String local, String namespace) =>
      int.tryParse(root.termText(local, [namespace]) ?? '');

  /// The facets, grouped by `opds:facetGroup` in the order the groups first
  /// appear.
  static List<OpdsFacetGroup> _facets(XmlElement root, Uri url) {
    final groups = <String, List<OpdsFacet>>{};
    for (final element in root.atoms('link')) {
      if (element.attribute('rel')?.trim() != _facetRel) continue;
      final link = OpdsLinkParser.parse(element, url);
      if (link == null) continue;
      final name = element.attribute('facetGroup', OpdsNamespaces.opds);
      final count = element.attribute('count', OpdsNamespaces.thread);
      final active = element.attribute('activeFacet', OpdsNamespaces.opds);
      groups
          .putIfAbsent(name ?? '', () => [])
          .add(
            OpdsFacet(
              title: link.title ?? link.href,
              url: link.url,
              count: int.tryParse(count ?? ''),
              isActive: active == 'true',
            ),
          );
    }
    return [
      for (final group in groups.entries)
        OpdsFacetGroup(name: group.key, facets: group.value),
    ];
  }
}
