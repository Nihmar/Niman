import 'package:flutter/material.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/diagram_builder/diagram_kind_picker.dart';

/// The open note's Diagram command (#1415): the picker of kinds, and what
/// a kind chosen does to the note.
///
/// The toolbar's Diagram, Insert › Diagram in the editor's menu and the
/// palette's Insert diagram all come here, and every kind chosen goes
/// through [onKindChosen]: the one place a kind with a builder will open it
/// instead of dropping a starter.
final class NoteDiagramInsert {
  /// The command over the note [surface] holds.
  ///
  /// [canInsert] says whether the note takes an edit from outside the
  /// editor, [context] and [mounted] are the note view's, for the picker,
  /// and [focus] gives the editor the keyboard back.
  new({
    required this.surface,
    required this.canInsert,
    required this.context,
    required this.mounted,
    required this.focus,
  });

  /// The note on the editor surface, or null before one is open.
  final MarkdownSurfaceController? Function() surface;

  /// Whether the note takes an edit from outside the editor.
  final bool Function() canInsert;

  /// The note view's context.
  final BuildContext Function() context;

  /// Whether the note view is still mounted.
  final bool Function() mounted;

  /// Gives the editor the focus back.
  final VoidCallback focus;

  /// Opens the picker and goes on with the kind chosen.
  Future<void> open() async {
    if (!canInsert()) return;
    final kind = await showDiagramKindPicker(context());
    if (kind == null || !mounted()) return;
    onKindChosen(kind);
  }

  /// What choosing [kind] does: drops its starter at the caret.
  void onKindChosen(DiagramKind kind) {
    if (!canInsert()) return;
    surface()?.applyLineCommand(
      (text, selection) =>
          insertDiagramStarter(text: text, selection: selection, kind: kind),
      // The lines either side: the fence keeps a blank line from them.
      context: 1,
    );
    focus();
  }
}
