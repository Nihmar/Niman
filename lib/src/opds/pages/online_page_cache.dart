/// What the device keeps of the pages it fetched (#1526).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:niman/src/core/bounded_folder_cache.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_entry.dart';

/// The pages of the comics read online, kept in a folder of the device that
/// is bounded, outside every library and never synced.
///
/// A file is named for the catalog, the account it was fetched with, the
/// entry, the page and the width: `<catalog>.<account>.<entry>.<page>.<width>`,
/// each part a hash or a number. So a page is never served for another
/// catalog, nor for another account of the same one — the user, or the
/// server, changed — and everything of one catalog goes together by its first
/// part (`removeCatalog`).
final class OnlinePageCache {
  /// Pages kept in [files].
  const new(this.files);

  /// 256 MiB: a comic of a hundred and fifty pages at phone width.
  static const int defaultMaxBytes = 256 * 1024 * 1024;

  /// The folder the pages are in.
  final BoundedFolderCache files;

  /// What the pages of [entry], which has [count] pages, of [catalog] are
  /// kept as.
  OnlinePageStore storeFor(Catalog catalog, OpdsEntry entry, int count) {
    final account = _hash('${catalog.origin}\u0000${catalog.user}', 12);
    final comic = _hash('${entry.id}\u0000$count', 16);
    return OnlinePageStore._(
      files,
      '${catalogPrefix(catalog.id)}$account.$comic.',
    );
  }

  /// The start of the name of every file of the catalog [catalogId].
  static String catalogPrefix(String catalogId) => '${_hash(catalogId, 16)}.';

  /// Drops everything kept for the catalog [catalogId].
  Future<void> removeCatalog(String catalogId) =>
      files.removeWithPrefix(catalogPrefix(catalogId));

  static String _hash(String text, int length) =>
      sha256.convert(utf8.encode(text)).toString().substring(0, length);
}

/// The pages of one comic, as they are kept.
///
/// A page is kept for the width it was fetched at, which a server that can
/// scale answers by. One kept at a width at least as great as the width asked
/// for serves it: the decode brings it down. Which widths are kept is known
/// from this run's own writes and reads; a page kept in an earlier run is
/// found at the width it is asked for.
final class OnlinePageStore {
  new _(this._files, this._prefix);

  final BoundedFolderCache _files;
  final String _prefix;
  final Map<int, Set<int>> _widths = {};

  /// The width 0: a page asked for at no width, which a server that does not
  /// scale serves as it is.
  static const int unbounded = 0;

  String _key(int page, int width) => '$_prefix$page.$width';

  /// The bytes kept for page [page] that serve [width], or null.
  Future<Uint8List?> read(int page, int width) async {
    final tried = <int>{};
    for (final candidate in [width, ..._candidates(page, width)]) {
      if (!tried.add(candidate)) continue;
      final bytes = await _files.read(_key(page, candidate));
      if (bytes != null) {
        _widths.putIfAbsent(page, () => {}).add(candidate);
        return bytes;
      }
      _widths[page]?.remove(candidate);
    }
    return null;
  }

  /// The widths known kept that serve [width], the narrowest first.
  List<int> _candidates(int page, int width) {
    final kept = _widths[page];
    if (kept == null) return const [];
    final wide = [
      for (final candidate in kept)
        if (candidate > width && width != unbounded) candidate,
    ]..sort();
    return [...wide, if (kept.contains(unbounded)) unbounded];
  }

  /// Keeps [bytes] as page [page] fetched for [width].
  Future<void> write(int page, int width, Uint8List bytes) async {
    await _files.write(_key(page, width), bytes);
    _widths.putIfAbsent(page, () => {}).add(width);
  }
}
