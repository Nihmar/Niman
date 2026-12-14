import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/catalog_book_page.dart';
import 'package:niman/src/ui/shelf/catalog_breadcrumb.dart';
import 'package:niman/src/ui/shelf/catalog_browse_controller.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_entry_list.dart';
import 'package:niman/src/ui/shelf/catalog_failure_view.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';
import 'package:niman/src/ui/shelf/catalog_level.dart';
import 'package:niman/src/ui/shelf/catalog_search_facets.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/shelf/shelf_shape.dart';
import 'package:niman/src/ui/strings.dart';

/// A catalog, browsed (#1521, mockups D2, D3, T2): the breadcrumb of the
/// feeds walked with **Back**, the search, the server's facets, and the
/// books as rows; a book's page beside the list on a tablet in landscape, in
/// the list's place on a desktop, pushed on a phone and in portrait.
///
/// The catalog is opened with what this device holds for it: the password
/// is asked for the first time, and again when the catalog refuses it; a
/// certificate it cannot verify is offered for trust, as the sync's is.
final class CatalogBrowser extends StatefulWidget {
  /// A browser of [catalog], opened through [opener]. [pushed] when it is
  /// the page of a route of its own, whose system Back goes up a step
  /// before it leaves.
  const new({
    required this.catalog,
    required this.actions,
    required this.opener,
    required this.downloads,
    required this.thumbnail,
    this.pushed = false,
    super.key,
  });

  /// The catalog.
  final Catalog catalog;

  /// Asks for the password, trusts a certificate, edits the catalog.
  final CatalogActions actions;

  /// Opens the catalog's feeds.
  final CatalogFeedsOpener opener;

  /// What the rows say about the library and the downloads.
  final CatalogDownloads downloads;

  /// Draws the thumbnails.
  final CatalogThumbnailBuilder thumbnail;

  /// Whether this is the page of a pushed route.
  final bool pushed;

  @override
  State<CatalogBrowser> createState() => _CatalogBrowserState();
}

final class _CatalogBrowserState extends State<CatalogBrowser> {
  CatalogBrowseController? _controller;
  OpdsEntry? _selected;
  bool _denied = false;

  /// Where a book's page went, as the last layout decided.
  BookPageShape _shape = BookPageShape.pushed;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  @override
  void didUpdateWidget(CatalogBrowser oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.catalog != widget.catalog) {
      _controller?.dispose();
      _controller = null;
      _selected = null;
      unawaited(_open());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Opens the catalog with what the device holds, asking for the password
  /// it lacks.
  Future<void> _open() async {
    final access = await widget.actions.access(context, widget.catalog);
    if (!mounted) return;
    if (access == null) {
      setState(() => _denied = true);
      return;
    }
    final controller = CatalogBrowseController(
      feeds: widget.opener(widget.catalog, access),
      rootTitle: widget.catalog.name,
    );
    setState(() {
      _denied = false;
      _controller = controller;
    });
    unawaited(controller.load());
  }

  Future<void> _reopen(CatalogBrowseController controller) async {
    final access = await widget.actions.access(context, widget.catalog);
    if (access == null || !mounted) return;
    unawaited(controller.reopen(widget.opener(widget.catalog, access)));
  }

  Future<void> _auth(CatalogBrowseController controller) async {
    if (widget.catalog.user.isEmpty) {
      // The catalog now asks for an account it was added without: the
      // edit is where one is given.
      await widget.actions.edit(context, widget.catalog);
      return;
    }
    if (await widget.actions.askPassword(context, widget.catalog)) {
      await _reopen(controller);
    }
  }

  Future<void> _trust(
    CatalogBrowseController controller,
    OpdsCertificateFailure failure,
  ) async {
    final fingerprint = failure.fingerprint;
    if (fingerprint == null) return;
    final trusted = await widget.actions.trustCertificate(
      context,
      widget.catalog,
      host: failure.host,
      fingerprint: fingerprint,
    );
    if (trusted && mounted) await _reopen(controller);
  }

  void _select(OpdsEntry entry, BookPageShape shape) {
    if (shape == BookPageShape.pushed) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(
                [
                  for (final level in _controller?.levels ?? <CatalogLevel>[])
                    level.title,
                ].join(' \u203a '),
              ),
            ),
            body: CatalogBookPage(
              entry: entry,
              catalogName: widget.catalog.name,
              downloads: widget.downloads,
              thumbnail: widget.thumbnail,
            ),
          ),
        ),
      );
      return;
    }
    setState(() => _selected = entry);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return _denied ? _denial() : _loading();
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final body = _body(context, controller);
        if (!widget.pushed) return body;
        // A pushed page is the phone's: its system Back goes up a feed
        // before it leaves the catalog.
        return PopScope(
          canPop: controller.atRoot,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.back();
          },
          child: body,
        );
      },
    );
  }

  Widget _loading() => const Center(
    child: CircularProgressIndicator(key: Key('catalog-loading')),
  );

  /// The password was not given: there is nothing to browse until it is.
  Widget _denial() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        key: const Key('catalog-denied'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline,
            size: 36,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.catalogNeedsCredentials,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('catalog-enter-password'),
            onPressed: () => unawaited(_open()),
            child: Text(AppStrings.catalogEnterPassword),
          ),
        ],
      ),
    ),
  );

  /// **Back**: out of a book's page that took the list's place, else up a
  /// feed.
  void _back(CatalogBrowseController controller) {
    if (_shape == BookPageShape.inPlace && _selected != null) {
      setState(() => _selected = null);
      return;
    }
    setState(() => _selected = null);
    controller.back();
  }

  Widget _body(BuildContext context, CatalogBrowseController controller) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shape = _shape = ShelfShape.bookPage(
          context,
          constraints.maxWidth,
        );
        final selected = _selected;
        final bookInPlace = shape == BookPageShape.inPlace && selected != null;
        final level = controller.current;
        final titles = [
          for (final l in controller.levels) l.title,
          if (bookInPlace) selected.title,
        ];
        return Column(
          children: [
            CatalogBreadcrumb(
              titles: titles,
              showBack: !widget.pushed,
              onBack: controller.atRoot && !bookInPlace
                  ? null
                  : () => _back(controller),
              onGoTo: (i) {
                setState(() => _selected = null);
                controller.backTo(i);
              },
            ),
            if (!bookInPlace)
              CatalogSearchFacets(
                // The search box keeps its place; a level has its own facets.
                key: Key('catalog-search-${controller.levels.length}'),
                canSearch: controller.canSearch,
                onSearch: (terms) {
                  setState(() => _selected = null);
                  unawaited(controller.search(terms));
                },
                facets: level.facets,
                onFacet: (facet) => unawaited(controller.selectFacet(facet)),
              ),
            Expanded(
              child: bookInPlace
                  ? _bookPage(selected)
                  : _list(controller, level, shape),
            ),
          ],
        );
      },
    );
  }

  Widget _bookPage(OpdsEntry entry) => CatalogBookPage(
    key: Key('catalog-page-${entry.id}'),
    entry: entry,
    catalogName: widget.catalog.name,
    downloads: widget.downloads,
    thumbnail: widget.thumbnail,
  );

  Widget _list(
    CatalogBrowseController controller,
    CatalogLevel level,
    BookPageShape shape,
  ) {
    final failure = level.failure;
    final Widget list;
    if (failure != null) {
      list = CatalogFailureView(
        failure: failure,
        onRetry: () => unawaited(controller.load()),
        onAuth: failure is OpdsAuthFailure
            ? () => unawaited(_auth(controller))
            : null,
        authLabel: widget.catalog.user.isEmpty
            ? AppStrings.catalogEdit
            : AppStrings.catalogEnterPassword,
        onTrust: failure is OpdsCertificateFailure
            ? () => unawaited(_trust(controller, failure))
            : null,
      );
    } else if (level.loading && level.entries.isEmpty) {
      list = _loading();
    } else {
      list = CatalogEntryList(
        level: level,
        downloads: widget.downloads,
        thumbnail: widget.thumbnail,
        selectedId: _selected?.id,
        onOpenFolder: (entry) {
          setState(() => _selected = null);
          unawaited(controller.open(entry));
        },
        onSelect: (entry) => _select(entry, shape),
        onMore: () => unawaited(controller.loadMore()),
      );
    }
    if (shape != BookPageShape.beside) return list;
    final selected = _selected;
    return Row(
      children: [
        Expanded(child: list),
        const VerticalDivider(width: 1),
        SizedBox(
          width: 380,
          child: selected == null
              ? Center(
                  child: Icon(
                    Icons.menu_book_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                )
              : _bookPage(selected),
        ),
      ],
    );
  }
}
