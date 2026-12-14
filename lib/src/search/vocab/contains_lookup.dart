/// A Contains piece being looked up (#1504).
library;

import 'package:niman/src/search/vocab/contains_plan.dart';

/// A Contains piece being looked up: its [plan], and a way to drop it.
final class ContainsLookup {
  /// A lookup answered by [plan]; [_onCancel] stops the work.
  new(this.plan, {this._onCancel});

  /// A lookup already answered.
  new done(ContainsPlan answer)
    : plan = Future<ContainsPlan>.value(answer),
      _onCancel = null;

  /// The answer.
  final Future<ContainsPlan> plan;

  final void Function()? _onCancel;

  /// Stops the walk of the vocabulary, if it is still on: the typist has
  /// gone on to another piece. [plan] then answers
  /// `ContainsFallbackReason.cancelled`: not a piece to read the notes for.
  void cancel() => _onCancel?.call();
}
