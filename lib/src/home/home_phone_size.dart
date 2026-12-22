/// How big a tile stands in the phone's column: one of its two columns or
/// both, and one to four rows.
///
/// A size of the phone's own. The desktop's cell is only where it starts
/// from: a tile nobody sized on a phone is as wide as the page and as tall
/// as its cell, and an actions tile as tall as its buttons.
library;

import 'dart:math';

import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';

/// A size in the column. No `rows` is as tall as the tile's own content:
/// the actions tile alone, whose buttons are never cut off.
typedef HomePhoneSize = ({int columns, int? rows});

/// What a kind of tile can be sized to on a phone.
extension HomePhoneKind on HomeTileKind {
  /// Whether its height follows its content, a row count only making it
  /// taller.
  bool get phoneFits => this == HomeTileKind.actions;

  /// The smallest this kind is any use at.
  ///
  /// The calendar holds seven days across: in half a phone each is under
  /// 20 px wide, too small to read or to hit, and in one row the weeks do
  /// not fit under the month's name.
  ({int columns, int rows}) get phoneLeast => switch (this) {
    HomeTileKind.journalCalendar => (columns: 2, rows: 2),
    _ => (columns: 1, rows: 1),
  };
}

/// A tile's size on a phone, read and set.
extension HomePhoneSized on HomeTile {
  /// The rows of a tile the phone gave no height.
  int? get _rowsByDefault => (kind?.phoneFits ?? false) ? null : cell.h;

  /// The size the column draws it at.
  HomePhoneSize get phoneSize {
    final least = kind?.phoneLeast ?? (columns: 1, rows: 1);
    final rows = phoneRows;
    return (
      columns: max(phoneColumns ?? HomeTile.phoneColumnCount, least.columns),
      rows: rows == null ? _rowsByDefault : max(rows, least.rows),
    );
  }

  /// Whether [move] would make it another size on a phone.
  bool canSizeOnPhone(HomeTileMove move) {
    final least = kind?.phoneLeast ?? (columns: 1, rows: 1);
    final (:columns, :rows) = phoneSize;
    return switch (move) {
      HomeTileMove.wider => columns < HomeTile.phoneColumnCount,
      HomeTileMove.narrower => columns > least.columns,
      HomeTileMove.taller => rows == null || rows < HomeTile.columns,
      // From any row count, a tile as tall as its content goes back to it.
      HomeTileMove.shorter =>
        rows != null && ((kind?.phoneFits ?? false) || rows > least.rows),
      HomeTileMove.left ||
      HomeTileMove.right ||
      HomeTileMove.up ||
      HomeTileMove.down => false,
    };
  }

  /// This tile at [size] on a phone; the desktop's cell stays as it is.
  ///
  /// Only a side that changes is written down, and one back at what it is
  /// without a size is forgotten: a tile made taller and shorter again is
  /// the tile it was, following its cell.
  HomeTile sizedOnPhone(HomePhoneSize size) {
    final now = phoneSize;
    return withPhoneSize(
      columns: size.columns == now.columns
          ? phoneColumns
          : size.columns == HomeTile.phoneColumnCount
          ? null
          : size.columns,
      rows: size.rows == now.rows
          ? phoneRows
          : size.rows == _rowsByDefault
          ? null
          : size.rows,
    );
  }
}
