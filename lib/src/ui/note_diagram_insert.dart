import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/diagram_builder/diagram_builder.dart';
import 'package:niman/src/ui/diagram_builder/diagram_kind_picker.dart';

/// The open note's Diagram command (#1415): the picker of kinds, and what
/// a kind chosen does to the note.
///
/// The toolbar's Diagram, Insert › Diagram in the editor's menu and the
/// palette's Insert diagram all come here, and every kind chosen goes
/// through [onKindChosen]: a kind with a builder opens it and writes what it
/// made, any other drops its starter.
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
    final kind = await showDiagramKindPicker(
      context(),
      builds: diagramKindHasBuilder,
    );
    if (kind == null || !mounted()) return;
    onKindChosen(kind);
  }

  /// What choosing [kind] does: opens its builder, or drops its starter at
  /// the caret.
  void onKindChosen(DiagramKind kind) {
    if (!canInsert()) return;
    if (diagramKindHasBuilder(kind)) {
      unawaited(_build(kind));
      return;
    }
    surface()?.applyLineCommand(
      (text, selection) =>
          insertDiagramStarter(text: text, selection: selection, kind: kind),
      // The lines either side: the fence keeps a blank line from them.
      context: 1,
    );
    focus();
  }

  /// Runs the builder for [kind] and writes the fence it made at the caret,
  /// as one undo step.
  Future<void> _build(DiagramKind kind) async {
    final body = await showDiagramBuilder(context(), kind: kind);
    if (!mounted()) return;
    if (body != null && canInsert()) {
      surface()?.applyLineCommand(
        (text, selection) =>
            insertDiagramFence(text: text, selection: selection, body: body),
        context: 1,
      );
    }
    focus();
  }
}
