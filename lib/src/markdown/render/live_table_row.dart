/// One line of a table as `live` lays it out, and the pieces it is drawn in.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:niman/src/editor/highlighting.dart';
import 'package:niman/src/markdown/table/markdown_table.dart';

/// A stretch of a row's source drawn as nothing `width` wide: the pipes and
/// the spaces between two cells' text.
typedef LiveTableGap = ({int start, int end, double width});

/// A stretch of a row's source drawn as the room of something else, in
/// `style`: an inline formula's, as wide as the formula typeset over it.
typedef LiveTableRoom = ({int start, int end, TextStyle style});

/// One cell's text on one visual line of a row laid out in fitted columns:
/// the stretch of the row's source it holds, and where its left edge stands
/// from the row's text's left edge.
typedef LiveTablePiece = ({int start, int end, double x});

/// One visual line of a row laid out in fitted columns: the cells' pieces on
/// it, left to right, and how tall it is.
typedef LiveTableLine = ({List<LiveTablePiece> pieces, double height});

/// One line of a table, as `live` lays it out.
final class LiveTableRow {
  /// Creates a row; [_wrapped] is worked out the first time a frame asks for
  /// its pieces, so a row no frame draws is never measured.
  new(
    this._wrapped, {
    required this.edges,
    required this.gaps,
    required this.fits,
    required this.aligns,
    required this.header,
    required this.delimiter,
    required this.last,
  });

  /// Where each column starts, from the text's left edge, and where the
  /// table ends: one more than there are columns.
  final List<double> edges;

  /// The stretches of the line drawn as nothing, and how wide.
  final List<LiveTableGap> gaps;

  /// Whether the table fits the pane as it wants to be.
  final bool fits;

  /// The columns' alignments, from the delimiter row.
  final List<TableAlign> aligns;

  /// The visual lines, and the tokens they were broken by.
  final (List<LiveTableLine>, List<Token>) Function() _wrapped;
  (List<LiveTableLine>, List<Token>)? _wrappedValue;

  /// Whether laying out the same text again — over [edges], in a table that
  /// [fits] or not, aligned as [aligns] say, the [last] row or not — comes to
  /// this row.
  ///
  /// A row whose visual lines no frame has asked for does not: it would ask
  /// for them of the line it stood on, which may have moved. Nor does one
  /// broken by other [tokens]: what is around a table can make a link of a
  /// cell's text.
  bool standsFor({
    required List<double> edges,
    required bool fits,
    required List<TableAlign> aligns,
    required bool last,
    required List<Token> Function() tokens,
  }) =>
      last == this.last &&
      fits == this.fits &&
      listEquals(edges, this.edges) &&
      listEquals(aligns, this.aligns) &&
      (fits ||
          delimiter ||
          switch (_wrappedValue) {
            (_, final broken) => listEquals(tokens(), broken),
            null => false,
          });

  /// The line's visual lines when the table was too wide for the pane and
  /// its columns were fitted to it: one entry a visual line, top to bottom.
  /// Empty for a line drawn as one paragraph — a table that fits, or the
  /// delimiter row, which takes no room either way.
  ///
  /// Worked out the first time a frame draws the row: a row scrolled out of
  /// view, whose pieces no frame needs, is not measured at all (#494).
  List<LiveTableLine> get wrapped => (_wrappedValue ??= _wrapped()).$1;

  /// Whether the line is the table's header, set as the read view sets it.
  final bool header;

  /// Whether the line is the delimiter row, which takes no room.
  final bool delimiter;

  /// Whether the line is the table's last: the grid's bottom is under it.
  final bool last;
}
