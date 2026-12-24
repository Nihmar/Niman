/// Who has the keyboard when nothing asks for it: the shell, whose key
/// bindings then still hear it.
library;

import 'package:flutter/widgets.dart';

/// Carries the focus for the app's accelerators (T-PP-10) when nothing else
/// wants it, so a keyboard-only tab switch is followed by a working next one:
/// [FocusManager] would otherwise leave nothing focused.
final class ShellFocus with WidgetsBindingObserver {
  /// The keeper for a shell that is [wide] or not, in the [context] of its
  /// route while it is [mounted].
  new({required this.wide, required this.context, required this.mounted});

  /// Whether the shell is the wide one. The phone is left alone: there,
  /// focus is the software keyboard.
  final bool Function() wide;

  /// The shell's context.
  final BuildContext Function() context;

  /// Whether the shell is still on screen.
  final bool Function() mounted;

  /// The shell's own node, over everything in it.
  final FocusNode node = FocusNode(debugLabel: 'app shortcuts');

  /// Starts watching the focus.
  void attach() {
    FocusManager.instance.addListener(_reclaim);
    WidgetsBinding.instance.addObserver(this);
  }

  /// Stops watching it.
  void dispose() {
    FocusManager.instance.removeListener(_reclaim);
    WidgetsBinding.instance.removeObserver(this);
    node.dispose();
  }

  /// Takes the focus back when it falls to nothing on a wide window.
  ///
  /// The preview's eye, a note closing, the preview opening: each lets
  /// the focus go, and it lands on the route's scope, above the shell,
  /// where no key reaches the bindings — not the next command, and not
  /// the Esc that leaves Zen (#69).
  ///
  /// Not while the window is left: the focus is on nothing then because
  /// Flutter has put it aside, and it gives it back — to the editor, the tree,
  /// the books — only when nobody took it meanwhile.
  void _reclaim() {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    if (!mounted() || !wide() || node.hasFocus) return;
    if (FocusManager.instance.primaryFocus is! FocusScopeNode) return;
    if (!(ModalRoute.of(context())?.isCurrent ?? true)) return;
    node.requestFocus();
  }

  /// Back in the window, what had the focus may be gone, and nothing says so:
  /// looked at once Flutter has given it back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _reclaim())
      ..ensureVisualUpdate();
  }
}
