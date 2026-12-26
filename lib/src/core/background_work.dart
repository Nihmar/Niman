/// A long job the user asked for, kept going with the app in the background:
/// on Android under a foreground service, whose notification says how far the
/// job is and has a Stop (`WorkService.kt`).
///
/// ponytail: one job at a time, as there is one conversion at a time. A second
/// kind of job wants a count here, for the service to end with the last.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';

const AppLogger _log = AppLogger(name: 'background');

/// What the notification of a job says: how far it is, so many done of a total,
/// and the names of its Stop and of what the system's settings call such
/// notifications.
typedef WorkNotice = ({
  String title,
  String text,
  int done,
  int total,
  String stop,
  String channel,
});

/// The service, as a job drives it.
final class BackgroundWork {
  /// The service of the running engine's activity.
  const new();

  /// The platform's way to keep a job going; null where there is none.
  static BackgroundWork? get ofPlatform =>
      Platform.isAndroid ? const BackgroundWork() : null;

  static const MethodChannel _channel = MethodChannel('niman/work');

  /// Starts the service, with the app on screen: Android refuses it to one in
  /// the background. False where it does. [onStop] hears the notification's
  /// Stop, and [onLost] that the system took the service away, which leaves the
  /// job as it would be without.
  Future<bool> start(
    WorkNotice notice, {
    required void Function() onStop,
    required void Function() onLost,
  }) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'stop') onStop();
      if (call.method == 'lost') onLost();
    });
    return await _invoke<bool>('start', _map(notice)) ?? false;
  }

  /// Shows [notice] in the place of the last one.
  Future<void> update(WorkNotice notice) => _invoke('update', _map(notice));

  /// The job is over: ends the service. A [result] stays as a notification of
  /// its own until it is pressed, or the app is back on screen.
  Future<void> end({
    ({String title, String text, String channel})? result,
  }) async {
    _channel.setMethodCallHandler(null);
    await _invoke<void>('end', {
      if (result != null) ...{
        'title': result.title,
        'text': result.text,
        'channel': result.channel,
      },
    });
  }

  static Map<String, Object> _map(WorkNotice notice) => {
    'title': notice.title,
    'text': notice.text,
    'done': notice.done,
    'total': notice.total,
    'stop': notice.stop,
    'channel': notice.channel,
  };

  static Future<T?> _invoke<T>(String method, Object arguments) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      _log.warning('$method: $error');
    } on MissingPluginException {
      // An engine without the activity's channels: there is nothing to keep.
    }
    return null;
  }
}
