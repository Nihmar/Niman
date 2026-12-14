import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_request.dart';

/// Draws [entry]'s picture, [size] tall (#1521): the row's thumbnail, the
/// book page's cover. [catalog] is the catalog the entry is of, whose
/// account fetches it.
typedef CatalogThumbnailBuilder = Widget Function(
  BuildContext context,
  Catalog catalog,
  OpdsEntry entry,
  double size,
);

/// Asks for the image at [link] of [catalog]: `LibraryBooks.thumbnail`.
typedef CatalogThumbnailSource = ThumbnailRequest Function(
  Catalog catalog,
  OpdsLink link,
);

/// The builder that draws [CatalogThumbnail]s from [source].
CatalogThumbnailBuilder thumbnailsFrom(CatalogThumbnailSource source) =>
    (context, catalog, entry, size) => CatalogThumbnail(
      source: source,
      catalog: catalog,
      entry: entry,
      size: size,
    );

/// A builder that draws only the placeholder: no library, no network.
Widget placeholderThumbnail(
  BuildContext context,
  Catalog catalog,
  OpdsEntry entry,
  double size,
) => ThumbnailFrame(size: size);

/// A book's picture, asked for when it is first drawn and given up when it
/// leaves the screen, so a row scrolled past fetches nothing. The place is
/// the same size before, while and after the image: nothing moves when it
/// comes, and a book with no picture, or one that cannot be read, keeps the
/// placeholder.
final class CatalogThumbnail extends StatefulWidget {
  /// The picture of [entry] of [catalog], [size] tall.
  const new({
    required this.source,
    required this.catalog,
    required this.entry,
    required this.size,
    super.key,
  });

  /// Where the image is asked for.
  final CatalogThumbnailSource source;

  /// The catalog the entry is of.
  final Catalog catalog;

  /// The book.
  final OpdsEntry entry;

  /// The height drawn.
  final double size;

  /// From this height up the book's cover is preferred to its thumbnail.
  static const double coverFrom = 100;

  /// The image the entry has for a place [size] tall: the thumbnail for a
  /// row, the larger cover for a page, each falling back on the other.
  static OpdsLink? linkOf(OpdsEntry entry, double size) => size >= coverFrom
      ? entry.cover ?? entry.thumbnail
      : entry.thumbnail ?? entry.cover;

  @override
  State<CatalogThumbnail> createState() => _CatalogThumbnailState();
}

final class _CatalogThumbnailState extends State<CatalogThumbnail> {
  ThumbnailRequest? _request;
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _ask();
  }

  @override
  void didUpdateWidget(CatalogThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.catalog.id != widget.catalog.id ||
        oldWidget.entry.id != widget.entry.id ||
        CatalogThumbnail.linkOf(oldWidget.entry, oldWidget.size)?.url !=
            CatalogThumbnail.linkOf(widget.entry, widget.size)?.url) {
      _request?.cancel();
      _bytes = null;
      _ask();
    }
  }

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  void _ask() {
    final link = CatalogThumbnail.linkOf(widget.entry, widget.size);
    if (link == null) {
      _request = null;
      return;
    }
    final request = widget.source(widget.catalog, link);
    _request = request;
    unawaited(
      request.bytes.then((bytes) {
        if (!mounted || !identical(_request, request) || bytes == null) return;
        setState(() => _bytes = bytes);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    return ThumbnailFrame(
      size: widget.size,
      image: bytes == null
          ? null
          : Image.memory(
              bytes,
              key: const Key('catalog-thumbnail-image'),
              fit: BoxFit.cover,
              // Decoded at the size it is drawn, not the picture's own.
              cacheHeight:
                  (widget.size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
              gaplessPlayback: true,
              // A picture that does not decode keeps the placeholder.
              errorBuilder: (_, _, _) => const _Placeholder(),
            ),
    );
  }
}

/// The place of a thumbnail: [size] tall and 0.7 as wide, whatever it holds.
final class ThumbnailFrame extends StatelessWidget {
  /// A place [size] tall, holding [image] or the placeholder.
  const new({required this.size, this.image, super.key});

  /// The height.
  final double size;

  /// The image, once there is one.
  final Widget? image;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('catalog-thumbnail'),
      width: size * 0.7,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
      ),
      child: image ?? const _Placeholder(),
    );
  }
}

final class _Placeholder extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Icon(
    Icons.menu_book_outlined,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}
