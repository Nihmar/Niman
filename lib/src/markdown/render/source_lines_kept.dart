/// The lines as they were last drawn, handed back while nothing they are drawn
/// from has changed.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/markdown/render/source_line.dart';
import 'package:niman/src/markdown/render/source_table_row.dart';

/// Hands a line's last widget back while a new one would draw the same.
///
/// The view builds at every edit and makes every line on screen a new widget;
/// the framework builds again whatever it is given a new widget for. Given the
/// one it has, it stops there: a key typed builds the line it is typed in.
final class SourceLinesKept {
  /// By the line's paragraph key, which is let go with the line.
  final Expando<SourceLine> _drawn = Expando<SourceLine>();

  /// [line], or the widget it was last drawn as when that draws the same.
  SourceLine keep(SourceLine line) {
    final last = _drawn[line.paragraphKey];
    if (last != null && drawAlike(last, line)) return last;
    return _drawn[line.paragraphKey] = line;
  }

  /// Whether [a] and [b] draw the same, field by field.
  ///
  /// A table's row does while the row laid out is the same one: its columns are
  /// as wide as the other rows make them. The callbacks are not compared: each
  /// reads the editor when it is called, and what of the line it holds, its
  /// index and its block, is compared here.
  @visibleForTesting
  static bool drawAlike(SourceLine a, SourceLine b) =>
      a.index == b.index &&
      a.styled.text == b.styled.text &&
      listEquals(a.styled.tokens, b.styled.tokens) &&
      a.paragraphKey == b.paragraphKey &&
      a.tableHeader == b.tableHeader &&
      a.shape == b.shape &&
      listEquals(a.pictures, b.pictures) &&
      a.embedResolver == b.embedResolver &&
      a.formula == b.formula &&
      a.mathCache == b.mathCache &&
      a.diagram == b.diagram &&
      listEquals(a.codeRuns, b.codeRuns) &&
      a.definition == b.definition &&
      a.pieceShift == b.pieceShift &&
      a.number == b.number &&
      a.gutterWidth == b.gutterWidth &&
      a.theme == b.theme &&
      a.syntax == b.syntax &&
      a.dark == b.dark &&
      a.hideMarkers == b.hideMarkers &&
      a.selected == b.selected &&
      a.composing == b.composing &&
      listEquals(a.misspelled, b.misspelled) &&
      a.misspelledColor == b.misspelledColor &&
      listEquals(a.deadLinks, b.deadLinks) &&
      listEquals(a.templateProblems, b.templateProblems) &&
      listEquals(a.found, b.found) &&
      listEquals(a.changed, b.changed) &&
      a.lock == b.lock &&
      a.lockFirst == b.lockFirst &&
      a.scope == b.scope &&
      listEquals(a.brackets, b.brackets) &&
      a.rowColor == b.rowColor &&
      a.fold == b.fold &&
      a.width == b.width &&
      a.spot == b.spot &&
      a.caret == b.caret &&
      a.caretOn == b.caretOn &&
      a.fence == b.fence &&
      a.outerIndent == b.outerIndent &&
      a.outerQuotes == b.outerQuotes &&
      _sameRow(a.tableRow, b);

  /// Whether [row], as drawn, is what [line] draws with the caret where it is.
  /// A line that is a table's no longer answers with no row, and is another.
  static bool _sameRow(SourceTableRow? row, SourceLine line) {
    final now = line.tableRow;
    if (row == null || now == null) return row == now;
    return identical(row.drawn, now(line.spot.value));
  }
}
