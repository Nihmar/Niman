import 'dart:typed_data';

import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/source_matches.dart';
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

  /// The lines the spelling flags a word on, ascending.
  final List<int> Function() _spelling;

  /// The marks on each of [height] pixel rows of the track.
  Uint8List pixels(int height) {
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
    return rulerPixels(
      height: height,
      rows: folds.rowCount(lines),
      lines: lines,
      lineOfRow: folds.lineOf,
      layers: <RulerKind, RulerLines>{
        RulerKind.heading: (from, to) => anyLineIn(headings, from, to),
        RulerKind.spelling: (from, to) => anyLineIn(spelling, from, to),
        if (matches != null) ...<RulerKind, RulerLines>{
          RulerKind.find: (from, to) => starting(from, to).any,
          RulerKind.currentFind: (from, to) => starting(from, to).current,
        },
        RulerKind.caret: (from, to) => caret >= from && caret < to,
      },
    );
  }
}
