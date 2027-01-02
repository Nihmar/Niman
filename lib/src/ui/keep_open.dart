/// *Keep Niman open*: a fixed notification that asks Android not to close the
/// app in the background (`KeepOpenService.kt`).
///
/// Android closes the apps nobody is looking at, and some makers do it sooner
/// than Android would, whatever the battery settings say: what a log of a
/// realme showed is a process ended after two minutes, and after three hours.
/// The desktops have the tray for this (`close_to_tray.dart`), and iOS has
/// nothing of the kind to offer.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/android_task.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/strings.dart';

/// The *Keep Niman open* setting, as the system is told of it.
abstract final class KeepOpen {
  static const AppLogger _log = AppLogger(name: 'keep open');

  /// Whether it is a setting here.
  static bool get offered => defaultTargetPlatform == TargetPlatform.android;

  /// Puts the notification up, in the app's language, or takes it down. With
  /// [ask], the user is asked for the permission to show it.
  static Future<void> apply({required bool enabled, bool ask = false}) async {
    final done = await keepTaskOpen(
      enabled ? AppStrings.keepOpenNotice : null,
      channel: AppStrings.keepOpenTitle,
      ask: ask,
    );
    if (enabled) _log.info(done ? 'on' : 'refused by the system');
  }
}
