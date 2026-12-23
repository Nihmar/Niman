/// Where the read view's selection is, in the note's own terms.
///
/// The framework's selection knows the blocks that are built, and a lazy view
/// builds few: *Select all* took the ones around the page, and a passage
/// whose two ends were a jump apart went without all the blocks between
/// them, in silence. So its two edges are kept here, by the line of the block
/// each stands by, and what is between them is told from the note.
library;

import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/markdown/render/read_selection_blocks.dart';
import 'package:niman/src/markdown/render/read_selection_edge.dart';
import 'package:niman/src/markdown/render/read_selection_parts.dart';
import 'package:niman/src/markdown/render/selected_block.dart';

/// The part of the note *Select all* takes: from line `start` to the one
/// before `end`.
typedef ReadSelectionRange = ({int start, int end});

/// The two edges of the selection, and the blocks built that show it.
final class ReadSelectionScope {
  /// The selection of the blocks `blocks` answers with.
  ///
  /// `rangeAt` is what *Select all* takes around a line, null for all there
  /// is; `topLine` is the line being read, where nothing is selected.
  new({required this._blocks, required this._rangeAt, required this._topLine});

  final ReadSelectionBlocks Function() _blocks;
  final ReadSelectionRange? Function(int line) _rangeAt;
  final int? Function() _topLine;

  /// The blocks built, each showing its part.
  final Set<SelectedBlock> built = {};

  /// Where the selection was started, and where it was taken to: that may be
  /// over the start.
  ReadSelectionEdge? start;

  /// See [start].
  ReadSelectionEdge? end;

  /// The selection area over the blocks, while there is one.
  ReadSelectionHost? host;

  /// Has the area over the blocks let its selection go.
  void Function()? letGo;

  /// Which edge the event being handed down moves, true for the end; null
  /// when it moves none, and the blocks are told again where both are.
  bool? moving;

  /// The lines the selection let go of last was on; null when it was out of
  /// sight, or there was none.
  ReadSelectionRange? _was;

  ReadSelectionParts? _parts;

  /// The selection's box, as its menu last placed itself by it; dropped
  /// when the selection changes.
  Rect? menuBox;

  /// Where the pointer last was over the area, in the window's coordinates:
  /// the stand-in for the selection's box when no menu gave it.
  Offset? pointer;

  /// Whether anything is selected, whose text need not be read to tell.
  bool get hasSelection => start != null && (host?.hasSelection ?? false);

  /// What is selected, as it is now; null when nothing is.
  ReadSelectionParts? get parts {
    final start = this.start;
    final end = this.end;
    if (start == null || end == null || !hasSelection) return null;
    if (_parts case final known? when known.anchor == _anchor) return known;
    final backwards = start.compareTo(end) > 0;
    return _parts = ReadSelectionParts(
      blocks: _blocks(),
      low: backwards ? end : start,
      high: backwards ? start : end,
      drawn: {
        for (final block in built)
          block.line: ?block.partOf(
            edge: _holds(start, block) || _holds(end, block),
          ),
      },
      anchor: _anchor,
    );
  }

  static bool _holds(ReadSelectionEdge edge, SelectedBlock block) =>
      edge.placeOf(block.line) == 0;

  Rect? get _anchor =>
      menuBox ??
      switch (pointer) {
        final at? => Rect.fromCenter(center: at, width: 0, height: 20),
        null => null,
      };

  /// Whether the text is being asked for by one that will not read it.
  bool _unread = false;

  /// What [ask] answers, the text selected being left unread meanwhile: the
  /// area reads all of it to build a menu.
  T unread<T>(T Function() ask) {
    _unread = true;
    try {
      return ask();
    } finally {
      _unread = false;
    }
  }

  /// The text selected, for the area over the blocks; null when none is.
  SelectedContent? get content =>
      hasSelection ? SelectedContent(plainText: _unread ? '' : text) : null;

  /// The text selected, empty when none is.
  String get text => parts?.text ?? '';

  /// The selection, or null when nothing is selected.
  ReadSelection? get selection => parts?.selection;

  /// Puts the text selected on the clipboard.
  Future<void> copy() async {
    final text = await parts?.gather() ?? '';
    if (text.isNotEmpty) await Clipboard.setData(ClipboardData(text: text));
  }

  /// The selection changed: what was read of it is no longer it.
  void changed() {
    _parts = null;
    menuBox = null;
  }

  /// Lets go of the selection, which was in sight or not.
  void clear({required bool visible}) {
    _was = visible ? _lines : null;
    start = end = null;
  }

  /// The lines selected.
  ReadSelectionRange? get _lines {
    final start = this.start;
    final end = this.end;
    if (start == null || end == null) return null;
    final (low, high) = start.compareTo(end) > 0 ? (end, start) : (start, end);
    return (
      start: low.side == ReadEdgeSide.after ? low.line + 1 : low.line,
      end: high.side == ReadEdgeSide.before ? high.line : high.line + 1,
    );
  }

  /// Puts the edges around what *Select all* takes: the part of the note the
  /// selection is in, else the one being read.
  ///
  /// The area lets the selection go before it asks for all, so the one it
  /// was is what counts.
  void selectAll() {
    final around = _was;
    final first = around?.start ?? _topLine() ?? 0;
    final from = _rangeAt(first);
    final to = around == null ? from : _rangeAt(around.end - 1);
    start = ReadSelectionEdge.before(from?.start ?? 0);
    end = ReadSelectionEdge.after(to == null ? _last : to.end - 1);
  }

  /// Past every line, the ones not read in yet too.
  static const int _last = 1 << 52;

  /// The edge being moved came to the block on [line], which answered
  /// [result].
  void landed(int line, SelectionResult result) {
    final edge = switch (result) {
      SelectionResult.next => ReadSelectionEdge.after(line),
      SelectionResult.previous => ReadSelectionEdge.before(line),
      _ => ReadSelectionEdge(line, ReadEdgeSide.inside),
    };
    if (moving ?? false) {
      end = edge;
    } else {
      start = edge;
    }
  }

  /// Takes an edge out of a block with nothing of the selection in it: at
  /// the end of its text it is under the block, at the start over it. The
  /// framework forgets such a block.
  void settle() {
    final start = this.start;
    final end = this.end;
    if (start == null || end == null || start.line == end.line) return;
    this.start = _settled(start, end);
    this.end = _settled(end, start);
  }

  ReadSelectionEdge _settled(ReadSelectionEdge edge, ReadSelectionEdge other) {
    if (edge.side != ReadEdgeSide.inside) return edge;
    final holds = built.any(
      (block) => block.line == edge.line && block.hasSelection,
    );
    if (holds) return edge;
    return other.compareTo(edge) > 0
        ? ReadSelectionEdge.after(edge.line)
        : ReadSelectionEdge.before(edge.line);
  }

  /// Takes the edges from the blocks: a word or a paragraph was selected.
  void readEdges() {
    final lines = [
      for (final block in built)
        if (block.value.hasSelection) block.line,
    ]..sort();
    start = lines.isEmpty
        ? null
        : ReadSelectionEdge(lines.first, ReadEdgeSide.inside);
    end = lines.isEmpty
        ? null
        : ReadSelectionEdge(lines.last, ReadEdgeSide.inside);
  }

  /// Whether every block built shows what the edges say of it.
  bool get shown {
    final start = this.start;
    final end = this.end;
    if (start == null || end == null) return true;
    return built.every((block) {
      final fromStart = start.placeOf(block.line);
      final fromEnd = end.placeOf(block.line);
      if (fromStart == 0 || fromEnd == 0) return true;
      return block.hasSelection == (fromStart != fromEnd);
    });
  }

  /// The note's text is another: a place in the one before says nothing.
  void drop() {
    if (start == null && end == null) return;
    _was = null;
    start = end = null;
    changed();
    letGo?.call();
  }
}

/// The selection area over the blocks of a [ReadSelectionScope].
abstract interface class ReadSelectionHost {
  /// Whether anything is selected.
  bool get hasSelection;

  /// A block was built: it has to show its part.
  void blocksChanged();
}
