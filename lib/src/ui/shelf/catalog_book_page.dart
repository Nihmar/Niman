import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_format_list.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/strings.dart';

/// A catalog book's page (#1521, mockups D3 and P2): the cover, the
/// metadata the catalog gives, the formats, **Download into the library**
/// and the summary, as the catalog words it.
///
/// Download is the library's engine's: the button is there, and enabled when
/// [downloads] has something to do for the chosen format.
final class CatalogBookPage extends StatefulWidget {
  /// The page of [entry], from [catalog].
  const new({
    required this.entry,
    required this.catalog,
    required this.downloads,
    required this.thumbnail,
    super.key,
  });

  /// The book.
  final OpdsEntry entry;

  /// The catalog it comes from.
  final Catalog catalog;

  /// What it says about the library and the downloads.
  final CatalogDownloads downloads;

  /// Draws the cover.
  final CatalogThumbnailBuilder thumbnail;

  @override
  State<CatalogBookPage> createState() => _CatalogBookPageState();
}

final class _CatalogBookPageState extends State<CatalogBookPage> {
  late int? _format = CatalogFormatList.preselected(widget.entry.acquisitions);

  @override
  void didUpdateWidget(CatalogBookPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.id != widget.entry.id) {
      _format = CatalogFormatList.preselected(widget.entry.acquisitions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entry = widget.entry;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final facts = [
      if (entry.issued case final issued?) '${issued.year}',
      ?entry.language,
      ?entry.publisher,
    ].join(' \u00b7 ');
    return ListenableBuilder(
      listenable: widget.downloads,
      builder: (context, _) => SingleChildScrollView(
        key: const Key('catalog-book-page'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                widget.thumbnail(context, widget.catalog, entry, 140),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.title, style: theme.textTheme.titleLarge),
                      if (entry.authors.isNotEmpty)
                        Text(
                          entry.authors.join(', '),
                          style: theme.textTheme.titleSmall,
                        ),
                      if (facts.isNotEmpty) Text(facts, style: muted),
                      Text(
                        AppStrings.catalogFromCatalog(widget.catalog.name),
                        key: const Key('catalog-book-origin'),
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (entry.acquisitions.isNotEmpty) ...[
              CatalogFormatList(
                formats: entry.acquisitions,
                selected: _format,
                onSelect: (i) => setState(() => _format = i),
              ),
              const SizedBox(height: 12),
            ],
            _action(context),
            if (entry.summary case final summary? when summary.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(summary, key: const Key('catalog-book-summary')),
            ],
            if (entry.categories.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final category in entry.categories)
                    Chip(label: Text(category)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _action(BuildContext context) {
    final entry = widget.entry;
    final downloads = widget.downloads;
    final state = downloads.stateOf(widget.catalog, entry);
    final index = _format;
    final format = index == null ? null : entry.acquisitions[index];
    final onDownload = format == null
        ? null
        : downloads.downloadOf(widget.catalog, entry, format);
    // A comic the catalog serves page by page can be read without it.
    final read = entry.pageStream == null
        ? null
        : FilledButton.tonalIcon(
            key: const Key('catalog-read-online'),
            onPressed: downloads.readOnlineOf(widget.catalog, entry),
            icon: const Icon(Icons.auto_stories_outlined),
            label: Text(AppStrings.catalogReadOnline),
          );
    return switch (state) {
      CatalogInLibrary() => Row(
        children: [
          const Icon(Icons.check_circle_outline),
          const SizedBox(width: 8),
          Text(AppStrings.shelfInLibrary),
          const Spacer(),
          FilledButton(
            key: const Key('catalog-read'),
            onPressed: downloads.readOf(widget.catalog, entry),
            child: Text(AppStrings.actionOpen),
          ),
        ],
      ),
      CatalogDownloading(:final progress) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  key: const Key('catalog-book-progress'),
                  value: progress,
                ),
              ),
              TextButton(
                key: const Key('catalog-cancel-download'),
                onPressed: downloads.cancelOf(widget.catalog, entry),
                child: Text(AppStrings.actionCancel),
              ),
            ],
          ),
          if (read != null) ...[const SizedBox(height: 8), read],
        ],
      ),
      CatalogOnlineOnly() => Align(
        alignment: AlignmentDirectional.centerStart,
        child: read,
      ),
      CatalogDownloadable() ||
      CatalogProtected() ||
      CatalogNoOpenFormat() => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const Key('catalog-download'),
              onPressed: state is CatalogDownloadable ? onDownload : null,
              icon: const Icon(Icons.download_outlined),
              label: Text(AppStrings.catalogDownloadIntoLibrary),
            ),
            ?read,
          ],
        ),
      ),
    };
  }
}
