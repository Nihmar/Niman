/// The app's task on Android (#531): Save on a page shared from the
/// browser sends the user back to it while the capture goes on, the
/// activity — and the engine the capture runs in — kept rather than
/// finished, as `SystemNavigator.pop` would.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';

const MethodChannel _channel = MethodChannel('niman/task');

/// Whether the system knows the `shortService` foreground service type,
/// which is Android 14's; false elsewhere than Android, and on an older
/// Android, where the service runs untyped.
Future<bool> supportsShortService() async {
  if (!Platform.isAndroid) return false;
  try {
    return await _channel.invokeMethod<bool>('supportsShortService') ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

/// Moves the app behind the one the user came from; elsewhere than
/// Android, nothing.
Future<void> moveTaskToBack() async {
  if (!Platform.isAndroid) return;
  try {
    await _channel.invokeMethod<bool>('moveToBack');
  } on PlatformException catch (error) {
    const AppLogger(name: 'capture').warning('task not moved back: $error');
  } on MissingPluginException {
    // An engine without the activity's channels: there is nothing to move.
  }
}

/// Keeps the app's process with a fixed notification that says [notice], of
/// the category named [channel]; with a null [notice], stops. With [ask] the
/// user is asked for the permission to show notifications. False where the
/// system refused it, and elsewhere than Android.
Future<bool> keepTaskOpen(
  String? notice, {
  required String channel,
  bool ask = false,
}) async {
  if (!Platform.isAndroid) return false;
  try {
    return await _channel.invokeMethod<bool>('keepOpen', {
          'notice': notice,
          'channel': channel,
          'ask': ask,
        }) ??
        false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
