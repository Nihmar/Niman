/// How the files a device keeps for a catalog are named (#1526).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:niman/src/opds/catalog/catalog.dart';

/// The start of the name of a file kept for a catalog: the catalog's hash,
/// then the account's (its origin and its user), then whatever the file is of.
///
/// Both caches that keep what a catalog's account fetched — the pictures of
/// its rows and the pages of its comics — are named so: one catalog's files
/// are never served to another, nor one account's to another of the same
/// catalog, and everything of a catalog goes together by the first part.
abstract final class CatalogCacheNames {
  /// The start of the name of every file of the catalog [catalogId].
  static String catalogPrefix(String catalogId) => '${hash(catalogId, 16)}.';

  /// The start of the name of every file of [catalog] fetched with the account
  /// it has now: its address's origin and its user.
  static String accountPrefix(Catalog catalog) =>
      '${catalogPrefix(catalog.id)}'
      '${hash('${catalog.origin}\u0000${catalog.user}', 12)}.';

  /// The first [length] hex digits of the SHA-256 of [text].
  static String hash(String text, int length) =>
      sha256.convert(utf8.encode(text)).toString().substring(0, length);
}
