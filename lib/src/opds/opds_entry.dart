/// An entry of a feed.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_page_stream.dart';

/// One `<entry>`: a publication or a link to another feed.
@immutable
final class OpdsEntry {
  /// An entry with the given metadata and links.
  const new({
    required this.id,
    required this.title,
    required this.kind,
    this.authors = const [],
    this.summary,
    this.language,
    this.publisher,
    this.issued,
    this.updated,
    this.categories = const [],
    this.cover,
    this.thumbnail,
    this.navigation,
    this.acquisitions = const [],
    this.pageStream,
    this.links = const [],
  });

  /// The entry's `id`, or its title when it has none.
  final String id;

  /// The title.
  final String title;

  /// What the entry is, from its links.
  final OpdsEntryKind kind;

  /// The authors' names.
  final List<String> authors;

  /// The summary or content as plain text, or null.
  final String? summary;

  /// The language, as the feed writes it (`en`, `fr`).
  final String? language;

  /// The publisher's name.
  final String? publisher;

  /// When the publication came out (`dcterms:issued`, `dc:date`, or the
  /// entry's `published`).
  final DateTime? issued;

  /// When the entry last changed.
  final DateTime? updated;

  /// The categories' labels (or terms), in the feed's order.
  final List<String> categories;

  /// The cover image link.
  final OpdsLink? cover;

  /// The thumbnail link.
  final OpdsLink? thumbnail;

  /// The link to the feed this entry opens, for a navigation entry.
  final OpdsLink? navigation;

  /// The acquisition links, in the feed's order.
  final List<OpdsAcquisition> acquisitions;

  /// How its pages can be read from the server one by one, when the catalog
  /// serves them (#1526): null for a book, or a comic that is only a file.
  final OpdsPageStream? pageStream;

  /// Every link of the entry as the feed wrote it.
  final List<OpdsLink> links;

  /// Whether the entry is a door to another feed.
  bool get isNavigation => kind == OpdsEntryKind.navigation;

  /// Whether the entry is a publication.
  bool get isAcquisition => kind == OpdsEntryKind.acquisition;

  /// Whether any of its acquisitions is protected by DRM: the entry is
  /// shown, but that file cannot be downloaded.
  bool get isProtected => acquisitions.any((a) => a.isProtected);

  /// The acquisitions Niman can take, in the feed's order.
  List<OpdsAcquisition> get openable => [
    for (final acquisition in acquisitions)
      if (acquisition.isOpenable) acquisition,
  ];

  /// The cover to show in a list: the thumbnail, else the cover.
  OpdsLink? get preview => thumbnail ?? cover;
}
