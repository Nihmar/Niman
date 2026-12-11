/// What a catalog answered.
library;

import 'dart:typed_data';

import 'package:meta/meta.dart';

/// A successful answer: the body, and where it finally came from.
@immutable
final class OpdsResponse {
  /// An answer of [bytes] served at [url].
  const new({required this.bytes, required this.url, this.contentType});

  /// The body, as served.
  final Uint8List bytes;

  /// The address that answered, after any redirects: the one relative links
  /// resolve against.
  final Uri url;

  /// The `Content-Type`, when the server sent one.
  final String? contentType;
}
