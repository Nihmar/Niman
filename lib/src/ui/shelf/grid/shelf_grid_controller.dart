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
  /// Reads from [source] at each ask, and again whenever [changed] notifies.
  /// The first page is asked for at once.
  new({required ShelfGridSourceFn source, required Listenable changed})
    : _source = source,
      _changed = changed {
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

  /// Whether the last read failed; the books shown are those before it.
  bool get hasFailed => _failed;

  void _restart() {
    _loading = true;
    notifyListeners();
    unawaited(_replace(first: true, withReading: false));
  }

  /// Reads the books again after a failure: all those shown, or the first
  /// page when there are none.
  void retry() {
    if (_disposed) return;
    _loading = _items.isEmpty;
    _failed = false;
    notifyListeners();
    unawaited(_replace(first: _items.isEmpty));
  }

  void _onChanged() {
    if (_disposed) return;
    if (_replacing > 0) {
      _again = true;
      return;
    }
    unawaited(_replace(first: false));
  }

  Future<void> _replace({required bool first, bool withReading = true}) async {
    final epoch = ++_epoch;
    final filter = _filter;
    final sort = _sort;
    // The first page, or all that is loaded, in one page.
    final limit = first || _items.length < pageSize ? pageSize : _items.length;
    _replacing++;
    try {
      final source = await _source();
      if (_disposed || epoch != _epoch) return;
      if (source == null) {
        _reading = const [];
        _land(const [], ShelfCounts.none, null);
        return;
      }
      final (page, counts, reading) = await (
        source.page(filter: filter, sort: sort, limit: limit),
        source.counts(),
        withReading ? _readingOf(source) : Future.value(null),
      ).wait;
      if (_disposed || epoch != _epoch) return;
      if (reading != null) _reading = reading;
      _land(page.items, counts, page.next);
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

  void _land(List<ShelfItem> items, ShelfCounts counts, ShelfGridCursor? next) {
    _items = items;
    _counts = counts;
    _next = next;
    _more = next != null;
    _loading = false;
    _failed = false;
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
      if (source == null) return;
      var after = _next;
      final seen = {for (final item in _items) item.book.path};
      final added = <ShelfItem>[];
      // A page may come back empty and still have a next.
      while (true) {
        final page = await source.page(
          filter: _filter,
          sort: _sort,
          after: after,
          limit: pageSize,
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
