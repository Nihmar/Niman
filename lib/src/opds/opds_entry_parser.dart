/// Reading an `<entry>` element.
library;

import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_acquisition_parser.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_link_parser.dart';
import 'package:niman/src/opds/opds_namespaces.dart';
import 'package:niman/src/opds/opds_page_stream_parser.dart';
import 'package:niman/src/opds/opds_plain_text.dart';
import 'package:niman/src/opds/opds_xml.dart';
import 'package:xml/xml.dart';

/// Turns `<entry>` elements into [OpdsEntry]s.
abstract final class OpdsEntryParser {
  static const List<String> _dublinCore = [
    OpdsNamespaces.dcTerms,
    OpdsNamespaces.dcElements,
  ];

  static const String _image = 'http://opds-spec.org/image';
  static const String _thumbnail = 'http://opds-spec.org/image/thumbnail';

  // Older spellings of the same two images: Calibre still writes them, and
  // Stanza-era catalogs use the last two.
  static const List<String> _oldCovers = [
    'http://opds-spec.org/cover',
    'x-stanza-cover-image',
  ];
  static const List<String> _oldThumbnails = [
    'http://opds-spec.org/thumbnail',
    'x-stanza-cover-image-thumbnail',
  ];

  /// The entry [element] describes; its links resolve against [base].
  static OpdsEntry parse(XmlElement element, Uri base) {
    final links = OpdsLinkParser.all(element, base);
    final acquisitions = <OpdsAcquisition>[];
    for (final link in element.atoms('link')) {
      final parsed = OpdsLinkParser.parse(link, base);
      if (parsed == null) continue;
      final acquisition = OpdsAcquisitionParser.parse(link, parsed);
      if (acquisition != null) acquisitions.add(acquisition);
    }
    // A comic served page by page and not as a file is a publication all the
    // same (#1526).
    final stream = OpdsPageStreamParser.parse(element, base);
    final isPublication = acquisitions.isNotEmpty || stream != null;
    final navigation = _navigation(links, hasAcquisitions: isPublication);
    final title = element.atomText('title') ?? '';
    return OpdsEntry(
      id: element.atomText('id') ?? title,
      title: title,
      kind: isPublication
          ? OpdsEntryKind.acquisition
          : navigation != null
          ? OpdsEntryKind.navigation
          : OpdsEntryKind.other,
      authors: [
        for (final author in element.atoms('author')) ?author.atomText('name'),
      ],
      summary: _summary(element),
      language: element.termText('language', _dublinCore),
      publisher: _publisher(element),
      issued: _issued(element),
      updated: parseOpdsDate(element.atomText('updated')),
      categories: [
        for (final category in element.atoms('category'))
          if (category.attribute('label') ?? category.attribute('term')
              case final label? when label.isNotEmpty)
            label,
      ],
      cover: _rel(links, [_image, ..._oldCovers]),
      thumbnail: _rel(links, [_thumbnail, ..._oldThumbnails]),
      navigation: navigation,
      acquisitions: acquisitions,
      pageStream: stream,
      links: links,
    );
  }

  /// The first link whose relation is [rels]' first, then its second…
  static OpdsLink? _rel(List<OpdsLink> links, List<String> rels) {
    for (final rel in rels) {
      for (final link in links) {
        if (link.rel == rel) return link;
      }
    }
    return null;
  }

  /// The link that opens another feed, by what the link says and never by
  /// the feed's own `kind`: a subsection or sort relation; else an Atom
  /// link with no relation at all (Calibre, Calibre-Web, Jellyfin); else,
  /// for an entry with nothing to acquire, an Atom link to a related feed.
  static OpdsLink? _navigation(
    List<OpdsLink> links, {
    required bool hasAcquisitions,
  }) {
    for (final link in links) {
      if (_isSection(link.rel) && !link.isTemplate && !_isImage(link)) {
        return link;
      }
    }
    for (final link in links) {
      if (link.rel == null && link.isAtom) return link;
    }
    if (hasAcquisitions) return null;
    for (final link in links) {
      if ((link.rel == 'related' || link.rel == 'alternate') && link.isAtom) {
        return link;
      }
    }
    return null;
  }

  static bool _isImage(OpdsLink link) =>
      (link.type ?? '').toLowerCase().startsWith('image/');

  static bool _isSection(String? rel) {
    if (rel == null) return false;
    if (rel == 'subsection') return true;
    const prefix = 'http://opds-spec.org/';
    if (!rel.startsWith(prefix)) return false;
    final name = rel.substring(prefix.length);
    return name.startsWith('sort/') ||
        const {
          'subsection',
          'featured',
          'recommended',
          'popular',
          'new',
          'shelf',
          'subscriptions',
          'crawlable',
        }.contains(name);
  }

  static String? _summary(XmlElement element) {
    final summary = element.atom('summary');
    final content = element.atom('content');
    return (summary == null ? null : opdsPlainText(summary)) ??
        (content == null ? null : opdsPlainText(content));
  }

  static String? _publisher(XmlElement element) {
    final dublin = element.termText('publisher', _dublinCore);
    if (dublin != null) return dublin;
    final publisher = element.atom('publisher');
    return publisher?.atomText('name') ?? publisher?.atomText('uri');
  }

  static DateTime? _issued(XmlElement element) {
    for (final text in [
      element.termText('issued', _dublinCore),
      element.termText('date', _dublinCore),
      element.atomText('published'),
    ]) {
      final parsed = parseOpdsDate(text);
      if (parsed != null) return parsed;
    }
    return null;
  }
}
