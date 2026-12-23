import 'dart:async';
import 'dart:math' as math;

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/row_marking.dart';
import 'package:niman/src/ui/tree_cursor.dart';
import 'package:niman/src/ui/tree_listing.dart';
import 'package:niman/src/ui/tree_range_reader.dart';
import 'package:niman/src/ui/tree_walk.dart';

/// The tree's rows marked by a press or a key (#712): ranges in the order the
/// list draws the rows, the folded folders' contents not among them.
///
/// An index is the walk's. The pinned block's copies are not markable: a
/// range that starts on one starts at the tree's first row.
final class TreeRowMarking extends RowMarking {
  /// Marks the rows of [walk], [cursor] being the keyboard's; nothing is
  /// marked once [mounted] says the tree is gone.
  new({
    required this.walk,
    required this.cursor,
    required this.mounted,
    required super.marks,
    required super.selectedPath,
  });

  /// The rows.
  final TreeWalk walk;

  /// The keyboard's cursor, where a range starts when none has.
  final TreeCursor cursor;

  /// Whether the tree is still on screen.
  final bool Function() mounted;

  @override
  void extendTo(int index, {bool add = false}) {
    final listing = walk.rows?.listing;
    final marks = this.marks();
    if (listing == null || marks == null || index < walk.pinnedWalked) return;
    // Where the range may have begun, asked before the cursor moves on.
    final starts = [
      (path: marks.anchor, pinned: false),
      (path: cursor.path, pinned: cursor.pinned),
      (path: selectedPath(), pinned: false),
    ].where((start) => start.path != null).toList();
    if (starts.isEmpty) return _mark(listing, 0, index, add: add);
    final (path: first, :pinned) = starts.first;
    final held = walk.find(first!, inPinned: pinned);
    if (held != null) return _mark(listing, held, index, add: add);
    final edition = marks.edition;
    Future<void> find() async {
      int? from;
      for (final (:path, :pinned) in starts) {
        from ??= await walk.findAsync(path!, inPinned: pinned);
      }
      // Something else was marked meanwhile, or the rows are others now.
      if (!mounted() || marks.edition != edition) return;
      if (!identical(walk.rows?.listing, listing)) return;
      // Begun on a row that is gone: this one alone.
      _mark(listing, from ?? index, index, add: add);
    }

    unawaited(find().catchError(_logReadFailure));
  }

  @override
  void selectAll() {
    final listing = walk.rows?.listing;
    if (listing == null || listing.modelLength == 0) return;
    final anchor = marks()?.anchor ?? (cursor.pinned ? null : cursor.path);
    _read(
      listing,
      0,
      listing.modelLength - 1,
      (paths) => marks()?.range(paths, from: anchor ?? paths.first),
    );
  }

  @override
  void whenShown(String path, void Function() then) {
    if (walk.find(path, inPinned: false) != null) return then();
    unawaited(
      walk
          .findAsync(path, inPinned: false)
          .then((at) {
            if (at != null && mounted()) then();
          })
          .catchError(_logReadFailure),
    );
  }

  /// Marks the rows between the walk's [from] and [to], both included.
  void _mark(TreeListing listing, int from, int to, {required bool add}) {
    final pinned = walk.pinnedWalked;
    final start = math.max(from, pinned) - pinned;
    final end = to - pinned;
    _read(
      listing,
      math.min(start, end),
      math.max(start, end),
      (paths) => marks()?.range(
        paths,
        from: start <= end ? paths.first : paths.last,
        add: add,
      ),
    );
  }

  /// Gives [then] the paths of the rows from model index [first] to [last]:
  /// at once when their pages are held, else read a page at a time.
  void _read(
    TreeListing listing,
    int first,
    int last,
    void Function(List<String> paths) then,
  ) {
    final reader = TreeRangeReader(listing);
    final held = reader.heldPaths(first, last);
    if (held != null) return then(held);
    final marks = this.marks();
    final edition = marks?.edition;
    unawaited(
      reader
          .paths(first, last)
          .then((paths) {
            if (!mounted() || marks?.edition != edition) return;
            if (paths.isNotEmpty) then(paths);
          })
          .catchError(_logReadFailure),
    );
  }

  /// A read of the index that failed under a gesture that did not wait for
  /// it: the marks are simply not made, and the gesture can be made again.
  void _logReadFailure(Object error) {
    const AppLogger(name: 'tree.ui').debug('read failed ($error)');
  }
}
