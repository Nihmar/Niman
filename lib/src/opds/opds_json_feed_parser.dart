/// Reading an OPDS 2.0 feed document.
library;

import 'dart:convert';

import 'package:niman/src/opds/opds_acquisition_kind.dart';
import 'package:niman/src/opds/opds_date.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_facet.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/opds/opds_feed_links.dart';
import 'package:niman/src/opds/opds_json.dart';
import 'package:niman/src/opds/opds_json_entry_parser.dart';
import 'package:niman/src/opds/opds_json_link_parser.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_search_template.dart';

/// Turns an OPDS 2.0 (Readium) JSON document into an [OpdsFeed], the model
/// the Atom parser fills too.
abstract final class OpdsJsonFeedParser {
  static const String _descriptionType =
      'application/opensearchdescription+xml';
  static const String _publicationType = 'application/opds-publication+json';
  static const List<String> _collections = [
    'navigation',
    'publications',
    'groups',
    'facets',
  ];

  /// Reads [text], the JSON document served at [url].
  ///
  /// A document that is a single publication (OPDS's
  /// `application/opds-publication+json`, which [contentType] may say, or one
  /// that has pictures or an acquisition link and no collection of entries)
  /// comes back as a feed of that one entry. Anything else that is not a feed
  /// throws [OpdsParseFailure].
  static OpdsFeed parse(String text, Uri url, {String? contentType}) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException catch (e) {
      throw OpdsParseFailure('the answer is not a JSON document: ${e.message}');
    }
    final root = OpdsJson.map(decoded);
    if (root == null) {
      throw const OpdsParseFailure(
        'the answer is not an OPDS feed (JSON list)',
      );
    }
    final publication = (contentType ?? '').toLowerCase().startsWith(
      _publicationType,
    );
    if (publication || _isPublication(root)) return _single(root, url);
    if (_isFeed(root)) return _feed(root, url);
    throw const OpdsParseFailure('the answer is not an OPDS feed');
  }

  static bool _isFeed(Map<String, Object?> root) =>
      _collections.any(root.containsKey) ||
      OpdsJson.map(root['metadata']) != null;

  /// A publication document has no collection of entries, and says what it
  /// is by its pictures, its reading order or a link to a file.
  static bool _isPublication(Map<String, Object?> root) {
    if (_collections.any(root.containsKey)) return false;
    if (root.containsKey('images') || root.containsKey('readingOrder')) {
      return true;
    }
    return OpdsJsonLinkParser.all(root['links'], Uri()).any(
      (link) =>
          link.rels.any((rel) => OpdsAcquisitionKind.fromRel(rel) != null),
    );
  }

  static OpdsFeed _single(Map<String, Object?> root, Uri url) {
    final entry = OpdsJsonEntryParser.publication(root, url, document: url);
    if (entry == null) {
      throw const OpdsParseFailure('the answer is not an OPDS publication');
    }
    return OpdsFeed(
      url: url,
      id: entry.id,
      title: entry.title,
      updated: entry.updated,
      entries: [entry],
    );
  }

  static OpdsFeed _feed(Map<String, Object?> root, Uri url) {
    final metadata = OpdsJson.map(root['metadata']) ?? const {};
    final links = OpdsJsonLinkParser.all(root['links'], url);
    OpdsSearchTemplate? template;
    Uri? description;
    for (final link in links) {
      if (!link.hasRel('search')) continue;
      final type = (link.type ?? '').toLowerCase();
      if (link.isTemplate) {
        final found = OpdsSearchTemplate(
          link.href,
          type: link.type,
          syntax: OpdsTemplateSyntax.uriTemplate,
        );
        if (found.hasSearchTerms) template ??= found;
      } else if (type.startsWith(_descriptionType)) {
        description ??= link.url;
      }
    }
    final perPage = OpdsJson.integer(metadata['itemsPerPage']);
    final page = OpdsJson.integer(metadata['currentPage']);
    return OpdsFeed(
      url: url,
      id:
          OpdsJson.text(metadata['identifier']) ??
          _selfOf(links)?.toString() ??
          url.toString(),
      title: OpdsJson.text(metadata['title']) ?? '',
      subtitle:
          OpdsJson.text(metadata['subtitle']) ??
          OpdsJson.text(metadata['subTitle']),
      updated: parseOpdsDate(OpdsJson.text(metadata['modified'])),
      entries: _entries(root, url),
      links: links,
      next: OpdsFeedLinks.rel(links, const ['next']),
      previous: OpdsFeedLinks.rel(links, const ['previous', 'prev']),
      first: OpdsFeedLinks.rel(links, const ['first']),
      last: OpdsFeedLinks.rel(links, const ['last']),
      start: OpdsFeedLinks.rel(links, const ['start']),
      up: OpdsFeedLinks.rel(links, const ['up']),
      searchTemplate: template,
      searchDescription: description,
      facetGroups: _facets(root['facets'], url),
      totalResults: OpdsJson.integer(metadata['numberOfItems']),
      itemsPerPage: perPage,
      startIndex: perPage == null || page == null || page < 1
          ? null
          : (page - 1) * perPage + 1,
    );
  }

  static Uri? _selfOf(List<OpdsLink> links) =>
      OpdsFeedLinks.rel(links, const ['self']);

  /// The entries in the feed's own order: the `navigation`, the
  /// `publications` and the `groups` as the document lists them.
  ///
  /// A group is flattened into the list: a navigation entry named as the
  /// group when it has a `self` link, then its navigation, then its
  /// publications. A publication a feed lists twice (in two groups, say) is
  /// listed once, at its first place, so that an entry's id is the list's
  /// key; the navigation links that share an address are all kept, each with
  /// an id of its own.
  static List<OpdsEntry> _entries(Map<String, Object?> root, Uri url) {
    final entries = <OpdsEntry>[];
    final ids = _Ids();
    for (final key in root.keys) {
      switch (key) {
        case 'navigation':
          _navigation(root[key], url, entries, ids);
        case 'publications':
          _publications(root[key], url, entries, ids);
        case 'groups':
          for (final raw in OpdsJson.list(root[key])) {
            _group(OpdsJson.map(raw), url, entries, ids);
          }
      }
    }
    return entries;
  }

  static void _group(
    Map<String, Object?>? group,
    Uri url,
    List<OpdsEntry> entries,
    _Ids ids,
  ) {
    if (group == null) return;
    final metadata = OpdsJson.map(group['metadata']) ?? const {};
    final title = OpdsJson.text(metadata['title']);
    for (final raw in OpdsJson.list(group['links'])) {
      final link = OpdsJsonLinkParser.parse(raw, url);
      if (link == null || !link.hasRel('self')) continue;
      final summary = OpdsJson.text(metadata['description']);
      final entry = OpdsJsonEntryParser.navigation(
        raw,
        url,
        title: title,
        summary: summary,
      );
      if (entry != null) entries.add(ids.navigation(entry));
      break;
    }
    _navigation(group['navigation'], url, entries, ids);
    _publications(group['publications'], url, entries, ids);
  }

  static void _navigation(
    Object? json,
    Uri url,
    List<OpdsEntry> entries,
    _Ids ids,
  ) {
    for (final raw in OpdsJson.list(json)) {
      final entry = OpdsJsonEntryParser.navigation(raw, url);
      if (entry != null) entries.add(ids.navigation(entry));
    }
  }

  static void _publications(
    Object? json,
    Uri url,
    List<OpdsEntry> entries,
    _Ids ids,
  ) {
    for (final raw in OpdsJson.list(json)) {
      final entry = OpdsJsonEntryParser.publication(raw, url);
      if (entry != null && ids.firstSight(entry)) entries.add(entry);
    }
  }

  /// The facets, grouped as the feed groups them. A facet is the active one
  /// when its link is the feed itself (`rel="self"`), or says it is
  /// (`properties.active`, as Open Library writes it).
  static List<OpdsFacetGroup> _facets(Object? json, Uri url) {
    final groups = <OpdsFacetGroup>[];
    for (final raw in OpdsJson.list(json)) {
      final group = OpdsJson.map(raw);
      if (group == null) continue;
      final facets = <OpdsFacet>[];
      for (final item in OpdsJson.list(group['links'])) {
        final link = OpdsJsonLinkParser.parse(item, url);
        if (link == null || link.isTemplate) continue;
        final properties = OpdsJson.map(OpdsJson.map(item)?['properties']);
        facets.add(
          OpdsFacet(
            title: link.title ?? link.href,
            url: link.url,
            count: OpdsJson.integer(properties?['numberOfItems']),
            isActive: link.hasRel('self') || properties?['active'] == true,
          ),
        );
      }
      if (facets.isEmpty) continue;
      final metadata = OpdsJson.map(group['metadata']);
      groups.add(
        OpdsFacetGroup(
          name: OpdsJson.text(metadata?['title']) ?? '',
          facets: facets,
        ),
      );
    }
    return groups;
  }
}

/// The ids the entries of one feed have taken.
final class _Ids {
  final Set<String> _publications = {};
  final Set<String> _navigation = {};

  /// Whether [entry]'s id was not taken by a publication before; takes it.
  bool firstSight(OpdsEntry entry) => _publications.add(entry.id);

  /// [entry], its id made different from every navigation entry's before
  /// it: two links to one address (a feed that offers the same place under
  /// two names) are two rows.
  OpdsEntry navigation(OpdsEntry entry) {
    var id = entry.id;
    var n = 1;
    while (!_navigation.add(id)) {
      id = '${entry.id}#${++n}';
    }
    if (id == entry.id) return entry;
    return OpdsEntry(
      id: id,
      title: entry.title,
      kind: entry.kind,
      summary: entry.summary,
      navigation: entry.navigation,
      links: entry.links,
    );
  }
}
