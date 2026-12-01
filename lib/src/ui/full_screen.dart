/// Taking the screen for a book read in full screen (#621), and giving it
/// back: the one place that knows how, for the shell and for the screen of
/// a book opened from outside any library.
library;

import 'dart:async';

import 'package:flutter/services.dart' show SystemChrome, SystemUiMode;
import 'package:niman/src/core/host_platform.dart';
import 'package:niman/src/ui/window_controller.dart';

/// Takes the screen, or gives it back when [on] is false: [window] on the
/// desktops, the system bars on Android.
void applyFullScreen(WindowController window, {required bool on}) {
  if (HostPlatform.isMobile) {
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
      ),
    );
  } else {
    unawaited(window.setFullScreen(on: on));
  }
}
