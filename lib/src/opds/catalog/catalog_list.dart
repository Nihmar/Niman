/// The catalogs of a library.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/settings/json_equality.dart';
import 'package:niman/src/opds/catalog/catalog.dart';

/// The `catalogs` of `<library>/.niman/settings.json`: an object keyed by
/// the catalogs' ids, in the order they were added.
///
/// ```json
/// "catalogs": {
///   "9f3a6c1d0b27e845": {
///     "name": "calibre-web",
///     "url": "https://books.example.org/opds",
///     "user": "reader"
///   }
/// }
/// ```
///
/// Keyed by id so that two devices that change different catalogs, or
/// different fields of one, merge without a conflict (`mergeSettingsJson`).
/// Reading is tolerant: an entry that is not a catalog this build can use
/// is not listed, and is written back as it was, so a file edited by hand
/// or by a newer build loses nothing.
@immutable
final class CatalogList {
  /// A list of [items], in order, over the [unreadable] entries of the
  /// file by id.
  const new([this.items = const [], this.unreadable = const {}]);

  /// Reads the value of the `catalogs` key; anything but an object is no
  /// catalogs.
  factory fromJson(Object? json) {
    if (json is! Map) return const CatalogList();
    final items = <Catalog>[];
    final unreadable = <String, Object?>{};
    for (final entry in json.entries) {
      final id = entry.key.toString();
      final catalog = Catalog.fromJson(id, entry.value);
      if (catalog == null) {
        unreadable[id] = entry.value;
      } else {
        items.add(catalog);
      }
    }
    return CatalogList(items, unreadable);
  }

  /// The catalogs, in the order they were added.
  final List<Catalog> items;

  /// The entries the file has that are not catalogs, by id, kept as they
  /// were.
  final Map<String, Object?> unreadable;

  /// Whether there is no catalog and nothing kept: the key is not written.
  bool get isEmpty => items.isEmpty && unreadable.isEmpty;

  /// The catalog [id], or null when there is none.
  Catalog? byId(String id) {
    for (final catalog in items) {
      if (catalog.id == id) return catalog;
    }
    return null;
  }

  /// This list with [catalog] added at the end, or replacing the one that
  /// has its id.
  CatalogList put(Catalog catalog) {
    final at = items.indexWhere((c) => c.id == catalog.id);
    return CatalogList([
      for (var i = 0; i < items.length; i++)
        if (i == at) catalog else items[i],
      if (at < 0) catalog,
    ], unreadable);
  }

  /// This list without the catalog [id] (itself when there is none).
  CatalogList removed(String id) => byId(id) == null
      ? this
      : CatalogList([
          for (final catalog in items)
            if (catalog.id != id) catalog,
        ], unreadable);

  /// This list with the catalog [id] changed by [change]; itself when
  /// there is none.
  CatalogList changed(String id, Catalog Function(Catalog) change) {
    final found = byId(id);
    return found == null ? this : put(change(found));
  }

  /// The value to write under `catalogs`: the catalogs by id, then the
  /// entries kept as they were.
  Map<String, Object?> toJson() => {
    for (final catalog in items) catalog.id: catalog.toJson(),
    for (final entry in unreadable.entries)
      if (byId(entry.key) == null) entry.key: entry.value,
  };

  @override
  bool operator ==(Object other) =>
      other is CatalogList &&
      jsonDeepEquals(toJson(), other.toJson()) &&
      _sameOrder(other);

  bool _sameOrder(CatalogList other) {
    if (items.length != other.items.length) return false;
    for (var i = 0; i < items.length; i++) {
      if (items[i].id != other.items[i].id) return false;
    }
    return true;
  }

  @override
  int get hashCode => jsonStableHash(toJson());
}
