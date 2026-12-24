import 'package:flutter/foundation.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/lazy_drag_paths.dart';

/// The rows marked together (#712), by path, and whether the touch
/// selection is on (#1549). One object for the list and the grid and for the
/// bars over them: the marks are in one place, whoever shows them.
///
/// `Shift`+click, `Ctrl`+click, `Shift`+the arrows and `Space` mark, a plain
/// click or `Esc` lets go; so does a row folded away or leaving the tree
/// (#979). In the selection a tap marks, and a mark under a folder that is
/// folded stays: a thumb cannot Shift+click, and a mark out of sight is
/// still one the count in the header tells. The tree's own rows only, not
/// the pinned block's copies.
final class TreeMarks extends ChangeNotifier {
  final Set<String> _paths = {};

  /// The paths marked since the index was last asked after the marks: the
  /// only ones a read that lost no row has to ask of. It may hold some that
  /// were let go of meanwhile.
  Set<String> _unasked = {};

  /// Told when the selection starts or ends and of nothing else: what only
  /// the mode changes — a bar, the system's Back — does not follow every
  /// mark.
  final ValueNotifier<bool> _selecting = ValueNotifier<bool>(false);

  /// Told when [headed] changes and of nothing else.
  final ValueNotifier<bool> _headed = ValueNotifier<bool>(false);

  bool _disposed = false;

  String? _anchor;
  String? _place;
  int _edition = 0;

  /// The row the next range starts from: the last one marked or let go of by
  /// itself, or the one the last range started from. Null once the cursor
  /// was moved by a gesture that marks nothing ([moved]): a range then
  /// starts from the cursor.
  String? get anchor => _anchor;

  /// The last row a gesture on the marks was about — the folder, when it was
  /// about a folder's files — which stays when the cursor moves on: where the
  /// header's button acts. Null while nothing is marked.
  String? get place => isEmpty ? null : _place;

  /// Changes with every gesture on the marks: a range whose rows had to be
  /// read is dropped when it is not the one it was asked in.
  int get edition => _edition;

  /// The selection's state, for what follows the mode alone.
  ValueListenable<bool> get selectingListenable => _selecting;

  /// [headed], for the header that follows it.
  ValueListenable<bool> get headedListenable => _headed;

  /// Whether the pane's header says how many rows are marked and has the
  /// button that lets them go: in the selection, with the boxes shown, where
  /// a click elsewhere keeps the marks, and for several marks without them.
  /// One mark without them is the row that looks selected, and the next click
  /// lets it go.
  bool get headed => _headed.value;

  /// Whether the selection is on: a tap marks, and every row has its box.
  bool get selecting => _selecting.value;

  /// Whether the desktop's setting asks for a box on every row (#1549).
  ///
  /// Set by the Files pane as it is built, from the setting: the rows built
  /// after it read it, so it tells nobody — a listener redrawing in the
  /// middle of a build would be an error. The pane calls [settle] once the
  /// frame is built.
  bool boxes = false;

  /// Whether a mark starts the selection: a phone or a tablet, whose bars are
  /// the way to what the marks are for, whatever hand made them.
  ///
  /// Set as [boxes] is.
  bool startsSelecting = false;

  /// Whether every row wears its box and a plain click leaves the marks
  /// standing: in the selection, or by the desktop's setting.
  bool get showsBoxes => selecting || boxes;

  /// Whether no row is marked.
  bool get isEmpty => _paths.isEmpty;

  /// Whether a row is marked.
  bool get isNotEmpty => _paths.isNotEmpty;

  /// How many rows are marked.
  int get length => _paths.length;

  /// Whether the row at [path] is marked.
  bool contains(String path) => _paths.contains(path);

  /// Whether the row at [path] is one of several marked rows: what a drag, a
  /// right click, the menu key and `Delete` on it act on together.
  bool isAmongSeveral(String path) =>
      _paths.length > 1 && _paths.contains(path);

  /// Whether `Delete` or the menu key, pressed with the cursor on the row at
  /// [path] — null for one that cannot be marked — is for the marked rows:
  /// it is one of several of them, or the last gesture was a mark's and left
  /// the cursor off them, on a row it let go of.
  bool actsFrom(String? path) =>
      (path != null && isAmongSeveral(path)) ||
      (_anchor != null && isNotEmpty && !_paths.contains(path));

  /// Whether the row at [path] wears the selection's fill. The [open] note
  /// does too, but not beside marks that only the fill tells: a row that
  /// looks selected is one that `Delete` takes.
  bool fills(String path, {required bool open}) =>
      contains(path) || (open && (isEmpty || showsBoxes));

  /// The marked rows' paths.
  List<String> toList() => _paths.toList();

  /// Starts the selection with the row at [path] marked.
  void start(String path) {
    _anchored(path);
    _add([path]);
    _selecting.value = true;
    _changed();
  }

  /// Marks the row at [path], or lets it go when it is marked; the last one
  /// let go ends the selection.
  void toggle(String path) {
    _anchored(path);
    if (!_paths.remove(path)) _add([path]);
    _changed();
  }

  /// Starts the selection with the rows at [paths] marked, every file of
  /// [folder]; nothing happens for none. The first is the anchor.
  ///
  /// [folder] and the folders in it are let go of when they were marked: the
  /// files are what was asked for, and an action must not take the folders
  /// that hold them.
  void startAll(Iterable<String> paths, {required String folder}) {
    final files = paths.toSet();
    if (files.isEmpty) return;
    _anchored(files.first);
    _paths.removeWhere(
      (path) =>
          path == folder || (isUnder(folder, path) && !files.contains(path)),
    );
    _add(files);
    _place = folder;
    _selecting.value = true;
    _changed();
  }

  /// Lets go of [paths], files of [folder], and of no other mark; the last
  /// one let go ends the selection. The next range starts from [folder].
  void letGo(Iterable<String> paths, {required String folder}) {
    _anchored(folder.isEmpty ? null : folder);
    _place = folder;
    final before = _paths.length;
    _paths.removeAll(paths);
    if (_paths.length != before) _changed();
  }

  /// The marked rows under [folder], at any depth.
  List<String> under(String folder) => [
    for (final path in _paths)
      if (isUnder(folder, path)) path,
  ];

  /// Marks the row at [path], whether it was marked or not.
  void mark(String path) {
    _anchored(path);
    if (_add([path])) _changed();
  }

  /// Marks the rows at [paths], a range that starts [from] one of them, and
  /// lets go of every other unless they [add] to what is marked. The next
  /// range starts from the same row.
  void range(Iterable<String> paths, {required String from, bool add = false}) {
    _anchored(from);
    if (!add) _paths.clear();
    _add(paths);
    _changed();
  }

  /// With nothing marked and no row picked, the next range starts from the row
  /// at [path], wherever the cursor goes; null leaves it to the cursor.
  void startFrom(String? path) {
    if (_paths.isEmpty && _anchor == null) _anchored(path);
  }

  /// The cursor went to a row without marking it.
  void moved() => _anchored(null);

  void _anchored(String? path) {
    _anchor = path;
    _place = path ?? _place;
    _edition++;
  }

  /// Marks the rows at [paths].
  void addAll(Iterable<String> paths) {
    if (_add(paths)) _changed();
  }

  /// Marks [paths]; answers whether one of them was not marked.
  bool _add(Iterable<String> paths) {
    var added = false;
    for (final path in paths) {
      if (!_paths.add(path)) continue;
      _unasked.add(path);
      added = true;
    }
    return added;
  }

  /// Lets go of every mark that is not in [paths].
  void keepOnly(Set<String> paths) {
    final before = _paths.length;
    _paths.retainWhere(paths.contains);
    if (_paths.length != before) _changed();
  }

  /// Lets every mark go, and the selection with them.
  void clear() {
    _anchored(null);
    if (_paths.isEmpty && !selecting) return;
    _paths.clear();
    _changed();
  }

  /// The paths a drag started on [path] carries (#996): every marked row's
  /// when [path] is one of several marked rows, else null, the row's own.
  ///
  /// The marks are copied when a drag looks at them, not when the row is
  /// built (#1234): a range can mark a million rows, and every marked row on
  /// screen is built with these.
  List<String>? dragPaths(String path) =>
      isAmongSeveral(path) ? LazyDragPaths(_paths.toList) : null;

  /// Lets go of the marks on rows that are no longer in the tree — deleted,
  /// moved or renamed — and, outside the selection, folded away (#979), so a
  /// `Delete` never goes to paths that are not on screen. Once per read, not
  /// per frame.
  ///
  /// A row is folded away when a folder above it is not in [expanded]; one
  /// that is gone is asked of [session]'s index, whatever page it was in —
  /// every marked row when rows [mayBeGone], and otherwise those marked since
  /// the index was last asked: a file made while thousands of rows are marked
  /// takes none of them away, and asking after them all held the tree for
  /// 127 ms at each file a conversion wrote. In
  /// the selection a folded row stays marked: the count says so. With
  /// [folded] false — the grid holds the pane, and the tree under it is not
  /// the list on screen — only the rows that are gone go.
  Future<void> dropOutside(
    Set<String> expanded,
    LibrarySession session, {
    bool folded = true,
    bool mayBeGone = true,
  }) async {
    if (_paths.isEmpty) return;
    var dropped = folded && _dropFolded(expanded);
    final asked = [...mayBeGone ? _paths : _unasked.where(_paths.contains)];
    _unasked = {};
    if (asked.isNotEmpty) {
      final gone = await session.tree.missingPaths(asked);
      final before = _paths.length;
      _paths.removeWhere(gone.contains);
      dropped = dropped || _paths.length != before;
    }
    if (dropped) _changed();
  }

  /// Lets go of the marks under folders that are not in [expanded], outside
  /// the selection: the list is on screen again after the grid held the pane,
  /// and no mark is to be acted on out of sight (#979).
  void dropFolded(Set<String> expanded) {
    if (_dropFolded(expanded)) _changed();
  }

  /// Lets go of the marks on what is not a child of [folder], the one the
  /// grid shows, where nothing says they are there: not in the selection,
  /// which counts them, nor with the boxes shown. The next range starts in
  /// [folder] either way.
  void dropOutOf(String folder) {
    if (_anchor case final anchor? when parentOf(anchor) != folder) moved();
    if (showsBoxes) return;
    final before = _paths.length;
    _paths.removeWhere((path) => parentOf(path) != folder);
    if (_paths.length != before) _changed();
  }

  bool _dropFolded(Set<String> expanded) {
    if (selecting) return false;
    final before = _paths.length;
    _paths.removeWhere((path) => !_isUnderOpenFolders(path, expanded));
    return _paths.length != before;
  }

  /// Brings [headed] in line with [boxes], which tells nobody.
  void settle() {
    if (_disposed) return;
    _headed.value =
        selecting || (_paths.isNotEmpty && (boxes || _paths.length > 1));
  }

  /// Tells the listeners, and ends the selection when its last mark went.
  void _changed() {
    if (_disposed) return;
    if (_paths.isEmpty) {
      _selecting.value = false;
    } else if (startsSelecting) {
      _selecting.value = true;
    }
    settle();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _selecting.dispose();
    _headed.dispose();
    super.dispose();
  }

  /// Whether every folder above [path] is in [expanded].
  static bool _isUnderOpenFolders(String path, Set<String> expanded) {
    for (var cut = path.lastIndexOf('/'); cut > 0;) {
      if (!expanded.contains(path.substring(0, cut))) return false;
      cut = path.lastIndexOf('/', cut - 1);
    }
    return true;
  }
}
