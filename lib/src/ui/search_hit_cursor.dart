import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_row_reveal.dart';

/// Which hit is the current one and how the keys move it (#712): the hit
/// last opened or stepped to, the arrows of the query field that walk the
/// hits, and the Enter that opens the one marked — or the first, once the
/// results being searched have landed (#1044).
final class SearchHitCursor {
  /// Walks the hits [hits] gives; [mark] and [open] act on the one at an
  /// index, [stale] says the list shown is the last query's and [blocked]
  /// that the keys are not the query field's now (a replace is open).
  new({
    required this.hits,
    required this.stale,
    required this.blocked,
    required this.mark,
    required this.open,
    this.escape = _never,
  });

  static bool _never() => false;

  /// The note hits held.
  final List<SearchHit> Function() hits;

  /// Whether the results on screen are the last query's.
  final bool Function() stale;

  /// Whether the keys are left alone.
  final bool Function() blocked;

  /// Makes the hit at an index the current one, in view, without opening it.
  final void Function(int index) mark;

  /// Opens the hit at an index.
  final void Function(int index) open;

  /// Escape in the query field: true when it did something with it.
  final bool Function() escape;

  /// The path of the hit last opened or stepped to: its row stays
  /// highlighted and the steps continue from it.
  String? current;

  /// The key of that row, to bring it back into view when the steps run.
  final GlobalKey key = GlobalKey();

  /// Enter was pressed while the results were stale: the first hit of the
  /// fresh ones opens when they land.
  bool openWhenFresh = false;

  /// How long a step takes to scroll its row into view.
  static const Duration _scrollTime = Duration(milliseconds: 150);

  /// Brings the hit at [index] into view (#768), by [revealSearchRow], in the
  /// results list [scroll] drives: it sits [lead] rows down for what is above
  /// the notes, among [listed] rows under that. [alive] says the list is still
  /// there.
  Future<void> reveal(
    int index, {
    required ScrollController scroll,
    required bool Function() alive,
    required int Function() lead,
    required int Function() listed,
  }) => revealSearchRow(
    rowKey: key,
    scroll: scroll,
    duration: _scrollTime,
    target: () {
      // Another step or a new search since: that one reveals its own.
      final held = hits();
      if (!alive() || index >= held.length || current != held[index].path) {
        return null;
      }
      final above = lead();
      return (index: index + above, rows: above + listed());
    },
  );

  /// Opens the next ([direction] 1) or previous (-1) hit, wrapping at
  /// either end; with no current hit the first (`F4`) or the last
  /// (`Shift+F4`) is the one. With [opening] false the hit is only marked:
  /// the arrows in the field move, `Enter` opens.
  void step(int direction, {bool opening = true}) {
    final held = hits();
    if (held.isEmpty) return;
    final now = held.indexWhere((hit) => hit.path == current);
    final next = now < 0
        ? (direction > 0 ? 0 : held.length - 1)
        : (now + direction) % held.length;
    opening ? open(next) : mark(next);
  }

  /// Opens the hit marked, or the first when none is: Enter after typing
  /// opens the top result, as the palette's does.
  void openMarkedOrFirst() {
    if (blocked()) return;
    // The results on screen are the last query's: the open waits for the
    // ones being searched (#1038).
    if (stale()) {
      openWhenFresh = true;
      return;
    }
    final held = hits();
    if (held.isEmpty) return;
    final at = held.indexWhere((hit) => hit.path == current);
    open(at < 0 ? 0 : at);
  }

  /// `↓`/`↑` in the query field move through the hits and `Enter` opens the
  /// one marked; the field keeps the cursor.
  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        escape()) {
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent || blocked() || (hits().isEmpty && !stale())) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      // The arrows do not walk the rows of a list about to be replaced.
      case LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowUp
          when stale():
        break;
      case LogicalKeyboardKey.arrowDown:
        step(1, opening: false);
      case LogicalKeyboardKey.arrowUp:
        step(-1, opening: false);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when event is KeyDownEvent:
        openMarkedOrFirst();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }
}
