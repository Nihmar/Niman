import 'package:flutter/foundation.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/render/source_view.dart';

/// The open note's line commands (#1391): what the keys, the command palette
/// and the menus run to move, copy, delete, open and select lines.
///
/// They work on the source editor's own selection, as one undo step each; the
/// note view owns this and hands it the source pane, through a callback read
/// when a command runs.
final class NoteLineCommands {
  /// The commands over the source pane [sourceView] gives.
  ///
  /// [canInsert] says whether the note takes an edit from outside the
  /// editor, and [focus] gives the editor the keyboard back.
  new({required this.canInsert, required this.focus, required this.sourceView});

  /// Whether the note takes an edit from outside the editor.
  final bool Function() canInsert;

  /// Gives the editor the focus back.
  final VoidCallback focus;

  /// The source pane's state, when it is built.
  final MarkdownSourceViewState? Function() sourceView;

  /// Runs [command] on the lines the selection touches; nothing happens
  /// where there is no source editor on screen.
  void run(LineCommand command) {
    if (!canInsert()) return;
    final view = sourceView();
    if (view == null) return;
    view.runLineCommand(command);
    focus();
  }
}
