import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/catalog_format_text.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/strings.dart';

/// A book of a catalog's feed, as a row (#1521, mockup D2): its thumbnail,
/// title, authors and formats, and its state — **Protected by DRM**,
/// **Download**, **In the library**, **Downloading n%**.
///
/// The row draws [state] and calls what it is given: a null [onDownload] is
/// a disabled button, never one that pretends.
final class CatalogEntryRow extends StatelessWidget {
  /// The row of [entry] in [state].
  const new({
    required this.catalog,
    required this.entry,
    required this.state,
    required this.thumbnail,
    required this.onTap,
    this.onDownload,
    this.onCancel,
    this.onRead,
    this.onReadOnline,
    this.selected = false,
    super.key,
  });

  /// The catalog the book is of.
  final Catalog catalog;

  /// The book.
  final OpdsEntry entry;

  /// What the row says and offers.
  final CatalogRowState state;

  /// Draws the thumbnail.
  final CatalogThumbnailBuilder thumbnail;

  /// Opens the book's page.
  final VoidCallback onTap;

  /// **Download**; null leaves the button disabled.
  final VoidCallback? onDownload;

  /// **Cancel**, while it downloads.
  final VoidCallback? onCancel;

  /// **Read**, once it is in the library.
  final VoidCallback? onRead;

  /// **Read online**, for a comic the catalog serves page by page and that
  /// has no file to download; null leaves the button disabled.
  final VoidCallback? onReadOnline;

  /// Whether the book's page beside the list is this one's.
  final bool selected;

  /// The row's thumbnail height.
  static const double thumbnailSize = 64;

  /// Under this width the action goes under the text.
  static const double narrowWidth = 480;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final formats = {for (final a in entry.acquisitions) catalogFormatLabel(a)}
        .join(', ');
    final meta = [
      if (entry.issued case final issued?) '${issued.year}',
      if (formats.isNotEmpty) formats,
    ].join(' \u00b7 ');
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
        if (entry.authors.isNotEmpty)
          Text(
            entry.authors.join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        if (meta.isNotEmpty) Text(meta, style: muted),
        if (state is CatalogProtected)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              key: const Key('catalog-drm'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline, size: 16, color: scheme.error),
                const SizedBox(width: 4),
                Expanded(child: Text(AppStrings.catalogStateDrm, style: muted)),
              ],
            ),
          ),
        if (state is CatalogNoOpenFormat)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              AppStrings.catalogStateNoFormat,
              key: const Key('catalog-no-format'),
              style: muted,
            ),
          ),
      ],
    );
    return Material(
      color: selected ? scheme.secondaryContainer : Colors.transparent,
      child: InkWell(
        key: Key('catalog-entry-${entry.id}'),
        onTap: onTap,
        // The state's action sits under the text where the row is narrow (a
        // phone, or large text): beside it, it would leave the title no room.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < narrowWidth;
            return ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    thumbnail(context, catalog, entry, thumbnailSize),
                    const SizedBox(width: 12),
                    Expanded(
                      child: narrow
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                text,
                                const SizedBox(height: 4),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: _action(context),
                                ),
                              ],
                            )
                          : text,
                    ),
                    if (!narrow) ...[
                      const SizedBox(width: 8),
                      _action(context),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _action(BuildContext context) {
    final theme = Theme.of(context);
    final compact = pointerDense(theme);
    return switch (state) {
      CatalogInLibrary() => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            AppStrings.shelfInLibrary,
            key: const Key('catalog-in-library'),
            style: theme.textTheme.labelMedium,
          ),
          TextButton(
            key: const Key('catalog-read'),
            onPressed: onRead,
            child: Text(AppStrings.actionOpen),
          ),
        ],
      ),
      CatalogDownloading(:final progress) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            progress == null
                ? AppStrings.catalogDownloadingUnknown
                : AppStrings.catalogDownloading('${(progress * 100).floor()}'),
            key: const Key('catalog-downloading'),
            style: theme.textTheme.labelMedium,
          ),
          TextButton(
            key: const Key('catalog-cancel-download'),
            onPressed: onCancel,
            child: Text(AppStrings.actionCancel),
          ),
        ],
      ),
      CatalogOnlineOnly() => OutlinedButton.icon(
        key: const Key('catalog-read-online'),
        onPressed: onReadOnline,
        icon: const Icon(Icons.auto_stories_outlined),
        label: Text(AppStrings.catalogReadOnline),
        style: compact
            ? null
            : OutlinedButton.styleFrom(
                minimumSize: const Size(0, kMinInteractiveDimension),
              ),
      ),
      CatalogDownloadable() ||
      CatalogProtected() ||
      CatalogNoOpenFormat() => OutlinedButton.icon(
        key: const Key('catalog-download'),
        // Disabled for a protected book, and while no engine is wired.
        onPressed: state is CatalogDownloadable ? onDownload : null,
        icon: const Icon(Icons.download_outlined),
        label: Text(AppStrings.actionDownload),
        style: compact
            ? null
            : OutlinedButton.styleFrom(
                minimumSize: const Size(0, kMinInteractiveDimension),
              ),
      ),
    };
  }
}
