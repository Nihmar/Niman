import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_facet.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';
import 'package:niman/src/ui/shelf/catalog_level.dart';

/// Browsing one catalog (#1521): the feeds walked, as a stack the
/// breadcrumb shows and **Back** takes one step off; a search; the facets of
/// the feed; and the next page, read as the list scrolls to its end.
final class CatalogBrowseController extends ChangeNotifier {
  /// Browses the catalog through [_feeds], whose root is called [rootTitle].
  new({required this._feeds, required String rootTitle})
    : _levels = [CatalogLevel(title: rootTitle)];

  CatalogFeeds _feeds;
  final List<CatalogLevel> _levels;
  bool _disposed = false;

  /// The steps walked, the catalog's root first.
  List<CatalogLevel> get levels => List.unmodifiable(_levels);

  /// The feed on screen.
  CatalogLevel get current => _levels.last;

  /// Whether the feed on screen is the root.
  bool get atRoot => _levels.length == 1;

  /// Whether the catalog can be searched from here: this feed, or one above
  /// it, says how.
  bool get canSearch => _searchable != null;

  OpdsFeed? get _searchable {
    for (final level in _levels.reversed) {
      final feed = level.feed;
      if (feed != null && feed.isSearchable) return feed;
    }
    return null;
  }

  /// Reads the root, or the feed on screen again after a failure.
  Future<void> load() => _read(current);

  /// Walks into the navigation [entry].
  Future<void> open(OpdsEntry entry) {
    final link = entry.navigation;
    if (link == null) return Future<void>.value();
    return openFeed(entry.title, link.url);
  }

  /// Walks into the feed at [url], called [title] on the breadcrumb.
  Future<void> openFeed(String title, Uri url) {
    final level = CatalogLevel(title: title, url: url);
    _levels.add(level);
    notifyListeners();
    return _read(level);
  }

  /// Goes up one step; false at the root, where there is none.
  bool back() {
    if (atRoot) return false;
    _levels.removeLast();
    notifyListeners();
    return true;
  }

  /// Goes up to the [index]th step of the breadcrumb.
  void backTo(int index) {
    if (index < 0 || index >= _levels.length - 1) return;
    _levels.removeRange(index + 1, _levels.length);
    notifyListeners();
  }

  /// Searches [terms] from the nearest feed that can be searched. A search
  /// made from the results of another replaces it: the trail holds one.
  Future<void> search(String terms) async {
    final text = terms.trim();
    if (text.isEmpty) return;
    final replaced = current.searchOf != null ? current : null;
    if (replaced != null) _levels.remove(replaced);
    final from = _searchable;
    if (from == null) {
      if (replaced != null) _levels.add(replaced);
      return;
    }
    final level = CatalogLevel(
      title: '\u201c$text\u201d',
      searchOf: from,
      searchTerms: text,
    );
    _levels.add(level);
    notifyListeners();
    await _read(level);
  }

  /// Chooses [facet]: the feed on screen is read again narrowed by it.
  Future<void> selectFacet(OpdsFacet facet) {
    final level = current;
    if (facet.isActive) return Future<void>.value();
    // Still the results of its search: the next search replaces it.
    final next = CatalogLevel(
      title: level.title,
      url: facet.url,
      searchOf: level.searchOf,
      searchTerms: level.searchTerms,
    );
    _levels[_levels.length - 1] = next;
    notifyListeners();
    return _read(next);
  }

  /// Reads the next page of the feed on screen.
  Future<void> loadMore() async {
    final level = current;
    final next = level.last?.next;
    if (next == null || level.loadingMore || level.loading) return;
    final read = level.reads;
    level
      ..loadingMore = true
      ..moreFailure = null;
    notifyListeners();
    try {
      final page = await _feeds.feed(next);
      if (!_alive(level, read)) return;
      level
        ..last = page
        ..entries.addAll(page.entries);
    } on OpdsFailure catch (e) {
      if (!_alive(level, read)) return;
      level.moreFailure = e;
    } on Object catch (e) {
      if (!_alive(level, read)) return;
      level.moreFailure = OpdsProtocolFailure('$e');
    }
    level.loadingMore = false;
    notifyListeners();
  }

  /// Opens the catalog again through [feeds] — the password or the
  /// certificate it needed has been given — and reads the feed on screen.
  Future<void> reopen(CatalogFeeds feeds) {
    _feeds.close();
    _feeds = feeds;
    return _read(current);
  }

  /// Whether [level] is still on the trail and no later read took over from
  /// [read].
  bool _alive(CatalogLevel level, int read) =>
      !_disposed && level.reads == read && _levels.contains(level);

  Future<void> _read(CatalogLevel level) async {
    final read = ++level.reads;
    level
      ..loading = true
      ..loadingMore = false
      ..failure = null;
    notifyListeners();
    try {
      final feed = switch ((level.url, level.searchOf)) {
        (final url?, _) => await _feeds.feed(url),
        (null, final from?) => await _feeds.search(from, level.searchTerms),
        (null, null) => await _feeds.root(),
      };
      if (!_alive(level, read)) return;
      level
        ..feed = feed
        ..last = feed
        ..facets = feed.facetGroups
        ..entries.clear()
        ..entries.addAll(feed.entries);
    } on OpdsFailure catch (e) {
      if (!_alive(level, read)) return;
      level.failure = e;
    } on Object catch (e) {
      if (!_alive(level, read)) return;
      level.failure = OpdsProtocolFailure('$e');
    }
    level.loading = false;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _feeds.close();
    super.dispose();
  }
}
