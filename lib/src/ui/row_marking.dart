import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// How a press on a row marks, as a system's file manager selects: `Shift`
/// takes the rows from where the last range began, `Ctrl` or `Cmd` takes one
/// more or lets it go, both together add a range.
///
/// The keys and the rules are the tree's and the grid's alike; what the rows
/// are and the order they are in is each one's own.
abstract base class RowMarking {
  /// The keys over [marks], the row at [selectedPath] being the open one.
  new({required this.marks, required this.selectedPath});

  /// The rows marked, or null where none can be.
  final TreeMarks? Function() marks;

  /// The path of the note or folder selected in the pane, or null: with
  /// nothing marked it is the one that looks selected.
  final String? Function() selectedPath;

  /// What last pressed in the pane, as its pointer listener heard it.
  PointerDeviceKind? pointer;

  /// Whether the last press was a mouse's rather than a finger's.
  bool get byMouse => isMouse(pointer);

  /// Whether `Shift` is held.
  static bool get extending => HardwareKeyboard.instance.isShiftPressed;

  /// Whether `Ctrl`, or a Mac's `Cmd`, is held.
  static bool get adding {
    final keys = HardwareKeyboard.instance;
    return keys.isControlPressed || keys.isMetaPressed;
  }

  /// Whether the keys held make a press on a row mark it.
  bool get keyed => marks() != null && (extending || adding);

  /// Whether a press that marks gives the pane the keyboard: one of a hand
  /// that has keys. A finger's leaves them where they are.
  bool get takesKeys => byMouse || keyed;

  /// Whether [kind] is a mouse's or a trackpad's pointer.
  static bool isMouse(PointerDeviceKind? kind) =>
      kind == PointerDeviceKind.mouse || kind == PointerDeviceKind.trackpad;

  /// Marks from a press on the row at [path], the [index]th: by the keys held,
  /// or without any the row alone, or lets it go.
  void pressed(String path, int index) {
    if (extending) return extendTo(index, add: adding);
    adding ? _pick(path) : marks()?.toggle(path);
  }

  /// `Ctrl` on the row at [path]. With nothing marked the row that looks
  /// selected is one of the two, as in a file manager — not where the boxes
  /// say what is marked, and not the folder the row is in, which would take
  /// along everything beside it.
  void _pick(String path) {
    final marks = this.marks();
    if (marks == null) return;
    final first = marks.isEmpty && !marks.showsBoxes ? selectedPath() : null;
    marks.toggle(path);
    if (first == null || first == path || isUnder(first, path)) return;
    whenShown(first, () {
      if (marks.contains(path)) marks.addAll([first]);
    });
  }

  /// Marks the rows from where the range began to the [index]th, in place of
  /// what was marked or, with [add], along with it.
  void extendTo(int index, {bool add = false});

  /// Marks every row there is.
  void selectAll();

  /// Runs [then] when the row at [path] is among the rows.
  void whenShown(String path, void Function() then);
}
