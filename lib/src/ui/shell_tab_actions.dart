/// What a tab menu's own actions do (#712, #1452), out of `shell.dart`: the
/// menu in `note_tab_bar.dart` names the action, this runs it. The note
/// actions it shares with the tree row's menu are `ShellNoteMenu`'s.
library;

import 'package:niman/src/ui/note_tab_bar.dart';

/// Runs a tab menu's [NoteTabAction]s on the note at a library path.
final class ShellTabActions {
  /// Runs the actions; the flows are the shell's own.
  new({required this.reveal, required this.reopenClosed});

  /// Shows the note's row in the tree.
  final void Function(String path) reveal;

  /// Brings back the tab closed last (#1452).
  final void Function() reopenClosed;

  /// Runs [action] on the note at [path].
  void run(String path, NoteTabAction action) {
    switch (action) {
      case NoteTabAction.reopenClosed:
        reopenClosed();
      case NoteTabAction.reveal:
        reveal(path);
    }
  }
}
