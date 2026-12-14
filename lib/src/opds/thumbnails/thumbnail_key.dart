/// What a thumbnail is kept under (#1521).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// The name a thumbnail of [url] is kept under in the cache: the SHA-256 of
/// the address.
String thumbnailKeyOf(Uri url) =>
    sha256.convert(utf8.encode(url.toString())).toString();
