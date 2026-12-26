/// One run over everything the dialog chose (#1548): the steps in order,
/// a few at once where they may, one progress for all of them, a stop that
/// keeps what is finished, a pause between two files, and the report at the
/// end.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:niman/src/convert/convert_report.dart';
import 'package:niman/src/convert/convert_step.dart';
import 'package:niman/src/sync/sync_step_pool.dart';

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

  /// How much of the file in hand is done, 0..1 — the sum of them where several
  /// are; null when no engine says.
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

/// How many files a run converts at once on this device: a few on a computer,
/// a core left for the app, and one on a phone, where memory and heat are what
/// runs out first. Past four the gain is small and the memory is not
/// (48 pages of 300 KB on twelve cores: 14.8 s, 5.3 s with four, 4.0 s with
/// eight).
int convertConcurrency() => Platform.isAndroid || Platform.isIOS
    ? 1
    : (Platform.numberOfProcessors - 1).clamp(1, 4);

/// A run of steps.
final class ConvertRunner {
  /// Runs [steps] in order, up to [concurrency] at once of the ones that may
  /// go on together ([ConvertStepApart]).
  new(this.steps, {this.concurrency = 1})
    : _remaining = steps.fold(0, (sum, step) => sum + step.units),
      progress = ValueNotifier<ConvertProgress>(
        ConvertProgress(
          done: 0,
          total: steps.fold(0, (sum, step) => sum + step.units),
          current: '',
        ),
      );

  /// What is run.
  final List<ConvertStep> steps;

  /// The most steps at work at once.
  final int concurrency;

  /// How far it has got.
  final ValueNotifier<ConvertProgress> progress;

  /// The steps at work, the one that began first first.
  final Map<ConvertStep, _At> _running = {};
  bool _stopRequested = false;
  bool _paused = false;
  bool _over = false;
  int _pauses = 0;
  Completer<void>? _resumed;
  int _doneBefore = 0;
  int _remaining;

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
    final results = <ConvertStep, ConvertStepResult>{};
    var ended = ConvertRunEnd.finished;
    // The step pool is the sync's: steps that may overlap a few at a time,
    // any other alone, in the order they were chosen.
    final pool = SyncStepPool<ConvertStep>(
      concurrency: concurrency,
      isParallel: (step) => step is ConvertStepApart && step.apart,
      keyOf: (step) => step,
    );
    await pool.run(steps, (step) async {
      if (ended == ConvertRunEnd.finished) await whileHeld();
      if (_stopRequested || ended != ConvertRunEnd.finished) {
        results[step] = ConvertStepResult.notRun(
          step.names,
          step.units,
          end: _stopRequested ? ConvertRunEnd.stopped : ended,
        );
        return;
      }
      final result = results[step] = await _runStep(step);
      if (result.end != ConvertRunEnd.finished &&
          result.end != ConvertRunEnd.stopped) {
        ended = result.end;
      }
    });
    return ConvertReport([
      for (final step in steps) (step: step, result: results[step]!),
    ]);
  }

  Future<ConvertStepResult> _runStep(ConvertStep step) async {
    final at = _running[step] = _At(step);
    _remaining -= step.units;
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
    _running.remove(step);
    final processed = result.converted + result.failures.length;
    // A step that ran to its end counts for all the files it knew of — a
    // zip of forty notes is forty, not the one file it made — so the bar
    // never goes back.
    _doneBefore +=
        result.end == ConvertRunEnd.finished && result.notReachedCount == 0
        ? max(processed, at.known)
        : processed;
    return result;
  }

  /// Holds the run before its next file.
  void pause() {
    if (_paused || _stopRequested || _over) return;
    _paused = true;
    _pauses++;
    _resumed = Completer<void>();
    for (final step in _running.keys) {
      step.pause();
    }
    progress.value = progress.value.copyWith(paused: true);
  }

  /// Lets a held run go on.
  void resume() {
    if (!_paused || _over) return;
    _paused = false;
    _resumed?.complete();
    _resumed = null;
    for (final step in _running.keys) {
      step.resume();
    }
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
    await Future.wait([for (final step in _running.keys) step.stop()]);
  }

  void _report(
    ConvertStep step,
    int done,
    int total,
    String current,
    double? part,
  ) {
    final at = _running[step];
    if (_over || at == null) return;
    at
      ..done = done
      ..known = max(at.known, total)
      ..current = current
      ..part = part;
    // Several files in hand: the one that began first is named, and what is
    // done of each counts.
    final running = _running.values;
    final parts = [for (final at in running) ?at.part];
    progress.value = ConvertProgress(
      done: running.fold(_doneBefore, (sum, at) => sum + at.done),
      total:
          running.fold(_doneBefore, (sum, at) => sum + at.known) + _remaining,
      current: running.first.current,
      part: parts.isEmpty ? null : parts.fold<double>(0, (sum, x) => sum + x),
      paused: _paused,
      stopping: _stopRequested,
    );
  }
}

/// How far a step at work is.
final class _At {
  new(ConvertStep step)
    : known = step.units,
      current = step.names.isEmpty ? '' : step.names.first;

  int done = 0;
  int known;
  String current;
  double? part;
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
