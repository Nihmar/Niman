/// What a thumbnail is kept under (#1521).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_cache_names.dart';

/// The name a thumbnail of [url], an entry of [catalog], is kept under in the
/// cache: the catalog's hash, the account's, then the SHA-256 of the address.
/// The same key names the fetch of it and a failure to fetch it, so two
/// catalogs with one address do not share what one's account fetched.
String thumbnailKeyOf(Catalog catalog, Uri url) =>
    '${CatalogCacheNames.accountPrefix(catalog)}'
    '${sha256.convert(utf8.encode(url.toString()))}';
