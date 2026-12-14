/// A comic whose pages a catalog serves one by one (#1526).
library;

import 'package:meta/meta.dart';

/// How an entry's pages can be read from the server without downloading the
/// file: what `OpdsEntry.pageStream` holds, whichever version of OPDS the
/// feed speaks.
@immutable
sealed class OpdsPageStream {
  const new();
}

/// OPDS-PSE, the Page Streaming Extension of OPDS 1.2: one address with a
/// placeholder for the page, and how many pages there are.
final class OpdsPageTemplate extends OpdsPageStream {
  /// Pages at [template], [count] of them.
  const new({
    required this.template,
    required this.base,
    required this.count,
    this.lastRead,
  });

  /// The address as the feed wrote it, with its `{pageNumber}` (from 0) and
  /// perhaps a `{maxWidth}`.
  final String template;

  /// What [template] resolves against: the feed's address.
  final Uri base;

  /// How many pages there are (`pse:count`).
  final int count;

  /// The page the server says was read last (`pse:lastRead`), when it does,
  /// as the feed writes it.
  final int? lastRead;
}

/// A Readium manifest of pictures (`application/divina+json`), the way
/// OPDS 2.0 serves the same thing: the manifest's reading order is the
/// pages, with their sizes when it says them.
final class OpdsPageManifest extends OpdsPageStream {
  /// Pages listed by the manifest at [url].
  const new(this.url);

  /// The manifest's address.
  final Uri url;
}
