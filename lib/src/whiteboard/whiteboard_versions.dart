/// Two versions of a whiteboard, read once for all the history shows of them
/// (#1608).
library;

import 'package:niman/src/core/isolate_gauge.dart';
import 'package:niman/src/whiteboard/whiteboard_compare.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

/// An older and a newer version of a whiteboard, and how they differ.
final class WhiteboardVersions {
  const new _({this.older, this.newer, this.comparison});

  factory _of(String older, String newer) {
    final before = _parsed(older);
    final after = _parsed(newer);
    return WhiteboardVersions._(
      older: before,
      newer: after,
      comparison: before == null || after == null
          ? null
          : WhiteboardComparison.of(before, after),
    );
  }

  /// Reads [older] and [newer], off the UI isolate when they are long.
  static Future<WhiteboardVersions> read(String older, String newer) async {
    if (older.length + newer.length <= _here) {
      return WhiteboardVersions._of(older, newer);
    }
    return await IsolateGauge.run(
      () => WhiteboardVersions._of(older, newer),
      'two versions of a whiteboard',
    );
  }

  /// The two texts up to this many characters are read on the caller's
  /// isolate: a few milliseconds, less than an isolate costs.
  static const int _here = 64 * 1024;

  /// The older version; null when it is no JSON Canvas.
  final WhiteboardDocument? older;

  /// The newer version; null when it is no JSON Canvas.
  final WhiteboardDocument? newer;

  /// How the two differ, card by card; null when either cannot be read.
  final WhiteboardComparison? comparison;

  static WhiteboardDocument? _parsed(String text) {
    try {
      return WhiteboardDocument.parse(text);
    } on WhiteboardParseException {
      return null;
    }
  }
}
