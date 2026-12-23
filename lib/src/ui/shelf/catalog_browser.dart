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
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_page_route.dart';
import 'package:niman/src/ui/shelf/shelf_routes.dart';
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
  /// before it leaves. In a pane [onLeave] is where its **Back** goes from
  /// the catalog's first page, and [back] hands it the system's.
  const new({
    required this.catalog,
    required this.actions,
    required this.opener,
    required this.downloads,
    required this.thumbnail,
    required this.routes,
    this.pushed = false,
    this.onLeave,
    this.back,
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

  /// The pages the Shelf has pushed: a book's goes there.
  final ShelfRoutes routes;

  /// Whether this is the page of a pushed route.
  final bool pushed;

  /// Leaves the catalog for the library's books; null where a route's own
  /// Back does.
  final VoidCallback? onLeave;

  /// Where the shell offers the system's Back to the Shelf first.
  final ShelfBack? back;

  @override
  State<CatalogBrowser> createState() => _CatalogBrowserState();
}

final class _CatalogBrowserState extends State<CatalogBrowser> {
  CatalogBrowseController? _controller;
  OpdsEntry? _selected;
  bool _denied = false;

  /// Which opening of the catalog counts: each takes the next number, and an
  /// answer that comes back under an older one — the catalog was edited
  /// meanwhile — is the old account's, and is dropped.
  int _opens = 0;

  /// Where a book's page went, as the last layout decided.
  BookPageShape _shape = BookPageShape.pushed;

  @override
  void initState() {
    super.initState();
    widget.back?.taker = _take;
    unawaited(_open());
  }

  @override
  void didUpdateWidget(CatalogBrowser oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.back != widget.back) {
      _release(oldWidget.back);
      widget.back?.taker = _take;
    }
    if (oldWidget.catalog != widget.catalog) {
      _controller?.dispose();
      _controller = null;
      _selected = null;
      unawaited(_open());
    }
  }

  @override
  void dispose() {
    _release(widget.back);
    _opens++;
    _controller?.dispose();
    super.dispose();
  }

  /// Opens the catalog with what the device holds, asking for the password
  /// it lacks.
  Future<void> _open() async {
    final catalog = widget.catalog;
    final open = ++_opens;
    final access = await widget.actions.access(context, catalog);
    if (!mounted || open != _opens) return;
    if (access == null) {
      setState(() => _denied = true);
      return;
    }
    final controller = CatalogBrowseController(
      feeds: widget.opener(catalog, access),
      rootTitle: catalog.name,
    );
    setState(() {
      _denied = false;
      _controller = controller;
    });
    unawaited(controller.load());
  }

  /// Opens [catalog] again for [controller]: what it asked for has been
  /// given. Nothing happens if the page has moved on since — another
  /// catalog, or the catalog edited — which opened it afresh already.
  Future<void> _reopen(
    CatalogBrowseController controller,
    Catalog catalog,
  ) async {
    final access = await widget.actions.access(context, catalog);
    if (access == null ||
        !mounted ||
        widget.catalog != catalog ||
        !identical(_controller, controller)) {
      return;
    }
    unawaited(controller.reopen(widget.opener(catalog, access)));
  }

  Future<void> _auth(CatalogBrowseController controller) async {
    final catalog = widget.catalog;
    if (catalog.user.isEmpty) {
      // The catalog now asks for an account it was added without: the
      // edit is where one is given.
      await widget.actions.edit(context, catalog);
      return;
    }
    if (await widget.actions.askPassword(context, catalog)) {
      await _reopen(controller, catalog);
    }
  }

  Future<void> _trust(
    CatalogBrowseController controller,
    OpdsCertificateFailure failure,
  ) async {
    final fingerprint = failure.fingerprint;
    if (fingerprint == null) return;
    final catalog = widget.catalog;
    final trusted = await widget.actions.trustCertificate(
      context,
      catalog,
      host: failure.host,
      fingerprint: fingerprint,
    );
    if (trusted && mounted) await _reopen(controller, catalog);
  }

  void _select(OpdsEntry entry, BookPageShape shape) {
    if (shape == BookPageShape.pushed) {
      unawaited(
        widget.routes.push(
          context,
          ShelfPageRoute(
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
                catalog: widget.catalog,
                downloads: widget.downloads,
                thumbnail: widget.thumbnail,
              ),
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
      final waiting = _denied ? _denial() : _loading();
      final onLeave = widget.onLeave;
      if (onLeave == null) return waiting;
      return Column(
        children: [
          CatalogBreadcrumb(
            titles: [widget.catalog.name],
            onBack: onLeave,
            onGoTo: (_) {},
          ),
          Expanded(child: waiting),
        ],
      );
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

  void _release(ShelfBack? back) {
    if (back != null && back.taker == _take) back.taker = null;
  }

  /// The system's Back in a pane does what the trail's does. A page kept
  /// mounted out of sight, under a disabled [TickerMode], takes none.
  bool _take() {
    final onLeave = widget.onLeave;
    if (onLeave == null || !TickerMode.valuesOf(context).enabled) return false;
    final controller = _controller;
    controller == null ? onLeave() : _back(controller);
    return true;
  }

  /// **Back**: out of a book's page that took the list's place, else up a
  /// feed, else out of the catalog.
  void _back(CatalogBrowseController controller) {
    if (_shape == BookPageShape.inPlace && _selected != null) {
      setState(() => _selected = null);
      return;
    }
    if (controller.atRoot) {
      widget.onLeave?.call();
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
              onBack:
                  controller.atRoot && !bookInPlace && widget.onLeave == null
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
    catalog: widget.catalog,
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
        catalog: widget.catalog,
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
