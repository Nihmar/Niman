/// Reading the publications and navigation links of an OPDS 2.0 document.
library;

import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_acquisition_kind.dart';
import 'package:niman/src/opds/opds_acquisition_parser.dart';
import 'package:niman/src/opds/opds_date.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_json.dart';
import 'package:niman/src/opds/opds_json_images.dart';
import 'package:niman/src/opds/opds_json_link_parser.dart';
import 'package:niman/src/opds/opds_json_page_stream.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_plain_text.dart';

/// Turns the JSON of OPDS 2.0 publications and navigation links into
/// [OpdsEntry]s, the same entries the Atom parser makes.
abstract final class OpdsJsonEntryParser {
  /// The publication [json] describes; its links resolve against [base].
  /// [document] is the address the publication was read from when it is a
  /// document of its own, and null when it is one of a feed's.
  ///
  /// Null when [json] is not an object.
  static OpdsEntry? publication(Object? json, Uri base, {Uri? document}) {
    final object = OpdsJson.map(json);
    if (object == null) return null;
    final metadata = OpdsJson.map(object['metadata']) ?? const {};
    final links = OpdsJsonLinkParser.all(object['links'], base);
    final acquisitions = _acquisitions(object['links'], base);
    final stream = OpdsJsonPageStream.of(
      links,
      metadata,
      object['readingOrder'],
      document: document,
    );
    final images = OpdsJsonImages.choose(object['images'], base);
    final title = OpdsJson.text(metadata['title']) ?? '';
    final summary = OpdsJson.text(metadata['description']);
    return OpdsEntry(
      id: _id(metadata, links, acquisitions, title),
      title: title,
      kind: acquisitions.isNotEmpty || stream != null
          ? OpdsEntryKind.acquisition
          : OpdsEntryKind.other,
      authors: OpdsJson.texts(metadata['author']),
      summary: summary == null ? null : opdsPlainTextOfString(summary),
      language: OpdsJson.texts(metadata['language']).firstOrNull,
      publisher: OpdsJson.texts(metadata['publisher']).firstOrNull,
      issued: parseOpdsDate(OpdsJson.text(metadata['published'])),
      updated: parseOpdsDate(OpdsJson.text(metadata['modified'])),
      categories: OpdsJson.texts(metadata['subject']),
      cover: images.cover,
      thumbnail: images.thumbnail,
      acquisitions: acquisitions,
      pageStream: stream,
      links: links,
    );
  }

  /// The entry that opens the feed [json] links to, called [title] (the
  /// link's own when null), or null when it is no link or leads to no feed.
  static OpdsEntry? navigation(
    Object? json,
    Uri base, {
    String? title,
    String? summary,
  }) {
    final link = OpdsJsonLinkParser.parse(json, base);
    if (link == null || link.isTemplate || !_leadsToFeed(link)) return null;
    final name = title ?? link.title ?? link.url.host;
    return OpdsEntry(
      id: link.url.toString(),
      title: name,
      kind: OpdsEntryKind.navigation,
      summary: summary,
      navigation: link,
      links: [link],
    );
  }

  /// Whether the link's type allows a feed: one that says it is a picture or
  /// a web page does not.
  static bool _leadsToFeed(OpdsLink link) {
    final type = (link.type ?? '').toLowerCase();
    return !type.startsWith('image/') &&
        !type.startsWith('text/html') &&
        !type.startsWith('application/xhtml');
  }

  /// What names the publication, from the most stable: its `identifier`,
  /// else its `self` link, else the file it offers, and only then its title.
  static String _id(
    Map<String, Object?> metadata,
    List<OpdsLink> links,
    List<OpdsAcquisition> acquisitions,
    String title,
  ) {
    final identifier = OpdsJson.text(metadata['identifier']);
    if (identifier != null) return identifier;
    for (final link in links) {
      if (link.hasRel('self') && !link.isTemplate) return link.url.toString();
    }
    if (acquisitions.isNotEmpty) return acquisitions.first.url.toString();
    return title;
  }

  static List<OpdsAcquisition> _acquisitions(Object? json, Uri base) {
    final acquisitions = <OpdsAcquisition>[];
    for (final raw in OpdsJson.list(json)) {
      final link = OpdsJsonLinkParser.parse(raw, base);
      if (link == null ||
          link.isTemplate ||
          OpdsJsonPageStream.isManifest(link)) {
        continue;
      }
      final rel = link.rels.firstWhere(
        (rel) => OpdsAcquisitionKind.fromRel(rel) != null,
        orElse: () => '',
      );
      if (rel.isEmpty) continue;
      final alone = rel == link.rel
          ? link
          : OpdsLink(
              href: link.href,
              url: link.url,
              rel: rel,
              type: link.type,
              title: link.title,
              length: link.length,
            );
      final properties = OpdsJson.map(OpdsJson.map(raw)?['properties']);
      final indirect = <String>[];
      _collect(properties?['indirectAcquisition'], indirect);
      // A server may say the file is behind the link and give the link's own
      // type (Open Library does): then there is nothing behind it.
      indirect.removeWhere((type) => _sameMedia(type, link.type));
      final acquisition = OpdsAcquisitionParser.fromLink(alone, indirect);
      if (acquisition != null) acquisitions.add(acquisition);
    }
    return acquisitions;
  }

  static bool _sameMedia(String a, String? b) {
    String media(String type) => type.split(';').first.trim().toLowerCase();
    return b != null && media(a) == media(b);
  }

  /// The media types of the `indirectAcquisition` objects in [json], however
  /// deeply their `child` lists nest.
  static void _collect(Object? json, List<String> into) {
    for (final raw in OpdsJson.list(json)) {
      final object = OpdsJson.map(raw);
      if (object == null) continue;
      final type = OpdsJson.text(object['type']);
      if (type != null) into.add(type);
      _collect(object['child'], into);
    }
  }
}
