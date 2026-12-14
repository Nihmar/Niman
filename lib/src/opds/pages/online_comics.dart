/// Opening the comics a library's catalogs serve page by page (#1526).
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:niman/src/opds/opds_transport.dart';
import 'package:niman/src/opds/pages/online_comic.dart';
import 'package:niman/src/opds/pages/online_page_cache.dart';
import 'package:niman/src/opds/pages/online_pages.dart';
import 'package:niman/src/opds/pages/page_fetcher.dart';
import 'package:niman/src/opds/pages/page_manifest.dart';

/// What makes the sources of the comics read online, and owns what they
/// share: the cache of the pages, and the connections to each catalog.
///
/// A source is opened for an entry of a catalog; its pages are fetched with
/// the catalog's own account and its trusted certificate, through the same
/// transport the feeds and the downloads use, so the credentials go to the
/// catalog's own origin and nowhere else. One transport is kept for each
/// catalog the way it is opened now; [forget] lets go of it, and of the pages
/// kept with the account it had, when the account changes.
final class OnlineComics {
  /// Opens the comics with [accessOf] (`CatalogService.access`), keeping their
  /// pages in [cache]; `catalogOf` (`CatalogService.byId`) says what a catalog
  /// is now, once its account has changed.
  new({
    required this.cache,
    required this.accessOf,
    required this.catalogOf,
    this.concurrency = 3,
    this.timeout = const Duration(seconds: 20),
    this.maxPageBytes = 24 * 1024 * 1024,
  });

  /// Where the pages are kept.
  final OnlinePageCache cache;

  /// What this device opens a catalog with.
  final Future<CatalogAccess> Function(Catalog catalog) accessOf;

  /// The catalog with an id as it is now, or null when there is none.
  final Future<Catalog?> Function(String id) catalogOf;

  /// How many pages are fetched at once, for each comic.
  final int concurrency;

  /// The network's patience for a page.
  final Duration timeout;

  /// The largest page taken.
  final int maxPageBytes;

  static const AppLogger _log = AppLogger(name: 'opds-pages');

  final Map<String, OpdsTransport> _transports = {};
  final Set<OnlineComic> _open = {};

  /// How many times the way into a catalog changed: what was begun under
  /// another count is not kept, and no connection made under it is.
  final Map<String, int> _epochs = {};
  bool _closed = false;

  /// How many sources are open.
  int get openCount => _open.length;

  /// Opens the comic [entry] of [catalog] serves page by page.
  ///
  /// Throws an [OpdsFailure] when its pages cannot be listed (a manifest that
  /// does not come, or is none), and an [ArgumentError] for an entry that
  /// serves no pages.
  Future<OnlineComic> open(Catalog catalog, OpdsEntry entry) async {
    if (_closed) throw StateError('the comics are closed');
    final pages = switch (entry.pageStream) {
      final OpdsPageTemplate template => OnlinePages.template(template),
      final OpdsPageManifest manifest => await _listed(catalog, manifest),
      null => throw ArgumentError('the entry serves no pages'),
    };
    if (_closed) throw StateError('the comics are closed');
    final store = cache.storeFor(catalog, entry, pages.count);
    // What an earlier run kept, at whatever width, is known before a page is
    // asked.
    await store.learn();
    if (_closed) throw StateError('the comics are closed');
    final comic = OnlineComic(
      pages: pages,
      store: store,
      catalog: catalog,
      download: (url) => _get(catalog, url),
      fetcher: PageFetcher(concurrency: concurrency),
      epoch: () => _epochs[catalog.id] ?? 0,
      onClosed: _open.remove,
    );
    _open.add(comic);
    return comic;
  }

  Future<OnlinePages> _listed(
    Catalog catalog,
    OpdsPageManifest manifest,
  ) async {
    final transport = await _transportFor(catalog);
    final response = await transport.get(
      manifest.url,
      accept:
          'application/divina+json, application/webpub+json, '
          'application/json;q=0.9, */*;q=0.5',
    );
    final type = (response.contentType ?? '').toLowerCase();
    if (type == 'text/html' || type == 'application/xhtml+xml') {
      throw const OpdsParseFailure('the pages are listed by a web page');
    }
    return await readPageManifest(response.bytes, response.url);
  }

  Future<Uint8List> _get(Catalog catalog, Uri url) async {
    final transport = await _transportFor(catalog);
    final response = await transport.get(url, accept: 'image/*, */*;q=0.5');
    return response.bytes;
  }

  Future<OpdsTransport> _transportFor(Catalog catalog) async {
    final id = '${catalog.id}\u0000${catalog.url}\u0000${catalog.user}';
    for (;;) {
      final held = _transports[id];
      if (held != null) return held;
      final epoch = _epochs[catalog.id] ?? 0;
      final access = await accessOf(catalog);
      if (_closed) throw StateError('the comics are closed');
      // The account changed while it was being read: what it says is the old
      // way in, and no transport is made of it. Ask again.
      if (epoch != (_epochs[catalog.id] ?? 0)) continue;
      if (access.needsPassword) {
        throw const OpdsAuthFailure('the catalog needs its password');
      }
      // A secret of now is not paired with the user and the address of
      // before: a catalog that moved is not read from by what was opened.
      final now = await catalogOf(catalog.id);
      if (_closed) throw StateError('the comics are closed');
      if (epoch != (_epochs[catalog.id] ?? 0)) continue;
      if (now == null || now.url != catalog.url || now.user != catalog.user) {
        throw const OpdsNetworkFailure('the catalog is not the one opened');
      }
      return _transports[id] ??= OpdsTransport(
        catalog: catalog.uri,
        credentials: access.credentials,
        trustedFingerprint: access.trustedFingerprint,
        timeout: timeout,
        maxBytes: maxPageBytes,
      );
    }
  }

  /// The way into [catalogId] changed — its address, user, password or
  /// trusted certificate — or it was removed: the connection made with the old
  /// account goes, and so do the pages kept with it, and nothing begun before
  /// is kept after.
  ///
  /// What is open goes on when only the password or the certificate changed:
  /// it is the same catalog and the same user, and what it fetches next is
  /// fetched with the account of now. A comic opened from an address or a user
  /// the catalog no longer has, or from a catalog that is gone, is closed: its
  /// screen closes with it.
  void forget(String catalogId) {
    _epochs[catalogId] = (_epochs[catalogId] ?? 0) + 1;
    final stale = [
      for (final MapEntry(:key, :value) in _transports.entries)
        if (key.startsWith('$catalogId\u0000')) (key, value),
    ];
    for (final (key, transport) in stale) {
      _transports.remove(key);
      transport.close();
    }
    unawaited(_afterChange(catalogId));
  }

  Future<void> _afterChange(String catalogId) async {
    try {
      final now = await catalogOf(catalogId);
      for (final comic in [..._open]) {
        final then = comic.catalog;
        if (then.id != catalogId) continue;
        if (now == null || now.url != then.url || now.user != then.user) {
          unawaited(comic.close());
        }
      }
      // After they are closed: nothing of the old way in is written behind it.
      await cache.removeCatalog(catalogId);
    } on Object catch (error) {
      _log.warning('the pages of a catalog were not dropped: $error');
    }
  }

  /// Closes every open comic and the connections.
  void close() {
    if (_closed) return;
    _closed = true;
    for (final comic in [..._open]) {
      unawaited(comic.close());
    }
    _open.clear();
    for (final transport in _transports.values) {
      transport.close();
    }
    _transports.clear();
  }
}
