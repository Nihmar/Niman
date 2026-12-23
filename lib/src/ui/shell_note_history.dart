/// Back and forward through the notes shown (#700), Back going up the page on
/// screen first, and the mouse's two side buttons that ask for it on a
/// desktop.
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/core/host_platform.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/shell_page_back.dart';
import 'package:niman/src/ui/shell_workspace.dart';

/// Takes the window back and forward through its [ShellWorkspace.history].
final class NoteHistoryNavigator {
  /// Steps through [workspace]'s history; [missing] answers which of the
  /// paths it is given the disk no longer has, and [show] shows a note the
  /// way the shell shows any other. [page] is asked before [back] steps.
  const new({
    required this.workspace,
    required this.missing,
    required this.show,
    this.page = _noPage,
  });

  /// The window's notes and their history.
  final ShellWorkspace workspace;

  /// The paths among those given that are gone from disk.
  final Future<Set<String>> Function(Iterable<String> paths) missing;

  /// Shows the note at a library-relative path.
  final void Function(String path) show;

  /// The page on screen, which may go up a level of its own while the
  /// history stays where it is; null where there is none to ask.
  final ShellPageBack? Function() page;

  static ShellPageBack? _noPage() => null;

  /// Whether [back] has somewhere to go, up the page or to a note.
  bool get canBack => (page()?.available ?? false) || backTarget != null;

  /// The note [back] shows: the one the history has as shown while no
  /// note is on screen — a new tab, an empty pane, left without a step —
  /// and the one before it otherwise. Null with neither.
  String? get backTarget =>
      _reopens ? workspace.history.current : workspace.history.previous;

  /// Whether [back] shows the history's current note again rather than
  /// stepping: the screen left it for no note at all.
  bool get _reopens =>
      workspace.value.activePath == null && workspace.history.current != null;

  /// Goes up the page on screen, or shows the note before, if there is one.
  Future<void> back() async {
    if (page()?.take() ?? false) return;
    await _step(back: true);
  }

  /// Shows the note after, once the history went back.
  Future<void> forward() => _step(back: false);

  /// Shows the next note in that direction the disk still has: a deleted
  /// one leaves the history and the step goes on past it. A note open
  /// shows its tab; one closed since opens in the place of the showing
  /// tab, as a page does in a browser, where it was left (#1076).
  Future<void> _step({required bool back}) async {
    final history = workspace.history;
    while (true) {
      final reopen = back && _reopens;
      final target = back ? backTarget : history.next;
      if (target == null) return;
      final gone = await missing([target]);
      if (gone.contains(target)) {
        history.forget(target);
        continue;
      }
      // Something was shown while the disk answered: step from there.
      if ((back ? backTarget : history.next) != target) continue;
      // A note reopened is the history's current one already: no step.
      if (!back) {
        history.forward();
      } else if (!reopen) {
        history.back();
      }
      show(target);
      return;
    }
  }

  /// Back and forward from a keyboard while nothing in the window has the
  /// focus (#700): the phone's layout claims none, so a field keeps the
  /// software keyboard (T-PP-10), and no binding of the shell hears a key
  /// then. With a focus, the shell's bindings answer, and this does not.
  bool unfocusedKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (FocusManager.instance.primaryFocus is! FocusScopeNode) return false;
    final keys = AppKeyMap.current.value;
    final keyboard = HardwareKeyboard.instance;
    if (keys.bindingOf(AppCommand.noteBack)?.accepts(event, keyboard) ??
        false) {
      unawaited(back());
      return true;
    }
    if (keys.bindingOf(AppCommand.noteForward)?.accepts(event, keyboard) ??
        false) {
      unawaited(forward());
      return true;
    }
    return false;
  }

  /// The mouse's side buttons over [child], on a desktop (#700). A phone's
  /// back button is the system's Back, which keeps its meaning.
  Widget mouseButtons(Widget child) => HostPlatform.isDesktop
      ? MouseHistoryButtons(
          onBack: () => unawaited(back()),
          onForward: () => unawaited(forward()),
          child: child,
        )
      : child;
}

/// Answers the mouse's back and forward buttons over [child] — the side
/// buttons a desktop mouse has — with [onBack] and [onForward].
final class MouseHistoryButtons extends StatelessWidget {
  /// The buttons over [child].
  const new({
    required this.onBack,
    required this.onForward,
    required this.child,
    super.key,
  });

  /// The back button was pressed.
  final VoidCallback onBack;

  /// The forward button was pressed.
  final VoidCallback onForward;

  /// What the buttons are heard over.
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    // Heard wherever the pointer is, and passed on: a pane under it still
    // takes the press as its own (it focuses on any button).
    behavior: HitTestBehavior.translucent,
    onPointerDown: (event) {
      if (event.buttons & kBackMouseButton != 0) {
        onBack();
      } else if (event.buttons & kForwardMouseButton != 0) {
        onForward();
      }
    },
    child: child,
  );
}
