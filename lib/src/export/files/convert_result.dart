/// What a conversion into loose files answers (#1547).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:niman/src/export/files/export_failure.dart';

/// How a run ended.
enum ConvertEnd {
  /// Every note was tried.
  finished,

  /// The user stopped it: the files already written are kept.
  cancelled,

  /// The disk filled up: the note in hand is among the failures, and the
  /// rest were not tried, since each would fail the same way.
  diskFull,
}

/// A conversion that ran to its end, or was stopped on the way.
@immutable
final class ConvertResult {
  /// A run that ended as [end], having written [written] by [plan].
  const new({
    required this.written,
    required this.failures,
    required this.unfinished,
    required this.end,
    required this.plan,
  });

  /// The files written, absolute, as they were finally named.
  final List<String> written;

  /// The notes that could not be converted, each with its reason; the run
  /// went on past them.
  final List<ExportFailure> failures;

  /// The notes (library-relative) a stopped run did not get to: neither
  /// written nor failed.
  final List<String> unfinished;

  /// How the run ended.
  final ConvertEnd end;

  /// Where each note was to go: what a retry runs again
  /// (`ConvertRequest.retrying`).
  final ConvertPlan plan;

  /// Whether the run was cut short, by the user or by a full disk.
  bool get stopped => end != ConvertEnd.finished;
}

/// The conversion had no note to convert: a folder, or a selection, with no
/// Markdown note in it.
final class ConvertNoNotes implements Exception {
  /// Creates the failure.
  const new();

  /// What a log line reads.
  @override
  String toString() => 'There is no note to convert';
}

/// The run ended on its own, by [cause]: a missing print engine, an isolate
/// that died. What it had written is in [partial], and is on disk.
final class ConvertAborted implements Exception {
  /// A run cut off by [cause] after [partial].
  const new(this.cause, this.partial);

  /// What stopped it.
  final Object cause;

  /// What was done before.
  final ConvertResult partial;

  /// What a log line reads.
  @override
  String toString() => 'The conversion stopped: $cause';
}
