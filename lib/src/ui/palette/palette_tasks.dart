/// What the palette lists under Tasks.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/search/task_events.dart';

/// The tasks the palette can offer: the open ones already in memory whose
/// text holds the words typed, and the day their due dates are read on.
@immutable
final class PaletteTasks {
  /// Tasks read by [hits], due dates read on [today].
  const new({required this.hits, required this.today});

  /// The tasks whose text holds the words of a query.
  final List<TaskEventHit> Function(String query) hits;

  /// The day a due date is told from.
  final DateTime Function() today;
}
