/// Telling a comic whose pages the catalog serves one by one.
library;

import 'package:niman/src/opds/opds_json.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_page_stream.dart';

/// Whether an OPDS 2.0 publication links to a Readium manifest of pictures
/// (#1526), and where.
abstract final class OpdsJsonPageStream {
  /// The media type of a manifest of pictures (the Divina profile).
  static const String divinaType = 'application/divina+json';

  static const String _divinaProfile =
      'https://readium.org/webpub-manifest/profiles/divina';

  /// Whether [link] leads to a manifest of pictures.
  static bool isManifest(OpdsLink link) =>
      (link.type ?? '').toLowerCase().startsWith(divinaType) &&
      !link.isTemplate;

  /// The manifest of the publication whose `links` are [links], `metadata`
  /// [metadata] and `readingOrder` [readingOrder] (the raw JSON), or null.
  ///
  /// It is the link whose type is the Divina one, whatever its relation
  /// (Komga's own `self` is one). A publication that is the manifest itself
  /// (it conforms to the profile, or its reading order is only pictures) is
  /// its `self` link, else [document], the address it was read from.
  static OpdsPageManifest? of(
    List<OpdsLink> links,
    Map<String, Object?> metadata,
    Object? readingOrder, {
    Uri? document,
  }) {
    for (final link in links) {
      if (isManifest(link)) return OpdsPageManifest(link.url);
    }
    if (!_conforms(metadata) && !_onlyPictures(readingOrder)) return null;
    for (final link in links) {
      if (link.hasRel('self') && !link.isTemplate) {
        return OpdsPageManifest(link.url);
      }
    }
    return document == null ? null : OpdsPageManifest(document);
  }

  static bool _conforms(Map<String, Object?> metadata) =>
      OpdsJson.texts(metadata['conformsTo'])
          .any((profile) => profile.toLowerCase() == _divinaProfile);

  static bool _onlyPictures(Object? readingOrder) {
    final items = OpdsJson.list(readingOrder);
    if (items.isEmpty) return false;
    return items.every((item) {
      final type = OpdsJson.text(OpdsJson.map(item)?['type']) ?? '';
      return type.toLowerCase().startsWith('image/');
    });
  }
}
