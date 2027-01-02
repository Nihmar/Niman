import 'dart:async';
import 'dart:io';
import 'dart:ui' show FramePhase;

import 'package:flutter/scheduler.dart';
import 'package:niman/src/core/logging.dart';

/// The process's resident memory now and its peak so far, for a log line
/// (#1144): what Android weighs when it picks a backgrounded app to kill.
/// Each action's frame line carries it, so an exported log says what every
/// open, pane and tab cost in memory as well as in time.
String memoryNow() =>
    'rss ${_mb(ProcessInfo.currentRss)} MB (peak ${_mb(ProcessInfo.maxRss)})';

String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(0);

/// How long after an action its frames are still counted as its own: past
/// the longest transition, and short of what the user does next.
const Duration _ownFrames = Duration(milliseconds: 600);

/// How long to wait before the line is written: past the second or so the
/// engine holds the timings back in a release. A window that closed before its
/// batch arrived read 0 frames, and the next one a second of somebody else's
/// (device log, 2026-09-11).
const Duration _delivered = Duration(milliseconds: 2500);

/// Logs, a few seconds later, what the action just made cost to show: when
/// its first frame was on screen and what the frames of its first
/// [_ownFrames] took, under [name] and as [what] calls it, asked for when the
/// line is written.
///
/// Call it right after the state change, or from the frame that shows it.
/// Each frame is given to the action by its own clock, so two actions in a
/// row are two lines, and share only the frames drawn for both. Nothing is
/// formatted while the frames run: that would charge the very frames it
/// measures (#46, #48).
///
/// Without a log file, as in every test, it does nothing and leaves no timer.
void logFrames(String name, String Function() what) {
  if (AppLog.file == null) return;
  final action = DateTime.now();
  final frames = <FrameTiming>[];
  SchedulerBinding.instance.addTimingsCallback(frames.addAll);
  Timer(_delivered, () {
    SchedulerBinding.instance.removeTimingsCallback(frames.addAll);
    AppLogger(name: name)
        .debug('${what()}: ${describeFrames(action, frames)}, ${memoryNow()}');
  });
}

/// What the [frames] of an [action] cost: those whose build ended after it —
/// the one it was made in among them — and started within [_ownFrames].
String describeFrames(DateTime action, List<FrameTiming> frames) {
  final own = [
    for (final frame in frames)
      if (_at(frame, FramePhase.buildFinish).isAfter(action) &&
          _at(frame, FramePhase.buildStart).isBefore(action.add(_ownFrames)))
        frame,
  ];
  if (own.isEmpty) return 'no frame drawn';
  final first = own.first;
  final shown = _at(first, FramePhase.rasterFinish).difference(action);
  final over = own.where(
    (f) =>
        f.buildDuration + f.rasterDuration > const Duration(milliseconds: 16),
  );
  Duration worst(Duration Function(FrameTiming) of) =>
      own.map(of).reduce((a, b) => a > b ? a : b);
  return 'on screen in ${_ms(shown)} (build ${_ms(first.buildDuration)}, '
      'raster ${_ms(first.rasterDuration)}); ${own.length} frame(s), '
      '${over.length} over 16 ms, '
      'worst build ${_ms(worst((f) => f.buildDuration))}, '
      'worst raster ${_ms(worst((f) => f.rasterDuration))}';
}

/// When [frame] was at [phase], by the clock the log is written with.
DateTime _at(FrameTiming frame, FramePhase phase) =>
    DateTime.fromMicrosecondsSinceEpoch(
      frame.timestampInMicroseconds(FramePhase.rasterFinishWallTime) -
          frame.timestampInMicroseconds(FramePhase.rasterFinish) +
          frame.timestampInMicroseconds(phase),
    );

String _ms(Duration d) => '${(d.inMicroseconds / 1000).toStringAsFixed(1)} ms';
