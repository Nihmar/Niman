import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_entry_row.dart';
import 'package:niman/src/ui/shelf/catalog_format_list.dart';
import 'package:niman/src/ui/shelf/catalog_level.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/strings.dart';

/// The entries of the feed on screen (#1521): the sub-feeds as rows to walk
/// into, the books as [CatalogEntryRow]s, and at the end of the list the
/// next page, read as the list scrolls up to it.
final class CatalogEntryList extends StatelessWidget {
  /// The entries of [level].
  const new({
    required this.catalog,
    required this.level,
    required this.downloads,
    required this.thumbnail,
    required this.onOpenFolder,
    required this.onSelect,
    required this.onMore,
    this.selectedId,
    super.key,
  });

  /// The catalog the feed is of.
  final Catalog catalog;

  /// The feed on screen.
  final CatalogLevel level;

  /// What the rows say about the library and the downloads.
  final CatalogDownloads downloads;

  /// Draws the thumbnails.
  final CatalogThumbnailBuilder thumbnail;

  /// The book whose page is beside the list.
  final String? selectedId;

  /// Walks into a sub-feed.
  final ValueChanged<OpdsEntry> onOpenFolder;

  /// Opens a book's page.
  final ValueChanged<OpdsEntry> onSelect;

  /// Reads the next page.
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final entries = level.entries;
    if (entries.isEmpty) {
      return Center(
        child: Text(
          AppStrings.catalogEmpty,
          key: const Key('catalog-empty'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    final footer = level.hasMore || level.moreFailure != null;
    return ListenableBuilder(
      listenable: downloads,
      builder: (context, _) => ListView.separated(
        key: const Key('catalog-entries'),
        itemCount: entries.length + (footer ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          if (i == entries.length) {
            return _MoreFooter(
              // A footer per page: each one asks for the next once built.
              key: ValueKey('catalog-more-${entries.length}'),
              level: level,
              onMore: onMore,
            );
          }
          final entry = entries[i];
          if (entry.acquisitions.isEmpty &&
              entry.pageStream == null &&
              entry.navigation != null) {
            return _FolderRow(entry: entry, onTap: () => onOpenFolder(entry));
          }
          return CatalogEntryRow(
            catalog: catalog,
            entry: entry,
            state: downloads.stateOf(catalog, entry),
            thumbnail: thumbnail,
            selected: entry.id == selectedId,
            onTap: () => onSelect(entry),
            onDownload: _download(entry),
            onCancel: downloads.cancelOf(catalog, entry),
            onRead: downloads.readOf(catalog, entry),
            onReadOnline: downloads.readOnlineOf(catalog, entry),
          );
        },
      ),
    );
  }

  /// The row downloads the format the book's page chooses first.
  VoidCallback? _download(OpdsEntry entry) {
    final format = CatalogFormatList.preselectedOf(entry);
    return format == null ? null : downloads.downloadOf(catalog, entry, format);
  }
}

final class _FolderRow extends StatelessWidget {
  const new({required this.entry, required this.onTap});

  final OpdsEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: Key('catalog-folder-${entry.id}'),
      dense: pointerDense(Theme.of(context)),
      leading: const Icon(Icons.folder_outlined),
      title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: entry.summary == null || entry.summary!.isEmpty
          ? null
          : Text(entry.summary!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

/// The end of the list: the next page loading, or why it could not.
final class _MoreFooter extends StatefulWidget {
  const new({required this.level, required this.onMore, super.key});

  final CatalogLevel level;
  final VoidCallback onMore;

  @override
  State<_MoreFooter> createState() => _MoreFooterState();
}

final class _MoreFooterState extends State<_MoreFooter> {
  @override
  void initState() {
    super.initState();
    // Built means scrolled to: the list builds only what is near the screen.
    if (widget.level.moreFailure == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onMore();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.level.moreFailure != null) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          key: const Key('catalog-more-failed'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(AppStrings.catalogMoreFailed),
            TextButton(
              key: const Key('catalog-more-retry'),
              onPressed: () => unawaited(Future<void>.sync(widget.onMore)),
              child: Text(AppStrings.actionRetry),
            ),
          ],
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: SizedBox.square(
          key: Key('catalog-loading-more'),
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
