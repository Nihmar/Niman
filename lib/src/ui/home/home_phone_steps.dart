/// The heights a tile stops at when it is sized on a phone, and the size a
/// drag or a step of the menu comes to.
library;

import 'package:niman/src/home/home_phone_size.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_move.dart';
import 'package:niman/src/ui/home/home_grid.dart';

/// A height a tile can have, and the rows that say it.
typedef _Step = ({int? rows, double height});

/// The heights of [tile], the lowest first. [content] is what its own
/// content needs: an actions tile stops there, and then at the rows that are
/// taller — the ones in between would cut its buttons off.
List<_Step> _steps(HomeTile tile, double content) {
  final kind = tile.kind!;
  return [
    if (kind.phoneFits) (rows: null, height: content),
    for (var rows = kind.phoneLeast.rows; rows <= HomeTile.columns; rows++)
      if (HomeGridMetrics.heightOf(rows) case final height
          when !kind.phoneFits || height > content + 1)
        (rows: rows, height: height),
  ];
}

/// The height [tile] is drawn at.
double _heightOf(HomeTile tile, double content) {
  final rows = tile.phoneSize.rows;
  final asked = rows == null ? 0.0 : HomeGridMetrics.heightOf(rows);
  return tile.kind!.phoneFits && asked < content ? content : asked;
}

/// The size of [tile] on [columns] whose height is the closest to [height];
/// the rows it has while none is closer.
HomePhoneSize homePhoneSizeNear(
  HomeTile tile, {
  required int columns,
  required double height,
  required double content,
}) {
  var rows = tile.phoneSize.rows;
  var least = (_heightOf(tile, content) - height).abs();
  for (final step in _steps(tile, content)) {
    final far = (step.height - height).abs();
    if (far >= least) continue;
    rows = step.rows;
    least = far;
  }
  return (columns: columns, rows: rows);
}

/// The size [move] gives [tile]: a column more or less, or the next height
/// up or down.
HomePhoneSize homePhoneSizeAfter(
  HomeTile tile,
  HomeTileMove move, {
  required double content,
}) {
  final now = tile.phoneSize;
  final height = _heightOf(tile, content);
  final steps = _steps(tile, content);
  return switch (move) {
    HomeTileMove.wider => (columns: HomeTile.phoneColumnCount, rows: now.rows),
    HomeTileMove.narrower => (columns: 1, rows: now.rows),
    HomeTileMove.taller => (
      columns: now.columns,
      rows: steps
          .firstWhere(
            (s) => s.height > height + 1,
            orElse: () => (rows: now.rows, height: height),
          )
          .rows,
    ),
    HomeTileMove.shorter => (
      columns: now.columns,
      rows: steps
          .lastWhere((s) => s.height < height - 1, orElse: () => steps.first)
          .rows,
    ),
    HomeTileMove.left ||
    HomeTileMove.right ||
    HomeTileMove.up ||
    HomeTileMove.down => now,
  };
}
