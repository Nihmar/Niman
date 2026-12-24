import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/shell_marked_actions.dart';
import 'package:niman/src/ui/shell_marked_entries.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_selection.dart';
import 'package:niman/src/ui/tree_marks.dart';
import 'package:niman/src/ui/tree_selection_bar.dart';
import 'package:niman/src/ui/tree_selection_header.dart';

/// The touch selection of the Files pane (#1549), on the shell's side: how it
/// starts, what ends it, and what the bar's buttons do.
///
/// It ends when the tab changes, when a note is opened by any other way than
/// a tap on the tree, and when the user lets go of the last row or closes it;
/// the marks themselves, the rows' and the bars' common ground, are
/// [TreeMarks]'.
final class TreeSelectionFlow {
  /// The selection over [marks], carrying out its actions through
  /// [actions], ended by what [nav] and [selection] report.
  new({
    required this.marks,
    required this.actions,
    required this.nav,
    required this.selection,
    required this.gridFolder,
    required this.shown,
    required this.context,
    required this.mounted,
  });

  /// The rows marked, and whether the selection is on.
  final TreeMarks marks;

  /// What the marked rows are given, the menu's and the bar's alike.
  final ShellMarkedActions actions;

  /// Where the shell is: a tab left ends the selection.
  final ShellNavigationState nav;

  /// The shell's selected note: one opened ends it.
  final ShellSelection selection;

  /// The folder the grid shows, or null while the tree holds the pane.
  final String? Function() gridFolder;

  /// Whether the Notes pane is on screen, with the rows it marks.
  final bool Function() shown;

  /// The shell's context, which an action runs on: the bar's own goes with
  /// the selection the moment the last marked row leaves the index, and an
  /// action still under way — a delete's Undo, a move's report — must reach
  /// its snack bar and its dialogs.
  final BuildContext Function() context;

  /// Whether the shell is still on screen.
  final bool Function() mounted;

  /// Starts listening to what ends the selection.
  void attach() {
    nav.tabListenable.addListener(end);
    selection.addListener(_selectionMoved);
    FocusManager.instance.addLateKeyEventHandler(_lateKey);
  }

  /// Stops listening.
  void detach() {
    nav.tabListenable.removeListener(end);
    selection.removeListener(_selectionMoved);
    FocusManager.instance.removeLateKeyEventHandler(_lateKey);
  }

  /// `Esc` lets every mark go while the pane shows them, wherever the keyboard
  /// is: the tree and the grid hear the key only while they hold it, and they
  /// lose it to the note, to another place of the rail, and to the shell each
  /// time the window is left.
  ///
  /// Late: what holds the keyboard — a field, the find bar, a menu, Zen —
  /// was offered the key first and left it. A dialog or a screen over the
  /// shell has it to itself.
  KeyEventResult _lateKey(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        marks.isEmpty ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed ||
        !mounted() ||
        !shown() ||
        !(ModalRoute.of(context())?.isCurrent ?? true)) {
      return KeyEventResult.ignored;
    }
    marks.clear();
    return KeyEventResult.handled;
  }

  /// Starts the selection with the row at [path] marked.
  void start(String path) => marks.start(path);

  /// Starts the selection with every file under [folder] marked — all of its
  /// files, at any depth, and no folders. Without [folder], it is the grid's
  /// shown folder or the folder holding the anchored row in the tree.
  ///
  /// The files are read from the index: when the selection was closed, a row
  /// was marked or the tab was left meanwhile, what was read is dropped.
  Future<void> selectAllInFolder({String? folder}) async {
    final edition = marks.edition;
    final tab = nav.tabListenable.value;
    final controller = actions.rows.controller;
    final ops = controller.ops;
    if (ops == null) return;
    var target = folder;
    if (target == null) {
      final grid = gridFolder();
      if (grid != null) {
        target = grid;
      } else {
        final anchor = marks.anchor;
        if (anchor == null) return;
        final found = await controller.tree.byPaths([anchor]);
        final note = found[anchor];
        if (note == null) return;
        target = note.isDir ? note.path : parentOf(note.path);
      }
    }
    final paths = await ops.notePathsUnder(target);
    if (!mounted() ||
        marks.edition != edition ||
        nav.tabListenable.value != tab) {
      return;
    }
    marks.startAll(paths, folder: target);
  }

  /// Ends it: every mark goes. The desktop's plain marks are not its own to
  /// let go of.
  void end() {
    if (marks.selecting) marks.clear();
  }

  /// A note opened by the palette, a link, the search, a tab: the screen
  /// moves on, and the selection with it. A folder entered in the grid is no
  /// such move.
  void _selectionMoved() {
    if (selection.shift == NoteShift.opened) end();
  }

  /// [header] with the selection's header over it while the selection is on
  /// (#1549), at its height: the pane below does not move.
  Widget overHeader(Widget header, {required double height}) =>
      ListenableBuilder(
        listenable: marks.selectingListenable,
        builder: (context, _) => Stack(
          children: [
            header,
            if (marks.selecting)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: TreeSelectionHeader(
                  marks: marks,
                  height: height,
                  onSelectAll: () => unawaited(selectAllInFolder()),
                ),
              ),
          ],
        ),
      );

  /// The selection's bar, at the foot of the column while the selection is
  /// on and nothing while it is not (#1549). It takes its height from the
  /// pane above it, which keeps every row where it was.
  Widget atFoot() => ListenableBuilder(
    listenable: marks.selectingListenable,
    builder: (context, _) => marks.selecting
        ? bar(TreeSelectionBarShape.wide)
        : const SizedBox.shrink(),
  );

  /// The bar of the marked rows' actions, [withCount] when it also carries
  /// the close button and the count.
  Widget bar(TreeSelectionBarShape shape, {bool withCount = false}) =>
      TreeSelectionBar(
        marks: marks,
        findAll: _findAll,
        onAction: run,
        shape: shape,
        withCount: withCount,
      );

  /// The rows at [paths] as the index has them, for the bar to know what the
  /// marked rows can be given.
  Future<Map<String, Note>> _findAll(Iterable<String> paths) =>
      actions.rows.controller.ops == null
      ? Future<Map<String, Note>>.value(const <String, Note>{})
      : actions.rows.controller.tree.byPaths(paths);

  /// Carries out [action] on the marked rows, a dialog of it growing from
  /// [anchor]. The selection ends when it was carried out and stays when the
  /// user turned back.
  Future<void> run(MarkedAction action, Rect anchor) async {
    final paths = marks.toList();
    if (paths.isEmpty) return;
    final facts = await actions.batch.facts(paths);
    if (!mounted()) return;
    await actions.run(context(), action, paths, facts, anchor);
  }
}
