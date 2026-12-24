/// One run over everything the dialog chose (#1548): the steps one after the
/// other, one progress for all of them, a stop that keeps what is finished, a
/// pause between two files, and the report at the end.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_step.dart';

/// Where a run is, for the card or the dialog that shows it.
@immutable
final class ConvertProgress {
  /// [done] of [total] files, [current] being made.
  const new({
    required this.done,
    required this.total,
    required this.current,
    this.part,
    this.paused = false,
    this.stopping = false,
  });

  /// Files finished.
  final int done;

  /// Files in the run, as far as the steps know.
  final int total;

  /// What is being made; empty before the first file.
  final String current;

  /// How much of the file in hand is done, 0..1; null when its engine does not
  /// say.
  final double? part;

  /// Whether the run is held, as a phone does when the app leaves the screen.
  final bool paused;

  /// Whether a stop was asked for and the work is ending.
  final bool stopping;

  /// How far, 0..1; null — a bar that only says it is working — where there is
  /// one file and its engine does not say how far it is.
  double? get fraction {
    if (total <= 0 || (total == 1 && part == null)) return null;
    return ((done + (part ?? 0)) / total).clamp(0.0, 1.0);
  }

  /// Whether "n of m" says something: there is more than one file.
  bool get several => total > 1;

  /// The same, [paused] or [stopping] as given.
  ConvertProgress copyWith({bool? paused, bool? stopping}) => ConvertProgress(
    done: done,
    total: total,
    current: current,
    part: part,
    paused: paused ?? this.paused,
    stopping: stopping ?? this.stopping,
  );
}

/// A run of steps.
final class ConvertRunner {
  /// Runs [steps] in order.
  new(this.steps)
    : progress = ValueNotifier<ConvertProgress>(
        ConvertProgress(
          done: 0,
          total: steps.fold(0, (sum, step) => sum + step.units),
          current: '',
        ),
      );

  /// What is run.
  final List<ConvertStep> steps;

  /// How far it has got.
  final ValueNotifier<ConvertProgress> progress;

  ConvertStep? _current;
  bool _stopRequested = false;
  bool _paused = false;
  bool _over = false;
  int _pauses = 0;
  Completer<void>? _resumed;
  int _doneBefore = 0;
  int _stepKnown = 0;
  int _remaining = 0;

  /// Whether the run was asked to stop.
  bool get stopRequested => _stopRequested;

  /// How many times the run was paused.
  int get pauses => _pauses;

  /// Whether the run is held.
  bool get paused => _paused;

  /// Returns when the run is not held, or when it is stopped.
  Future<void> whileHeld() async {
    final held = _resumed;
    if (held != null && !_stopRequested) await held.future;
  }

  /// Runs every step and answers with what each did.
  ///
  /// A step that ends the run — a full disk, a print engine that is gone —
  /// leaves the steps after it unstarted, as a stop does.
  Future<ConvertReport> run() async {
    try {
      return await _runSteps();
    } finally {
      // The card or dialog may still be closing: nothing it does now reaches
      // a progress that is about to be disposed.
      _over = true;
    }
  }

  Future<ConvertReport> _runSteps() async {
    final outcomes = <ConvertOutcome>[];
    var ended = ConvertRunEnd.finished;
    var remaining = steps.fold(0, (sum, step) => sum + step.units);
    for (var at = 0; at < steps.length; at++) {
      final step = steps[at];
      if (_stopRequested || ended != ConvertRunEnd.finished) {
        outcomes.add((
          step: step,
          result: ConvertStepResult.notRun(
            step.names,
            step.units,
            end: _stopRequested ? ConvertRunEnd.stopped : ended,
          ),
        ));
        continue;
      }
      await whileHeld();
      if (_stopRequested) {
        at--;
        continue;
      }
      remaining -= step.units;
      _remaining = remaining < 0 ? 0 : remaining;
      _current = step;
      _stepKnown = step.units;
      if (_paused) step.pause();
      ConvertStepResult result;
      try {
        result = await step.run(_HostOf(this, step));
      } on Object catch (error) {
        result = ConvertStepResult(
          failures: [
            ConvertFailure(
              step.names.isEmpty ? '' : step.names.first,
              ConvertReason.other,
              detail: '$error',
            ),
          ],
        );
      }
      _current = null;
      outcomes.add((step: step, result: result));
      final processed = result.converted + result.failures.length;
      // A step that ran to its end counts for all the files it knew of — a
      // zip of forty notes is forty, not the one file it made — so the bar
      // never goes back.
      _doneBefore +=
          result.end == ConvertRunEnd.finished && result.notReachedCount == 0
          ? (processed > _stepKnown ? processed : _stepKnown)
          : processed;
      if (result.end != ConvertRunEnd.finished &&
          result.end != ConvertRunEnd.stopped) {
        ended = result.end;
      }
    }
    return ConvertReport(outcomes);
  }

  /// Holds the run before its next file.
  void pause() {
    if (_paused || _stopRequested || _over) return;
    _paused = true;
    _pauses++;
    _resumed = Completer<void>();
    _current?.pause();
    progress.value = progress.value.copyWith(paused: true);
  }

  /// Lets a held run go on.
  void resume() {
    if (!_paused || _over) return;
    _paused = false;
    _resumed?.complete();
    _resumed = null;
    _current?.resume();
    progress.value = progress.value.copyWith(paused: false);
  }

  /// Stops the run: the file in hand is cut short, the finished ones stay,
  /// and no next file starts.
  Future<void> stop() async {
    if (_stopRequested || _over) return;
    _stopRequested = true;
    progress.value = progress.value.copyWith(stopping: true);
    _resumed?.complete();
    _resumed = null;
    await _current?.stop();
  }

  void _report(
    ConvertStep step,
    int done,
    int total,
    String current,
    double? part,
  ) {
    if (_over || !identical(step, _current)) return;
    final known = total > step.units ? total : step.units;
    if (known > _stepKnown) _stepKnown = known;
    progress.value = ConvertProgress(
      done: _doneBefore + done,
      total: _doneBefore + known + _remaining,
      current: current,
      part: part,
      paused: _paused,
      stopping: _stopRequested,
    );
  }
}

final class _HostOf implements ConvertStepHost {
  const new(this._runner, this._step);

  final ConvertRunner _runner;
  final ConvertStep _step;

  @override
  void progress(int done, int total, String current, {double? part}) =>
      _runner._report(_step, done, total, current, part);

  @override
  bool get stopRequested => _runner.stopRequested;

  @override
  int get pauses => _runner.pauses;

  @override
  Future<void> whileHeld() => _runner.whileHeld();
}
