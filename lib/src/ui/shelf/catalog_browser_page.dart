import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/catalog_browser.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_page_closing.dart';
import 'package:niman/src/ui/shelf/shelf_routes.dart';

/// A catalog on a page of its own (#1523): what a phone, and a tablet held
/// upright, push when a catalog is opened from the **Catalogs** page.
///
/// The page follows the catalog: an edit — the address, the name — shows
/// here, and if the catalog is removed, here or on another device, or the
/// feature turned off, the page closes.
final class CatalogBrowserPage extends StatefulWidget {
  /// The page of the catalog [catalogId] of [catalogs].
  const new({
    required this.catalogs,
    required this.catalogId,
    required this.actions,
    required this.opener,
    required this.downloads,
    required this.thumbnail,
    required this.routes,
    super.key,
  });

  /// The library's catalogs.
  final ShelfCatalogs catalogs;

  /// The catalog on the page.
  final String catalogId;

  /// Asks for the password, trusts a certificate, edits the catalog.
  final CatalogActions actions;

  /// Opens the catalog's feeds.
  final CatalogFeedsOpener opener;

  /// What the rows say about the library and the downloads.
  final CatalogDownloads downloads;

  /// Draws the thumbnails.
  final CatalogThumbnailBuilder thumbnail;

  /// The pages the Shelf has pushed.
  final ShelfRoutes routes;

  @override
  State<CatalogBrowserPage> createState() => _CatalogBrowserPageState();
}

final class _CatalogBrowserPageState extends State<CatalogBrowserPage> {
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.catalogs,
      builder: (context, _) {
        final catalog = widget.catalogs.enabled
            ? widget.catalogs.byId(widget.catalogId)
            : null;
        if (catalog == null) {
          // Until the list is read there is no telling it is gone.
          if (widget.catalogs.loaded && !_closing) {
            _closing = true;
            closeShelfPage(context);
          }
          return const Scaffold();
        }
        return Scaffold(
          appBar: AppBar(title: Text(catalog.name)),
          body: CatalogBrowser(
            key: Key('catalog-browser-${catalog.id}'),
            catalog: catalog,
            actions: widget.actions,
            opener: widget.opener,
            downloads: widget.downloads,
            thumbnail: widget.thumbnail,
            routes: widget.routes,
            pushed: true,
          ),
        );
      },
    );
  }
}
