/// A catalog's answer whose body is still on its way.
library;

import 'package:meta/meta.dart';

/// A successful answer read as a stream: what the headers say, and the body
/// as it arrives (see `OpdsTransport.stream`).
@immutable
final class OpdsStream {
  /// An answer served at [url] whose body is [body].
  const new({
    required this.url,
    required this.body,
    this.contentLength,
    this.contentType,
  });

  /// The address that answered, after any redirects.
  final Uri url;

  /// The body's length as the server announced it; null when it did not.
  final int? contentLength;

  /// The `Content-Type`, without parameters, when the server sent one.
  final String? contentType;

  /// The body. Listened to once; failures arrive as `OpdsFailure`s.
  final Stream<List<int>> body;
}
