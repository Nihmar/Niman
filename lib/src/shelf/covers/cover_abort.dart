/// The word to stop a cover being made (#1522).
library;

import 'dart:async';

/// Raised by whoever must have the file let go of (a rename, a delete, the
/// end of the cache), and heard by the work that holds it open.
final class CoverAbort {
  /// A token not yet raised.
  new();

  final Completer<void> _raised = Completer<void>();

  /// Whether it was raised.
  bool get isRaised => _raised.isCompleted;

  /// Completes when it is raised.
  Future<void> get whenRaised => _raised.future;

  /// Stops the work. Safe to call twice.
  void raise() {
    if (!_raised.isCompleted) _raised.complete();
  }
}
