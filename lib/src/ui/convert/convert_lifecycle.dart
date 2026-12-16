/// A run that waits for the app to come back (#1548): on a phone, leaving the
/// app pauses the work between two files and returning goes on — the system
/// takes the app's work away in the background, as it does text recognition's.
/// There is no service to keep it alive, and none is wanted.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/convert/convert_runner.dart';

/// Holds [runner] while the app is off the screen.
final class ConvertLifecycle with WidgetsBindingObserver {
  /// Watches the app for [runner]; [enabled] is whether this platform is one
  /// that loses its work in the background, the phones.
  new(this.runner, {bool? enabled})
    : enabled =
          enabled ??
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);

  /// The run that is held.
  final ConvertRunner runner;

  /// Whether the app is watched at all.
  final bool enabled;

  /// Starts watching.
  void attach() {
    if (enabled) WidgetsBinding.instance.addObserver(this);
  }

  /// Stops watching; a run that is held is let go.
  void detach() {
    if (!enabled) return;
    WidgetsBinding.instance.removeObserver(this);
    runner.resume();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      runner.pause();
    } else if (state == AppLifecycleState.resumed) {
      runner.resume();
    }
  }
}
