import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';

/// Where the Shelf's grid gets its books from: null while no library is
/// open; otherwise the library's, once it can answer.
typedef ShelfGridSourceFn = Future<ShelfGridSource?> Function();

/// The books the Shelf's grid shows, under the filter and the order chosen
/// (#1523).
///
/// A change of filter or order reads the first page; until it lands the books
/// shown stay. When the books may have changed they are read again, as many
/// as are loaded in one go, so that the grid does not jump. An answer that
/// comes after a newer ask is dropped.
final class ShelfGridController extends ChangeNotifier {
  /// Reads from `source` at each ask, and again whenever `changed` notifies.
  /// The first page is asked for at once.
  new({required this._source, required this._changed}) {
    _changed.addListener(_onChanged);
    unawaited(_replace(first: true));
  }

  /// How many books a page holds.
  static const int pageSize = 60;

  /// How many books the Reading row holds, at most.
  static const int readingSize = 12;

  static const AppLogger _log = AppLogger(name: 'shelf');

  final ShelfGridSourceFn _source;
  final Listenable _changed;

  ShelfFilter _filter = ShelfFilter.none;
  ShelfSort _sort = ShelfSort.lastRead;
  bool _descending = ShelfSort.lastRead.descending;
  List<ShelfItem> _items = const [];
  List<ShelfItem> _reading = const [];
  ShelfCounts _counts = ShelfCounts.none;
  ShelfGridCursor? _next;
  bool _more = false;
  bool _loading = true;
  bool _failed = false;
  bool _disposed = false;

  // Every read that replaces the books takes a new epoch; one that lands
  // under an older epoch is dropped. A page asked for under an epoch that has
  // gone is dropped the same way, so it never joins another list.
  int _epoch = 0;
  int _replacing = 0;
  bool _again = false;
  bool _paging = false;
  bool _pagingFailed = false;
  bool _known = false;
  ShelfGridSource? _current;
  int _tops = 0;
  int _landings = 0;

  /// What the books must pass.
  ShelfFilter get filter => _filter;

  set filter(ShelfFilter value) {
    if (value == _filter) return;
    _filter = value;
    _restart();
  }

  /// The order of the books.
  ShelfSort get sort => _sort;

  set sort(ShelfSort value) {
    if (value == _sort) return;
    _sort = value;
    // Each order starts in its own direction; the toggle turns it over.
    _descending = value.descending;
    _restart();
  }

  /// Whether the order runs the other way round.
  bool get descending => _descending;
  set descending(bool value) {
    if (value == _descending) return;
    _descending = value;
    _restart();
  }

  /// The books read so far, in order.
  List<ShelfItem> get items => _items;

  /// The books begun and not read, the latest first: the Reading row. The
  /// filter does not touch it.
  List<ShelfItem> get reading => _reading;

  /// How many books the library has, whatever the filter.
  ShelfCounts get counts => _counts;

  /// Whether there are books beyond those read.
  bool get hasMore => _more;

  /// Whether the first read, or the one a new filter or order asked for, has
  /// not landed.
  bool get isLoading => _loading;

  /// What the books shown came from: another one is another library, whose
  /// paths are not these.
  Object? get library => _current;

  /// The paths of every book that passes the filter, those not read yet too.
  Future<List<String>> paths() async =>
      await (await _source())?.paths(filter: _filter) ?? const [];

  /// How many times a first page has landed (a new filter, a new order,
  /// another library): the list is then at its top.
  int get firstPages => _tops;

  /// How many times the books were read again, whatever for: a book shown
  /// before may be gone since. A further page is not one.
  int get landings => _landings;

  /// Whether the last read failed; the books shown are those before it.
  bool get hasFailed => _failed;

  void _restart() {
    _loading = true;
    notifyListeners();
    unawaited(_replace(first: true));
  }

  /// Reads the books again after a failure: all those shown, or the first
  /// page when there are none.
  void retry() {
    if (_disposed) return;
    final paging = _pagingFailed;
    _loading = _items.isEmpty;
    _failed = false;
    _pagingFailed = false;
    notifyListeners();
    // A page that failed is asked for again: the books shown stay.
    if (paging && _items.isNotEmpty) {
      unawaited(loadMore());
    } else {
      unawaited(_replace(first: _items.isEmpty));
    }
  }

  void _onChanged() {
    if (_disposed) return;
    if (_replacing > 0) {
      _again = true;
      return;
    }
    unawaited(_replace(first: false));
  }

  Future<void> _replace({required bool first}) async {
    final epoch = ++_epoch;
    _replacing++;
    try {
      final source = await _source();
      if (_disposed || epoch != _epoch) return;
      final clearing = _known && source != _current;
      if (clearing) _forget();
      _known = true;
      _current = source;
      if (source == null) {
        _land(const [], ShelfCounts.none, null, first: true);
        return;
      }
      // The first page, or all that is loaded, in one page.
      final limit = first || _items.length < pageSize
          ? pageSize
          : _items.length;
      final (page, counts, reading) = await (
        source.page(
          filter: _filter,
          sort: _sort,
          descending: _descending,
          limit: limit,
        ),
        source.counts(),
        _readingOf(source),
      ).wait;
      if (_disposed || epoch != _epoch) return;
      _reading = reading;
      _land(page.items, counts, page.next, first: first || clearing);
    } on Object catch (error) {
      if (_disposed || epoch != _epoch) return;
      _log.warning('the Shelf could not read its books: $error');
      _loading = false;
      _failed = true;
      notifyListeners();
    } finally {
      _replacing--;
      if (!_disposed && _replacing == 0 && _again) {
        _again = false;
        unawaited(_replace(first: false));
      }
    }
  }

  Future<List<ShelfItem>> _readingOf(ShelfGridSource source) async {
    final page = await source.page(
      filter: const ShelfFilter(state: ShelfReadState.reading),
      limit: readingSize,
    );
    return page.items;
  }

  // Another library: what was read of the last one, and the filters that name
  // its authors, series or catalogs, mean nothing here.
  void _forget() {
    _filter = ShelfFilter.none;
    _items = const [];
    _reading = const [];
    _counts = ShelfCounts.none;
    _next = null;
    _more = false;
    _loading = true;
    _failed = false;
    _pagingFailed = false;
    notifyListeners();
  }

  void _land(
    List<ShelfItem> items,
    ShelfCounts counts,
    ShelfGridCursor? next, {
    required bool first,
  }) {
    if (first) _tops++;
    _landings++;
    _items = items;
    _counts = counts;
    _next = next;
    _more = next != null;
    _loading = false;
    _failed = false;
    _pagingFailed = false;
    notifyListeners();
  }

  /// Reads the page after the last one; nothing while a read is running or
  /// there is no more.
  Future<void> loadMore() async {
    if (_disposed || _paging || _failed || _replacing > 0 || !_more) return;
    final epoch = _epoch;
    _paging = true;
    try {
      final source = await _source();
      if (source != _current) {
        // Another library came: the refresh starts it over.
        _onChanged();
        return;
      }
      if (source == null) return;
      var after = _next;
      final seen = {for (final item in _items) item.book.path};
      final added = <ShelfItem>[];
      // A page may come back empty and still have a next.
      while (true) {
        final page = await source.page(
          filter: _filter,
          sort: _sort,
          descending: _descending,
          after: after,
        );
        if (_disposed || epoch != _epoch) return;
        for (final item in page.items) {
          if (seen.add(item.book.path)) added.add(item);
        }
        after = page.next;
        if (after == null || added.isNotEmpty) break;
      }
      _items = [..._items, ...added];
      _next = after;
      _more = after != null;
      notifyListeners();
    } on Object catch (error) {
      if (_disposed || epoch != _epoch) return;
      _log.warning('the Shelf could not read more books: $error');
      _failed = true;
      _pagingFailed = true;
      notifyListeners();
    } finally {
      _paging = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _changed.removeListener(_onChanged);
    super.dispose();
  }
}
