/// The word to stop the reading of the duplicates (#1582).
library;

import 'dart:async';

/// Asked by whoever wants the files let go of: the user's *Stop*, or an
/// operation on a file being read. The read ends at its next piece, its file
/// closed.
final class DuplicateStop {
  final Completer<void> _asked = Completer<void>();

  /// Whether the stop was asked for.
  bool get isAsked => _asked.isCompleted;

  /// Completes when it is.
  Future<void> get whenAsked => _asked.future;

  /// Asks for it. A second call does nothing.
  void ask() {
    if (!_asked.isCompleted) _asked.complete();
  }
}
