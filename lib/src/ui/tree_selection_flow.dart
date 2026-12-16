import 'package:flutter/material.dart';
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
  }

  /// Stops listening.
  void detach() {
    nav.tabListenable.removeListener(end);
    selection.removeListener(_selectionMoved);
  }

  /// Starts the selection with the row at [path] marked.
  void start(String path) => marks.start(path);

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
  Widget overHeader(Widget header, {required double height}) => _over(
    header,
    top: true,
    overlay: () => TreeSelectionHeader(marks: marks, height: height),
  );

  /// [footer] with the bar over its foot while the selection is on: the
  /// footer's own buttons are covered, not pushed down, and the pane above
  /// does not move. A pane with no header [withCount] has the bar carry the
  /// count too.
  Widget overFooter(Widget footer, {required bool withCount}) => _over(
    footer,
    top: false,
    overlay: () => bar(TreeSelectionBarShape.wide, withCount: withCount),
  );

  Widget _over(
    Widget under, {
    required bool top,
    required Widget Function() overlay,
  }) => ListenableBuilder(
    listenable: marks.selectingListenable,
    builder: (context, _) => Stack(
      children: [
        under,
        if (marks.selecting)
          Positioned(
            left: 0,
            right: 0,
            top: top ? 0 : null,
            bottom: top ? null : 0,
            child: overlay(),
          ),
      ],
    ),
  );

  /// The bar of the marked rows' actions, [withCount] when it also carries
  /// the close button and the count.
  Widget bar(TreeSelectionBarShape shape, {bool withCount = false}) =>
      TreeSelectionBar(
        marks: marks,
        find: find,
        onAction: run,
        shape: shape,
        withCount: withCount,
      );

  /// The row at [path] as the index has it, for the bar to know what the
  /// marked rows can be given.
  Future<Note?> find(String path) =>
      actions.rows.controller.ops?.find(path) ?? Future<Note?>.value();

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
