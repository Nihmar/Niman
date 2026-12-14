/// The Contains lookups of a search source: one at a time, the latest the
/// one wanted (#1504).
library;

import 'package:niman/src/search/vocab/contains_expander.dart';
import 'package:niman/src/search/vocab/contains_lookup.dart';
import 'package:niman/src/search/vocab/contains_plan.dart';

/// Looks Contains pieces up among the index's terms, and drops the lookup
/// that is on when the typist goes on to another query: a walk of the whole
/// vocabulary is seconds at a million notes, and cancelling it stops it
/// within a slice.
final class ContainsLookups {
  /// Lookups through [_expander].
  new(this._expander);

  final ContainsExpander _expander;
  ContainsLookup? _active;

  /// The answer for [piece]; a lookup still on is dropped first, and a
  /// dropped one answers `ContainsFallbackReason.cancelled`.
  Future<ContainsPlan> plan(String piece) async {
    cancel();
    final lookup = _active = _expander.expand(piece);
    try {
      return await lookup.plan;
    } finally {
      if (identical(_active, lookup)) _active = null;
    }
  }

  /// Drops the lookup that is on, if any.
  void cancel() {
    _active?.cancel();
    _active = null;
  }

  /// Forgets the terms kept: the index has changed. A lookup that starts
  /// after a change never reuses the terms of the one before it.
  void invalidate() => _expander.invalidate();
}
