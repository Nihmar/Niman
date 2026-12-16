/// The stop and the pause of a conversion, as the isolate sees them (#1547,
/// #1548).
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
    resume();
    killRunningProcesses();
    _sweep = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => killRunningProcesses(),
    );
  }

  /// Ends the sweep for the processes: the run is over.
  void close() => _sweep?.cancel();

  Completer<void>? _resumed;
  int _pauses = 0;

  /// Whether the run is held between two notes.
  bool get paused => _resumed != null;

  /// How many times the run has been paused: a note whose attempt saw it
  /// change was interrupted by a pause, and is tried again rather than
  /// failed.
  int get pauses => _pauses;

  /// Holds the run before the next note. The note in hand finishes.
  void pause() {
    if (paused || requested) return;
    _pauses++;
    _resumed = Completer<void>();
  }

  /// Lets a held run go on.
  void resume() {
    final held = _resumed;
    _resumed = null;
    if (held != null && !held.isCompleted) held.complete();
  }

  /// Returns when the run is not held, or when a stop is asked for.
  Future<void> whileHeld() async {
    final held = _resumed;
    if (held != null) await unlessStopped<void>(held.future);
  }

  /// [wait], or null when a stop comes first.
  Future<T?> unlessStopped<T>(Future<T> wait) =>
      Future.any<T?>(<Future<T?>>[wait, signal.then<T?>((_) => null)]);
}
