/// The frame of a screen that reads one book or comic over the whole app
/// (#281, #1420, #1526): the outside-a-library screen and the screen of a
/// comic read online from a catalog.
///
/// It is the bar — the window's own slim one where the app draws its title
/// bar, an app bar elsewhere — and what is the same for every such screen:
/// the device's look put over the library's while it is up, full screen taken
/// for the window and given back, and Back leaving full screen before it
/// leaves the screen.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/reading/device_look.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/title_bar.dart';
import 'package:niman/src/ui/window_controller.dart';

/// A screen's bar and its way out around [body].
final class ReaderScreenFrame extends StatefulWidget {
  /// Frames [body] under a bar called [title], with [actions] before the
  /// window's own buttons.
  ///
  /// [fullScreen] is what holds the screen: the reader's pane sets it, the
  /// frame takes the window for it and Back clears it. [looks] are the
  /// device's looks, shown before [body] is, and taken away once the screen
  /// is gone. A null [body] — the book is not known yet — shows a spinner.
  const new({
    required this.title,
    required this.window,
    required this.fullScreen,
    required this.body,
    this.actions = const [],
    this.looks = const [],
    this.titleKey,
    this.barKey,
    this.loadingKey,
    super.key,
  });

  /// What the bar says.
  final String title;

  /// The window seam: whether the app draws its own bar, and full screen.
  final WindowController window;

  /// What holds the screen; null while no reader does.
  final ValueNotifier<BookScreen?> fullScreen;

  /// What is read; null until it can be.
  final Widget? body;

  /// The buttons of the bar.
  final List<Widget> actions;

  /// The device's looks the screen puts over the library's.
  final List<DeviceLook> looks;

  /// The key of the title in an app bar.
  final Key? titleKey;

  /// The key of the window's slim bar.
  final Key? barKey;

  /// The key of the spinner.
  final Key? loadingKey;

  @override
  State<ReaderScreenFrame> createState() => _ReaderScreenFrameState();
}

final class _ReaderScreenFrameState extends State<ReaderScreenFrame> {
  bool _taken = false;
  bool _looksShown = false;

  @override
  void initState() {
    super.initState();
    widget.fullScreen.addListener(_onFullScreen);
    unawaited(_showLooks());
  }

  @override
  void dispose() {
    widget.fullScreen.removeListener(_onFullScreen);
    if (_taken) applyFullScreen(widget.window, on: false);
    final looks = widget.looks;
    // After the frame: the books under this screen listen to the look, and
    // the tree is locked while it is taken down.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final look in looks) {
        look.hide();
      }
    });
    super.dispose();
  }

  Future<void> _showLooks() async {
    // All of them are over their library's while the screen is up: what is
    // read on it may be asked for again as the other kind.
    await Future.wait([for (final look in widget.looks) look.show()]);
    if (mounted) setState(() => _looksShown = true);
  }

  void _onFullScreen() {
    final on = widget.fullScreen.value?.immersive ?? false;
    if (on == _taken) return;
    _taken = on;
    applyFullScreen(widget.window, on: on);
  }

  @override
  Widget build(BuildContext context) {
    final window = widget.window;
    final body = widget.body;
    return PopScope(
      // Back leaves full screen first, then closes the screen. Not a
      // `canPop` that follows the full screen: a pane disposed in it clears
      // the notifier while the tree is locked, and nothing may rebuild then.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (widget.fullScreen.value != null) {
          widget.fullScreen.value = null;
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: window.customTitleBar
            ? null
            : AppBar(
                title: Text(widget.title, key: widget.titleKey),
                actions: widget.actions,
              ),
        body: Column(
          children: [
            if (window.customTitleBar)
              SlimTitleBar(
                key: widget.barKey,
                title: widget.title,
                window: window,
                actions: widget.actions,
                leading: BackButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            Expanded(
              child: body == null || !_looksShown
                  ? Center(
                      child: CircularProgressIndicator(key: widget.loadingKey),
                    )
                  : body,
            ),
          ],
        ),
      ),
    );
  }
}
