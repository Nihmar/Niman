/// The thumbnails of a catalog's entries (#1521).
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_cache_names.dart';
import 'package:niman/src/opds/opds_link.dart';
import 'package:niman/src/opds/opds_transport.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_key.dart';
import 'package:niman/src/opds/thumbnails/thumbnail_request.dart';

/// Gives a row of a catalog the image of its book, fetched when the row is
/// drawn and not before.
///
/// - A `data:` address (Project Gutenberg's) is decoded where it stands: no
///   network, no cache.
/// - Any other is looked for in the device's [BoundedFolderCache] first, and
///   fetched from the catalog, with its account and its trusted certificate,
///   when it is not there — then kept. The cache lives outside the library
///   and is not synced.
/// - At most [concurrency] go to the network at once; the one asked for last
///   goes first, since the row just drawn is the one on screen. A request
///   cancelled before it began costs nothing.
/// - Asking again for an address that is being fetched shares the fetch.
///   One that failed is not asked again for [retryAfter].
///
/// Every failure is a null: a thumbnail is never worth an error.
final class CatalogThumbnails {
  /// Thumbnails kept in [cache]; [accessOf] says what this device opens a
  /// catalog with (`CatalogService.access`).
  new({
    required this.cache,
    required this.accessOf,
    this.concurrency = 4,
    this.maxImageBytes = 4 * 1024 * 1024,
    this.timeout = const Duration(seconds: 15),
    this.retryAfter = const Duration(minutes: 2),
  });

  /// Where thumbnails are kept.
  final BoundedFolderCache cache;

  /// What this device opens [Catalog] with.
  final Future<CatalogAccess> Function(Catalog catalog) accessOf;

  /// How many are fetched at once.
  final int concurrency;

  /// The largest image taken.
  final int maxImageBytes;

  /// The network's patience for one image.
  final Duration timeout;

  /// How long a failed address is left alone.
  final Duration retryAfter;

  static const AppLogger _log = AppLogger(name: 'opds-thumbnails');

  final Map<String, OpdsTransport> _transports = {};

  /// How many times the account of a catalog was forgotten: an account read
  /// before a change is not made into a connection after it.
  final Map<String, int> _epochs = {};
  final Map<String, _Fetch> _fetches = {};
  final Map<String, DateTime> _failed = {};
  final List<_Fetch> _waiting = [];
  int _running = 0;
  bool _closed = false;

  /// The thumbnail at [link], an entry of [catalog] (its `preview`).
  ThumbnailRequest request(Catalog catalog, OpdsLink link) {
    final url = link.url;
    if (url.scheme == 'data') return ThumbnailRequest.answered(_inline(url));
    if (url.scheme != 'http' && url.scheme != 'https') {
      return ThumbnailRequest.answered(null);
    }
    final key = thumbnailKeyOf(catalog, url);
    final failed = _failed[key];
    if (failed != null && DateTime.now().difference(failed) < retryAfter) {
      return ThumbnailRequest.answered(null);
    }
    final fetch = _fetches[key] ??= _Fetch(key, catalog, url);
    return fetch.join(
      start: () => _begin(fetch),
      abandon: () => _abandon(fetch),
    );
  }

  /// Forgets what was had with the account of [catalogId], whose address, user,
  /// password or certificate changed, or which was removed: the connection,
  /// the pictures kept on the device, and the failures remembered — a new
  /// password does not wait out [retryAfter]. A picture whose fetch began
  /// before is not kept after.
  void forget(String catalogId) {
    _epochs[catalogId] = (_epochs[catalogId] ?? 0) + 1;
    final prefix = CatalogCacheNames.catalogPrefix(catalogId);
    _failed.removeWhere((key, _) => key.startsWith(prefix));
    unawaited(
      cache.removeWithPrefix(prefix).catchError((Object error) {
        _log.warning('the pictures of a catalog were not dropped: $error');
      }),
    );
    final stale = [
      for (final MapEntry(:key, :value) in _transports.entries)
        if (key.startsWith('$catalogId\u0000')) (key, value),
    ];
    for (final (key, transport) in stale) {
      _transports.remove(key);
      transport.close();
    }
  }

  /// Ends every fetch and closes the connections.
  void close() {
    _closed = true;
    for (final fetch in [..._waiting, ..._fetches.values]) {
      fetch.finish(null);
    }
    _waiting.clear();
    _fetches.clear();
    for (final transport in _transports.values) {
      transport.close();
    }
    _transports.clear();
  }

  Uint8List? _inline(Uri url) {
    try {
      final data = url.data;
      if (data == null) return null;
      final bytes = Uint8List.fromList(data.contentAsBytes());
      return bytes.isEmpty || bytes.length > maxImageBytes ? null : bytes;
    } on Object {
      return null;
    }
  }

  void _begin(_Fetch fetch) {
    if (_closed || fetch.started) return;
    fetch.queued = true;
    _waiting.add(fetch);
    unawaited(_pump());
  }

  void _abandon(_Fetch fetch) {
    if (fetch.started) return;
    _waiting.remove(fetch);
    _fetches.remove(fetch.key);
    fetch.finish(null);
  }

  Future<void> _pump() async {
    while (!_closed && _running < concurrency && _waiting.isNotEmpty) {
      final fetch = _waiting.removeLast()..started = true;
      _running++;
      unawaited(
        _fetch(fetch).whenComplete(() {
          _running--;
          unawaited(_pump());
        }),
      );
    }
  }

  Future<void> _fetch(_Fetch fetch) async {
    final began = _epochs[fetch.catalog.id] ?? 0;
    Uint8List? bytes;
    try {
      bytes = await cache.read(fetch.key) ?? await _download(fetch, began);
    } on Object catch (error) {
      _log.warning('a thumbnail did not come: ${error.runtimeType}');
    }
    // A failure of the account before it changed is not held against the new.
    if (bytes == null && began == (_epochs[fetch.catalog.id] ?? 0)) {
      _failed[fetch.key] = DateTime.now();
    }
    if (identical(_fetches[fetch.key], fetch)) _fetches.remove(fetch.key);
    fetch.finish(bytes);
  }

  Future<Uint8List?> _download(_Fetch fetch, int began) async {
    final transport = await _transportFor(fetch.catalog);
    if (transport == null) return null;
    final response = await transport.get(
      fetch.url,
      accept: 'image/*, */*;q=0.5',
    );
    final type = (response.contentType ?? '').toLowerCase();
    if (response.bytes.isEmpty || type.startsWith('text/')) return null;
    if (type.contains('xml') && !type.contains('svg')) return null;
    // The account changed while it came: nothing of the old one is kept.
    if (began == (_epochs[fetch.catalog.id] ?? 0)) {
      await cache.write(fetch.key, response.bytes);
    }
    return response.bytes;
  }

  Future<OpdsTransport?> _transportFor(Catalog catalog) async {
    final id = '${catalog.id}\u0000${catalog.url}\u0000${catalog.user}';
    for (;;) {
      final held = _transports[id];
      if (held != null) return held;
      final epoch = _epochs[catalog.id] ?? 0;
      final access = await accessOf(catalog);
      if (access.needsPassword || _closed) return null;
      // The account changed while it was read: that is the old way in. Ask
      // again, rather than keep a connection made with it.
      if (epoch != (_epochs[catalog.id] ?? 0)) continue;
      return _transports[id] ??= OpdsTransport(
        catalog: catalog.uri,
        credentials: access.credentials,
        trustedFingerprint: access.trustedFingerprint,
        timeout: timeout,
        maxBytes: maxImageBytes,
      );
    }
  }
}

/// One address being fetched, and everyone waiting for it.
final class _Fetch {
  new(this.key, this.catalog, this.url);

  final String key;
  final Catalog catalog;
  final Uri url;

  bool queued = false;
  bool started = false;
  int _askers = 0;
  final Completer<Uint8List?> _done = Completer<Uint8List?>();

  /// A request for this fetch; the fetch begins with the first one and is
  /// given up when every one of them cancelled before it began.
  ThumbnailRequest join({
    required void Function() start,
    required void Function() abandon,
  }) {
    _askers++;
    if (!queued) start();
    var cancelled = false;
    return ThumbnailRequest(_done.future, () {
      if (cancelled || _done.isCompleted) return;
      cancelled = true;
      if (--_askers == 0) abandon();
    });
  }

  void finish(Uint8List? bytes) {
    if (!_done.isCompleted) _done.complete(bytes);
  }
}
