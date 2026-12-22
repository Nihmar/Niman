import 'dart:async';

import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// The books of the grid selected together, by path: the tree's [TreeMarks],
/// kept to the books the grid is showing.
///
/// A new filter, a book deleted or another library take the books that are no
/// longer under the grid out of the selection, those further down than what
/// was read left in; without any it ends.
final class ShelfSelection {
  /// A selection among the books of [grid].
  new(this.grid) {
    grid.addListener(_follow);
  }

  /// The books.
  final ShelfGridController grid;

  /// The paths selected, and what tells when they change.
  final TreeMarks marks = TreeMarks();

  // The book the next range starts from.
  String? _anchor;
  Object? _library;
  int _landings = 0;
  int _asks = 0;
  bool _disposed = false;

  /// Whether a tap selects.
  bool get selecting => marks.selecting;

  /// Whether the book at [path] is selected.
  bool contains(String path) => marks.contains(path);

  /// Starts with the book at [path], or adds it.
  void start(String path) {
    _anchor = path;
    if (selecting) return marks.mark(path);
    _library = grid.library;
    _landings = grid.landings;
    marks.start(path);
  }

  /// Takes the book at [path], or lets it go.
  void toggle(String path) {
    if (!selecting) return start(path);
    _anchor = path;
    marks.toggle(path);
  }

  /// Takes every book of the grid from the last one pressed to that at
  /// [path], or only this when there is no such stretch.
  void extendTo(String path) {
    final from = _anchor;
    start(path);
    final items = grid.items;
    final a = items.indexWhere((item) => item.book.path == from);
    final b = items.indexWhere((item) => item.book.path == path);
    if (a < 0 || b < 0) return;
    marks.addAll([
      for (final item in items.sublist(a < b ? a : b, (a < b ? b : a) + 1))
        item.book.path,
    ]);
    // The other end stays: another range is from the same book.
    _anchor = from;
  }

  /// Takes every book under the filter, those not read yet too.
  Future<void> selectAll() async {
    final filter = grid.filter;
    final library = grid.library;
    final paths = await grid.paths();
    // Asked of a grid that shows something else now.
    if (_disposed || grid.filter != filter || grid.library != library) return;
    if (paths.isEmpty) return;
    if (!selecting) start(paths.first);
    marks.addAll(paths);
  }

  /// Ends the selection.
  void end() {
    _anchor = null;
    marks.clear();
  }

  /// Offers the system's Back: true when it ended the selection.
  bool takeBack() {
    if (!selecting) return false;
    end();
    return true;
  }

  void _follow() {
    if (!selecting) return;
    if (grid.library != _library) return end();
    if (grid.landings == _landings) return;
    _landings = grid.landings;
    unawaited(_keepShown());
  }

  Future<void> _keepShown() async {
    final ask = ++_asks;
    final paths = grid.hasMore
        ? (await grid.paths()).toSet()
        : {for (final item in grid.items) item.book.path};
    if (_disposed || ask != _asks || grid.library != _library) return;
    marks.keepOnly(paths);
  }

  /// Lets go of the grid.
  void dispose() {
    _disposed = true;
    grid.removeListener(_follow);
    marks.dispose();
  }
}
