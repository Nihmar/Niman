/// Taking the screen for a book read over the whole window (#621), and
/// giving it back: the one place that knows how, for the shell and for the
/// screen of a book opened from outside any library.
library;

import 'dart:async';

import 'package:flutter/services.dart' show SystemChrome, SystemUiMode;
import 'package:niman/src/core/host_platform.dart';
import 'package:niman/src/ui/window_controller.dart';

/// What holds the screen: a book's pane, and whether the system's own bars
/// are gone with it.
///
/// The shell and the screen of an outside book keep one in a
/// `ValueNotifier<BookScreen?>`, null while no book holds the screen. A book
/// that holds it without [immersive] only covers the shell: the app bar,
/// the tabs, everything of the app around it. With [immersive] it covers the
/// system's bars too — the window on the desktops, the status and navigation
/// bars on Android.
final class BookScreen {
  /// The screen held by [owner], the book's pane.
  const new(this.owner, {required this.immersive, this.inPlace = false});

  /// The pane that holds the screen: its state.
  final Object owner;

  /// Whether the system's bars are gone.
  final bool immersive;

  /// Whether the pane stays where it is: it holds the screen only to be
  /// stepped out of by Back (a book being edited, #1535).
  final bool inPlace;
}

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
