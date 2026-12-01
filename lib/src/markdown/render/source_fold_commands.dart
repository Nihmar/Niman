import 'package:flutter/foundation.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/fold_anchor.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/markdown/render/source_folds.dart';
import 'package:niman/src/markdown/render/source_sections.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The folding commands of the source view (#1396): toggle the fold at the
/// caret, fold all, unfold all — and the folds as a tab remembers them, which
/// it puts back by their lines and what the lines said.
///
/// The view owns it and hands it the buffer, the folds and the ranges
/// ([SourceSections]) they come from, the note's blocks and headings as the
/// scan behind the colours has them, and the few things it asks of the view.
/// Nothing here reads the note but the lines and blocks it is asked about.
final class SourceFoldCommands {
  /// The commands over the view's [_buffer], [_folds] and [_sections].
  new({
    required this._buffer,
    required this._selection,
    required this._folds,
    required this._sections,
    required this._blocks,
    required this._blockAt,
    required this._headings,
    required this._enabled,
    required this._reshape,
    required this._placeCaret,
    required this._revealCaret,
    required this._changed,
  });

  /// The note.
  final SourceBuffer Function() _buffer;

  /// The caret's offset.
  final int Function() _selection;

  /// The folds.
  final SourceFolds Function() _folds;

  /// Where the ranges the note folds end.
  final SourceSections Function() _sections;

  /// The note's blocks, or null while there is no scan.
  final List<Block>? Function() _blocks;

  /// The block holding a line, or null while there is no scan.
  final Block? Function(int line) _blockAt;

  /// The note's headings, in line order, or null while there is no scan.
  final List<OutlineEntry>? Function() _headings;

  /// Whether the view offers folds: a gutter, and a note short enough.
  final bool Function() _enabled;

  /// Runs a change of the folds so the rows are measured anew
  /// (`SourceRows.reshape`).
  final void Function(bool Function() change) _reshape;

  /// Puts the caret at an offset and keeps it on screen.
  final void Function(int offset) _placeCaret;

  /// Unfolds what hides the caret.
  final VoidCallback _revealCaret;

  /// The folds changed: the view draws again and the place is kept.
  final VoidCallback _changed;

  /// How many folds a tab remembers: the first ones, in the note's order.
  static const int rememberedLimit = 128;

  /// How far up the list a heading or an item is looked for.
  static const int _maxHops = 5000;

  /// Runs [command].
  void run(FoldCommand command) {
    if (!_enabled()) return;
    switch (command) {
      case FoldCommand.toggle:
        toggle();
      case FoldCommand.foldAll:
        foldAll();
      case FoldCommand.unfoldAll:
        unfoldAll();
    }
  }

  /// Folds the range the caret is in, or unfolds it: the caret's own line
  /// when it opens one, else the innermost range around it — a code block, a
  /// quote, the list item, the heading's section.
  void toggle() {
    final folds = _folds();
    final buffer = _buffer();
    final line = buffer.lineOf(_selection().clamp(0, buffer.length));
    final anchor = anchorAt(line);
    if (anchor == null) return;
    final caret = _selection();
    _reshape(() {
      if (folds.isFolded(anchor)) {
        folds.unfold(anchor);
      } else if (_sections().foldableEnd(anchor) case final end?) {
        folds.fold(anchor, end);
      } else {
        return false;
      }
      return true;
    });
    _caretOutOfFolds(caret);
    _changed();
  }

  /// Folds every range that can be folded: each heading, list item with
  /// something under it, code and math block and quote of the note, outside a
  /// side-by-side column, which stays as it is laid out.
  void foldAll() {
    final blocks = _blocks();
    if (blocks == null) return;
    final sections = _sections();
    final ranges = <(int, int)>[];
    for (final block in blocks) {
      if (block.divDepth > 0) continue;
      if (sections.foldableEnd(block.startLine) case final end?) {
        ranges.add((block.startLine, end));
      }
    }
    if (ranges.isEmpty) return;
    final caret = _selection();
    _reshape(() {
      _folds().foldMany(ranges);
      return true;
    });
    _caretOutOfFolds(caret);
    _changed();
  }

  /// Unfolds every fold.
  void unfoldAll() {
    final folds = _folds();
    if (folds.anchors.isEmpty) return;
    _reshape(() {
      folds.unfoldAll();
      return true;
    });
    _changed();
  }

  /// The line whose fold a toggle at [line] flips: [line] when it is folded
  /// or opens a range, else the first line of the innermost range it is in;
  /// null when it is in none.
  int? anchorAt(int line) {
    final folds = _folds();
    final sections = _sections();
    if (folds.isFolded(line) || sections.canFold(line)) return line;
    final block = _blockAt(line);
    if (block != null) {
      final opens = switch (block.kind) {
        BlockKind.fencedCode || BlockKind.math || BlockKind.quote => true,
        _ => false,
      };
      if (opens && sections.canFold(block.startLine)) return block.startLine;
      if (_itemAround(block, line) case final item?) return item;
    }
    return _headingAround(line);
  }

  /// The first line of the innermost list item around [line] that has a range
  /// to fold, [block] being the block [line] is in; null when there is none.
  int? _itemAround(Block block, int line) {
    final sections = _sections();
    var depth = block.listDepth;
    var from = block;
    var hops = 0;
    while (depth >= 0) {
      // The nearest item of this depth at or above the block.
      var item = from.kind == BlockKind.listItem && from.listDepth == depth
          ? from
          : null;
      var cursor = from;
      while (item == null && cursor.startLine > 0 && hops++ < _maxHops) {
        final before = _blockAt(cursor.startLine - 1);
        if (before == null || before.listDepth < depth) break;
        cursor = before;
        if (before.kind == BlockKind.listItem && before.listDepth == depth) {
          item = before;
        }
      }
      if (item == null) return null;
      final end = sections.foldableEnd(item.startLine);
      if (end != null && end > line) return item.startLine;
      depth--;
      from = item;
    }
    return null;
  }

  /// The heading whose section [line] is in and can be folded: the nearest
  /// above, else the one that holds it, up to the top of the outline.
  int? _headingAround(int line) {
    final headings = _headings();
    if (headings == null || headings.isEmpty) return null;
    final sections = _sections();
    // The last heading at or above the line.
    var low = 0;
    var high = headings.length;
    while (low < high) {
      final mid = (low + high) >> 1;
      if (headings[mid].line <= line) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    // Walking up, only a heading of a lower level than the last looked at can
    // hold the line: the siblings between are passed over.
    var level = 7;
    for (var at = low - 1; at >= 0; at--) {
      final heading = headings[at];
      if (heading.level >= level) continue;
      level = heading.level;
      final end = sections.foldableEnd(heading.line);
      if (end != null && end > line) return heading.line;
      if (level == 1) break;
    }
    return null;
  }

  /// A caret the folds took in is put where its range opens: on the end of
  /// the line that hides it, so the caret is never on a line nobody can see.
  void _caretOutOfFolds(int caret) {
    final buffer = _buffer();
    final line = buffer.lineOf(caret.clamp(0, buffer.length));
    final hidden = _folds().foldedRangeAt(line);
    if (hidden == null) return;
    final anchor = hidden.start - 1;
    _placeCaret(buffer.offsetOfLine(anchor) + buffer.lineLengthAt(anchor));
  }

  /// The folds as a tab remembers them: each folded line and what it said, the
  /// first [rememberedLimit] of them; null where the view offers no folds, so
  /// that what was remembered is left as it was.
  List<FoldAnchor>? anchors() {
    if (!_enabled()) return null;
    final buffer = _buffer();
    return [
      for (final line in _folds().anchors.take(rememberedLimit))
        if (line < buffer.lineCount)
          FoldAnchor(line: line, text: FoldAnchor.textOf(buffer.lineAt(line))),
    ];
  }

  /// Folds again what [anchors] says was folded: each on the line that still
  /// says the same — the nearest, when the note was changed outside — if that
  /// line opens a range now; the others are let go.
  void restore(List<FoldAnchor> anchors) {
    if (!_enabled() || anchors.isEmpty) return;
    final buffer = _buffer();
    final sections = _sections();
    final taken = <int>{};
    final ranges = <(int, int)>[];
    for (final anchor in anchors) {
      final line = relocateFold(
        anchor,
        lineCount: buffer.lineCount,
        lineAt: buffer.lineAt,
        taken: taken,
      );
      if (line == null) continue;
      final end = sections.foldableEnd(line);
      if (end == null) continue;
      taken.add(line);
      ranges.add((line, end));
    }
    if (ranges.isEmpty) return;
    _reshape(() {
      _folds().foldMany(ranges);
      return true;
    });
    // A caret restored inside a range that folded opens it again.
    _revealCaret();
    _changed();
  }
}
