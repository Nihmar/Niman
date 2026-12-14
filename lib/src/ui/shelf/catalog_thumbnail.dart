import 'package:flutter/material.dart';
import 'package:niman/src/opds/opds_entry.dart';

/// Draws an entry's thumbnail, [size] tall (#1521): the seam the download
/// engine's lazy, cached thumbnails plug into. Until then the row draws
/// [placeholderThumbnail].
typedef CatalogThumbnailBuilder = Widget Function(
  BuildContext context,
  OpdsEntry entry,
  double size,
);

/// A book's place where its thumbnail will be: nothing is fetched.
Widget placeholderThumbnail(
  BuildContext context,
  OpdsEntry entry,
  double size,
) {
  final scheme = Theme.of(context).colorScheme;
  return Container(
    key: const Key('catalog-thumbnail'),
    width: size * 0.7,
    height: size,
    decoration: BoxDecoration(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Icon(Icons.menu_book_outlined, color: scheme.onSurfaceVariant),
  );
}
