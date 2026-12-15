/// The stop of a conversion, as the isolate sees it (#1547).
library;

import 'dart:async';

import 'package:niman/src/core/process_run.dart';

/// A stop asked for, heard at once wherever the isolate is waiting.
///
/// The flag is looked at between the notes; [signal] ends a wait for the UI
/// isolate's answer; and the engine process in the middle of a page is
/// killed, so a print does not run to its own timeout.
final class ConvertStop {
  final Completer<void> _signal = Completer<void>();

  /// Whether a stop was asked for.
  bool get requested => _signal.isCompleted;

  /// Completes when a stop is asked for.
  Future<void> get signal => _signal.future;

  Timer? _sweep;

  /// Asks for the stop.
  ///
  /// The engine may be a moment from being started when this lands — the run
  /// decided to print, the process is not there yet — so the kill is repeated
  /// until [close]: a process that comes up after the stop is killed too.
  void request() {
    if (requested) return;
    _signal.complete();
    killRunningProcesses();
    _sweep = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => killRunningProcesses(),
    );
  }

  /// Ends the sweep for the processes: the run is over.
  void close() => _sweep?.cancel();

  /// [wait], or null when a stop comes first.
  Future<T?> unlessStopped<T>(Future<T> wait) =>
      Future.any<T?>(<Future<T?>>[wait, signal.then<T?>((_) => null)]);
}
