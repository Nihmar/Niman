import 'dart:io';

import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';

const AppLogger _log = AppLogger(name: 'start');
const MethodChannel _channel = MethodChannel('niman/task');

/// Writes into the log why Android ended Niman's last processes, newest
/// first: a phone closes a backgrounded app for reasons of its own, and the
/// process that is ended cannot say which.
///
/// Some of them may be a reminder's or a widget's, which had no screen.
Future<void> logLastExits() async {
  if (!Platform.isAndroid) return;
  try {
    final exits = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'lastExits',
    );
    for (final exit in exits ?? const <Map<Object?, Object?>>[]) {
      _log.info(describeExit(exit));
    }
  } on Object catch (error) {
    _log.debug('the last exits are unknown ($error)');
  }
}

/// The line of one [exit], as `MainActivity.kt` tells it.
String describeExit(Map<Object?, Object?> exit) {
  final at = DateTime.fromMillisecondsSinceEpoch(exit['at']! as int);
  final reason = exit['reason'];
  final when = at.toString().split('.').first;
  final why = _reasons[reason] ?? 'reason $reason';
  final importance = exit['importance'];
  final said = exit['description'];
  return [
    'process ended $when: $why',
    'status ${exit['status']}',
    'it was ${_importances[importance] ?? 'of importance $importance'}',
    'rss ${(exit['rssKb']! as int) ~/ 1024} MB',
    if (said != null) 'Android says "$said"',
  ].join('; ');
}

/// `ApplicationExitInfo.REASON_*`.
const Map<int, String> _reasons = {
  0: 'unknown',
  1: 'it ended itself',
  2: 'killed by a signal',
  3: 'low memory',
  4: 'crash',
  5: 'native crash',
  6: 'not responding',
  7: 'failed to start',
  8: 'a permission changed',
  9: 'excessive resource usage',
  10: 'asked by the user',
  11: 'stopped by the user',
  12: 'a process it depended on ended',
  13: 'the system, for a reason of its own',
  14: 'frozen in the background',
  15: 'the package changed',
  16: 'the app was updated',
};

/// `RunningAppProcessInfo.IMPORTANCE_*`: how much the process mattered to
/// Android when it ended.
const Map<int, String> _importances = {
  100: 'in the foreground',
  125: 'a foreground service',
  200: 'visible',
  230: 'perceptible',
  300: 'a service',
  325: 'on a sleeping screen',
  350: 'unable to save its state',
  400: 'cached in the background',
};
