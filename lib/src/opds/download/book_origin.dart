/// Where a file of the library came from (#1521).
library;

import 'package:meta/meta.dart';

/// The catalog entry a file of the library was downloaded from: one entry of
/// `<library>/.niman/books.json`.
@immutable
final class BookOrigin {
  /// A file taken from [catalogId]'s entry [entryId] at [url], at [at].
  const new({
    required this.catalogId,
    required this.entryId,
    required this.url,
    required this.at,
  });

  /// Reads an entry of the file; null when it is not one this build can use.
  static BookOrigin? fromJson(Object? json) {
    if (json is! Map) return null;
    final catalog = json[catalogKey];
    final entry = json[entryKey];
    final url = json[urlKey];
    if (catalog is! String || catalog.isEmpty) return null;
    if (entry is! String || entry.isEmpty) return null;
    final at = DateTime.tryParse('${json[atKey]}');
    return BookOrigin(
      catalogId: catalog,
      entryId: entry,
      url: url is String ? url : '',
      at: at ?? DateTime.utc(1970),
    );
  }

  /// The key of the catalog's id, in an entry.
  static const String catalogKey = 'catalog';

  /// The key of the OPDS entry's id.
  static const String entryKey = 'entry';

  /// The key of the acquisition's address.
  static const String urlKey = 'url';

  /// The key of the time the file was taken.
  static const String atKey = 'at';

  /// The catalog's id (`Catalog.id`).
  final String catalogId;

  /// The OPDS entry's own `id`.
  final String entryId;

  /// The acquisition address the file was taken from.
  final String url;

  /// When it was taken, UTC.
  final DateTime at;

  /// The entry as the file holds it.
  Map<String, Object?> toJson() => {
    catalogKey: catalogId,
    entryKey: entryId,
    urlKey: url,
    atKey: at.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is BookOrigin &&
      other.catalogId == catalogId &&
      other.entryId == entryId &&
      other.url == url &&
      other.at == at;

  @override
  int get hashCode => Object.hash(catalogId, entryId, url, at);

  /// Safe to log: no address, a catalog's key may sit in it.
  @override
  String toString() => 'BookOrigin($catalogId)';
}
