import 'package:flutter/widgets.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// What the grid's tiles do when several are marked (#712, #1549): the rules
/// of the tree's rows — a menu or a `Delete` on one of several marked is the
/// marked tiles', on any other it is that tile's own — in one place.
final class FolderGridMarked {
  /// The rules over [marks]; [onMarkedMenu] and [onDeleteMarked] are the
  /// marked tiles', [onMenu] and [onDelete] a tile's own. Without [marks] a
  /// tile is only ever its own.
  const new({
    required this.marks,
    this.onMarkedMenu,
    this.onDeleteMarked,
    this.onMenu,
    this.onDelete,
  });

  /// The rows marked, or null.
  final TreeMarks? marks;

  /// The menu of the marked tiles at an anchor.
  final void Function(List<String> paths, Rect anchor)? onMarkedMenu;

  /// Deletes the marked tiles.
  final ValueChanged<List<String>>? onDeleteMarked;

  /// A tile's own menu, grown from an anchor.
  final void Function(Note note, Rect? anchor)? onMenu;

  /// Deletes the one tile.
  final ValueChanged<String>? onDelete;

  /// A right click on [note]: the marked tiles' menu when it is one of
  /// several marked; else its own through [own], the marks let go — unless
  /// the boxes are shown, where a menu is no click elsewhere.
  void secondaryTap(
    Note note,
    TapDownDetails details,
    void Function(Note note, TapDownDetails details) own,
  ) {
    final marks = this.marks;
    final marked = onMarkedMenu;
    if (marks != null && marked != null && marks.isAmongSeveral(note.path)) {
      marked(marks.toList(), menuAnchorAt(details.globalPosition));
      return;
    }
    _letGo();
    own(note, details);
  }

  /// The menu key on [note], at [anchor] — its tile: the marked tiles' when
  /// the key is theirs ([TreeMarks.actsFrom]), or its own. False when there
  /// is no menu to open.
  bool menu(Note note, Rect anchor) {
    final marks = this.marks;
    final marked = onMarkedMenu;
    if (marks != null && marked != null && marks.actsFrom(note.path)) {
      marked(marks.toList(), anchor);
      return true;
    }
    final own = onMenu;
    if (own == null) return false;
    _letGo();
    own(note, anchor);
    return true;
  }

  /// `Delete` on the tile at [path], null while the cursor is on none: the
  /// marked tiles' when the key is theirs ([TreeMarks.actsFrom]), else that
  /// tile alone, and the marks let go. False when there is nothing to delete.
  bool delete(String? path) {
    final marks = this.marks;
    final marked = onDeleteMarked;
    if (marks != null && marked != null && marks.actsFrom(path)) {
      marked(marks.toList());
      marks.clear();
      return true;
    }
    if (path == null) return false;
    marks?.clear();
    onDelete?.call(path);
    return true;
  }

  void _letGo() {
    if (marks case final marks? when !marks.showsBoxes) marks.clear();
  }
}
