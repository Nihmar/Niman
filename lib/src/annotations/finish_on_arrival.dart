/// Marks a file as read when the reader arrives at its end (#1524): the day
/// goes into the companion note's `finished:`, if it holds none.
///
/// It listens to `ReadingPositions.arrivals`, which says a reader moved *onto*
/// the end, not that one is there; so a file opened at its end, or rested at
/// again, writes nothing, and a file marked as unread stays so until the next
/// arrival. The write happens behind the reader, off its frames: the reader
/// has gone on by then, and a failure is logged, never shown.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/annotations/verdict_notes.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/reading/reading_positions.dart';

/// Writes the day a library's files are read to the end.
final class FinishOnArrival {
  /// Follows [arrivals] of the library whose root [root] answers, writing
  /// through the [verdicts] that library has — none while it is closed, or
  /// while the feature is off — on the day [today] gives.
  ///
  /// [beforeWrite] runs before a note is written (the open editors save
  /// theirs), and [onWritten] after one was.
  new({
    required this.arrivals,
    required this.root,
    required this.verdicts,
    this.today = DateTime.now,
    this.beforeWrite,
    this.onWritten,
  });

  /// The files the reader arrived at the end of.
  final Stream<ReadingArrival> arrivals;

  /// The open library's root, or null when none is.
  final String? Function() root;

  /// The open library's verdicts, or null when they are not to be written.
  final Future<VerdictNotes?> Function() verdicts;

  /// Today, local time.
  final DateTime Function() today;

  /// Runs before a note is written.
  final Future<void> Function()? beforeWrite;

  /// Runs after a note was written.
  final VoidCallback? onWritten;

  static const AppLogger _log = AppLogger(name: 'finished');

  StreamSubscription<ReadingArrival>? _subscription;

  /// Starts listening.
  void start() {
    _subscription ??= arrivals.listen((arrival) => unawaited(finish(arrival)));
  }

  /// Stops listening.
  void stop() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  /// Marks the file of [arrival] as finished today, unless it already is, or
  /// it is not a file of the open library. Says whether it wrote.
  Future<bool> finish(ReadingArrival arrival) async {
    if (arrival.root != root()) return false;
    try {
      final notes = await verdicts();
      if (notes == null) return false;
      await beforeWrite?.call();
      final wrote = await notes.finishIfUnset(arrival.path, today());
      if (wrote) onWritten?.call();
      return wrote;
    } on Object catch (error) {
      _log.warning('could not mark ${arrival.path} as read: $error');
      return false;
    }
  }
}
