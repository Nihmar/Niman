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
  /// as the feed writes it: counted from 1, where `{pageNumber}` is counted
  /// from 0.
  final int? lastRead;

  /// What the template holds the page's number in.
  static const String pageHole = '{pageNumber}';

  /// What the template holds the widest the page is wanted in.
  static const String widthHole = '{maxWidth}';

  /// The width asked for when the reader gives no bound: the widest picture
  /// a device draws as one texture, so a server that scales to it never
  /// sends less than the page can show.
  static const int widestPicture = 16384;

  /// Whether the server can send a page narrower than it is stored: a page
  /// asked at another width is then another file.
  bool get takesWidth => template.contains(widthHole);

  /// Where page [index] (from 0) is, at most [maxWidth] pixels wide when the
  /// template takes a width ([widestPicture] for 0).
  Uri urlOf(int index, {int maxWidth = 0}) => base.resolve(
    template
        .replaceAll(pageHole, '$index')
        .replaceAll(widthHole, '${maxWidth > 0 ? maxWidth : widestPicture}'),
  );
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
