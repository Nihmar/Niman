import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/search_hit_actions.dart' show SearchHitOpens;
import 'package:niman/src/ui/search_hit_cursor.dart';
import 'package:niman/src/ui/search_hit_row.dart';
import 'package:niman/src/ui/search_passage_reads.dart';

/// The rows of the note hits of the results list, and what a tap on one does,
/// out of `search_screen.dart`: the screen owns the hits, the cursor and the
/// reads, and tells this what to do on each gesture.
final class SearchHitRows {
  /// Rows over the hits [hits] gives. [mark] makes the hit at an index the
  /// current one, [open] opens it, [actions] opens its menu, [meant] records
  /// that the typed search was what the user meant, [togglePassages] redraws
  /// the screen after the other passages of a row were toggled.
  new({
    required this.hits,
    required this.cursor,
    required this.passages,
    required this.opens,
    required this.meant,
    required this.mark,
    required this.open,
    required this.actions,
    required this.togglePassages,
  });

  /// The note hits held.
  final List<SearchHit> Function() hits;

  /// Which hit is the current one.
  final SearchHitCursor cursor;

  /// The passages read for the hits.
  final SearchPassageReads passages;

  /// The other ways a hit opens, where the shell has them.
  final SearchHitOpens? Function() opens;

  /// Records that the search was what the user meant.
  final VoidCallback meant;

  /// Makes the hit at an index the current one, without opening it.
  final void Function(int index) mark;

  /// Opens the hit at an index.
  final void Function(int index) open;

  /// Opens the menu of the hit at an index, where a pointer aims if given.
  final Future<void> Function(int index, {Rect? anchor}) actions;

  /// Toggles the other passages of the hit at a path and redraws the screen.
  final void Function(String path) togglePassages;

  /// The row of the note hit at [at], keyed for the reveal when it is the
  /// current one.
  Widget row(int at) {
    final hit = hits()[at];
    final current = hit.path == cursor.current;
    return KeyedSubtree(
      key: current ? cursor.key : null,
      child: SearchHitRow(
        hit: hit,
        current: current,
        passages: hit.snippet.isEmpty ? passages.of(hit) : null,
        passagesExpanded: passages.isOpen(hit.path),
        onTogglePassages: () => togglePassages(hit.path),
        onTap: () => _tap(at),
        onLongPress: () => actions(at),
        onMenu: (anchor) => actions(at, anchor: anchor),
        onNewTab: () => _newTab(at),
      ),
    );
  }

  /// A tap on a hit opens it; with `Ctrl` held, in a new tab (#712).
  void _tap(int at) {
    if (HardwareKeyboard.instance.isControlPressed && _newTab(at)) return;
    open(at);
  }

  /// Opens the hit at [at] in a new tab, where there are tabs; false when
  /// there are none.
  bool _newTab(int at) {
    final opens = this.opens();
    if (opens == null) return false;
    meant();
    mark(at);
    opens.newTab(hits()[at].path);
    return true;
  }
}
