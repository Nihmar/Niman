/// What a tab menu's note actions do (#712, #1451), out of `shell.dart`: the
/// menu in `note_tab_bar.dart` names the action, this runs it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/note_reference_copy.dart';
import 'package:niman/src/ui/note_tab_bar.dart';

/// Runs a tab menu's [NoteTabAction]s on the note at a library path.
final class ShellTabActions {
  /// Runs the actions over [controller]'s library; the rest are the shell's
  /// own flows, the same the tree row's menu runs.
  new({
    required this.controller,
    required this.reveal,
    required this.rename,
    required this.history,
    required this.export,
    required this.reopenClosed,
  });

  /// The open library.
  final LibrarySession controller;

  /// Shows the note's row in the tree.
  final void Function(String path) reveal;

  /// Renames the note.
  final Future<void> Function(BuildContext context, String path) rename;

  /// Opens the note's history.
  final Future<void> Function(String path) history;

  /// Exports the note, a pointer's menu growing from the anchor.
  final Future<void> Function(BuildContext context, String path, Rect anchor)
  export;

  /// Brings back the tab closed last (#1452).
  final void Function() reopenClosed;

  /// Runs [action] on the note at [path].
  Future<void> run(
    BuildContext context,
    String path,
    NoteTabAction action,
    Rect anchor,
  ) async {
    switch (action) {
      case NoteTabAction.reopenClosed:
        reopenClosed();
      case NoteTabAction.reveal:
        reveal(path);
      case NoteTabAction.copyPath:
        await copyNotePath(path);
      case NoteTabAction.copyWikilink:
        await copyNoteWikilink(
          path,
          suggester: await controller.wikilinkSuggester,
        );
      case NoteTabAction.rename:
        await rename(context, path);
      case NoteTabAction.history:
        await history(path);
      case NoteTabAction.export:
        await export(context, path, anchor);
    }
  }
}
