/// Whether a book was read (#1523, #1524).
library;

import 'package:niman/src/reading/reading_finished.dart';

/// The read state of a book: every book has exactly one.
enum ShelfReadState {
  /// Begun and not read: it has a place, short of its end.
  reading,

  /// Neither begun nor read.
  unread,

  /// Its companion note has the day it was finished, wherever a reader is in
  /// it now.
  read;

  /// The state of a book: [read] when it has the day it was finished;
  /// [reading] when it has a place ([placed]) at [progress] (null counts as
  /// the start), short of [readThrough]; [unread] otherwise. The one rule
  /// the grid and a book's own page share.
  static ShelfReadState of({
    required bool finished,
    required bool placed,
    double? progress,
    double readThrough = readingFinished,
  }) {
    if (finished) return ShelfReadState.read;
    if (placed && (progress ?? 0) < readThrough) return ShelfReadState.reading;
    return ShelfReadState.unread;
  }
}
