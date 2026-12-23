import 'dart:typed_data';

import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/source_matches.dart';
import 'package:niman/src/markdown/render/block_height_map.dart';
import 'package:niman/src/markdown/render/line_buckets.dart';
import 'package:niman/src/markdown/render/ruler_pixels.dart';
import 'package:niman/src/markdown/render/source_folds.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// What the source view's overview ruler marks (#1402): the find bar's
/// matches, the words the spelling flags, the headings and the caret's line,
/// read off what the pane already holds — the find controller's matches, and
/// the headings and the spelling as `RulerScans` read them — and never off the
/// note, a frame at a time.
final class SourceRuler {
  /// The marks of the note [_buffer] holds, with [_folds] taking no room.
  new({
    required this._buffer,
    required this._selection,
    required this._folds,
    required this._headings,
    required this._matches,
    required this._spelling,
    required this._heights,
    required this._headExtent,
  });

  /// The note.
  final SourceBuffer Function() _buffer;

  /// The caret.
  final SelectionModel Function() _selection;

  /// The folded sections.
  final SourceFolds Function() _folds;

  /// The lines the headings stand on, ascending.
  final List<int> Function() _headings;

  /// The find bar's matches, or null.
  final SourceMatches? Function() _matches;

  /// The lines the spelling flags a word on, or null before they are read.
  final LineBuckets? Function() _spelling;

  /// The heights the rows are placed with: what the scroll view's extent is
  /// made of.
  final BlockHeightMap Function() _heights;

  /// The room the scroll view leaves above the note (`SourceLook.headExtent`).
  final double Function() _headExtent;

  /// The marks on each of [height] pixel rows of the track, which stands for
  /// a note [extent] tall: the scroll view's extent and one viewport.
  Uint8List pixels(int height, double extent) {
    final buffer = _buffer();
    final lines = buffer.lineCount;
    final folds = _folds();
    final matches = _matches();
    final caret = buffer.lineOf(_selection().extent.clamp(0, buffer.length));
    final headings = _headings();
    final spelling = _spelling();
    // The offsets of a line range, for a match list that keeps offsets.
    ({bool any, bool current}) starting(int from, int to) =>
        matches!.startingWithin(
          buffer.offsetOfLine(from),
          to >= lines ? buffer.length + 1 : buffer.offsetOfLine(to),
        );
    final map = _heights();
    final rows = map.length;
    final head = _headExtent();
    // The first row that starts at or below the top of a pixel row, in the
    // scroll offsets the thumb is a fraction of: a row's offset is where
    // scrolling to it puts the thumb.
    int rowAt(int pixel) {
      if (pixel >= height) return rows;
      final local = pixel * extent / height - head;
      if (local <= 0) return 0;
      final at = map.indexAt(local);
      if (at == null) return rows;
      return map.offsetOf(at) >= local ? at : at + 1;
    }

    return rulerPixels(
      height: height,
      rows: rows,
      lines: lines,
      lineOfRow: folds.lineOf,
      rowAt: rowAt,
      layers: <RulerKind, RulerLines>{
        RulerKind.heading: (from, to) => anyLineIn(headings, from, to),
        RulerKind.spelling: (from, to) => spelling?.any(from, to) ?? false,
        if (matches != null) ...<RulerKind, RulerLines>{
          RulerKind.find: (from, to) => starting(from, to).any,
          RulerKind.currentFind: (from, to) => starting(from, to).current,
        },
        RulerKind.caret: (from, to) => caret >= from && caret < to,
      },
    );
  }
}
