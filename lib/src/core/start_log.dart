import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/exit_log.dart';
import 'package:niman/src/core/logging.dart';

const AppLogger _log = AppLogger(name: 'start');
const MethodChannel _channel = MethodChannel('niman/task');

/// How long the frames of a start are collected before its line is written:
/// past the second or so the engine holds the timings back in a release.
const Duration _window = Duration(seconds: 3);

/// How long the app's thread may be away before the log says it was held.
const Duration _heldFor = Duration(milliseconds: 40);

/// Writes what this start cost into the log, [main] being when Dart's `main`
/// began: one line, a few seconds later, so a start can be measured on a
/// phone with no cable, from the log it exports.
///
/// The time before `main` is the system's and the engine's; only Android
/// tells it.
void logStart(DateTime main) {
  final frames = <FrameTiming>[];
  SchedulerBinding.instance.addTimingsCallback(frames.addAll);
  // A beat that comes late says the thread was held, by Dart or, on a phone,
  // by the system's own work: the two share it, and no frame tells the second.
  final held = <({DateTime from, Duration length})>[];
  var last = DateTime.now();
  final beat = Timer.periodic(const Duration(milliseconds: 10), (_) {
    final now = DateTime.now();
    final length = now.difference(last);
    if (length > _heldFor) held.add((from: last, length: length));
    last = now;
  });
  Timer(_window, () async {
    beat.cancel();
    SchedulerBinding.instance.removeTimingsCallback(frames.addAll);
    final before = await _beforeMain();
    _log.info(
      describeStart(
        main: main,
        frames: frames,
        held: held,
        process: before?.process,
        activity: before?.activity,
      ),
    );
    await logLastExits();
  });
}

/// When Android started the process and created the activity. The process
/// may be much the older: a reminder or a widget starts one with no screen.
Future<({DateTime process, DateTime activity})?> _beforeMain() async {
  if (!Platform.isAndroid) return null;
  try {
    final at = await _channel.invokeListMethod<int>('startedAt');
    if (at == null) return null;
    return (
      process: DateTime.fromMillisecondsSinceEpoch(at[0]),
      activity: DateTime.fromMillisecondsSinceEpoch(at[1]),
    );
  } on Object catch (error) {
    _log.debug('the time before main is unknown ($error)');
    return null;
  }
}

/// The line of a start: what came before [main], when the first frame was on
/// screen, the frames that took longer than 16 ms and the times the thread was
/// [held], each at the time it began.
String describeStart({
  required DateTime main,
  required List<FrameTiming> frames,
  List<({DateTime from, Duration length})> held = const [],
  DateTime? process,
  DateTime? activity,
}) {
  int since(DateTime at) => at.difference(main).inMilliseconds;
  DateTime drawn(FrameTiming frame) => DateTime.fromMicrosecondsSinceEpoch(
    frame.timestampInMicroseconds(FramePhase.rasterFinishWallTime),
  );
  final slow = [
    for (final frame in frames)
      if (frame.buildDuration + frame.rasterDuration >
          const Duration(milliseconds: 16))
        _slowFrame(since(drawn(frame).subtract(_span(frame))), frame),
  ];
  final away = [
    for (final h in held) '+${since(h.from)} for ${h.length.inMilliseconds}',
  ];
  return [
    if (process != null) 'process ${since(process)} ms',
    if (activity != null) 'activity ${since(activity)} ms',
    'main 0 ms',
    if (frames.isNotEmpty) 'first frame +${since(drawn(frames.first))} ms',
    'slow frames: ${_list(slow)}',
    'thread held: ${_list(away)}',
  ].join('; ');
}

String _list(List<String> items) =>
    items.isEmpty ? 'none' : items.take(12).join(', ');

String _slowFrame(int at, FrameTiming frame) =>
    '+$at (build ${frame.buildDuration.inMilliseconds}, '
    'raster ${frame.rasterDuration.inMilliseconds})';

/// From the start of [frame]'s build to the end of its raster.
Duration _span(FrameTiming frame) => Duration(
  microseconds:
      frame.timestampInMicroseconds(FramePhase.rasterFinish) -
      frame.timestampInMicroseconds(FramePhase.buildStart),
);
