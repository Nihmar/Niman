import 'dart:async';

import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/ui/note_line_commands.dart';
import 'package:niman/src/ui/note_navigation.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/note_view_parts.dart';

/// The part of [NoteViewHandle] that only forwards to a collaborator of the
/// editor: the snippets and selection commands, the line commands (#1391),
/// the moves by heading and line (#1395) and the folds (#1396).
///
/// Split out of `note_view.dart`, which holds the view's own state and
/// lifecycle (#100): the view mixes this in and names its collaborators.
mixin NoteEditorHandle implements NoteViewHandle {
  /// The note view's collaborators.
  NoteViewParts get editorParts;

  /// The moves by heading and by line number, and the folds.
  late final NoteNavigation _navigation = NoteNavigation(
    surface: () => editorParts.session.surface,
    sourceView: () => editorParts.sourceViewKey.currentState,
    outline: () => editorParts.stats.outline.value,
    showHeading: (line) => editorParts.links.jumpToHeading(line, atText: true),
    canMove: () =>
        editorParts.canInsert && !NoteViewParts.previewIn(editorParts.view),
    focus: editorParts.refocus,
  );

  /// The line commands: move, copy, delete, open and select lines.
  late final NoteLineCommands _lineCommands = NoteLineCommands(
    canInsert: () => editorParts.canInsert,
    focus: editorParts.refocus,
    sourceView: () => editorParts.sourceViewKey.currentState,
  );

  @override
  Future<void> readAloud() => editorParts.readAloud.start();

  @override
  bool handleBack() {
    final panel = editorParts.formatPanel;
    if (!panel.isOpen) return false;
    panel.close();
    return true;
  }

  @override
  void toggleFormatPanel() {
    final parts = editorParts;
    if (parts.formatPopover.hosted) {
      parts.formatPopover.toggle();
    } else if (parts.formatPanel.hosted) {
      parts.formatPanel.toggle();
    }
  }

  @override
  List<OutlineEntry> get headings => _navigation.headings;

  @override
  void goToHeading(int line) => _navigation.goToHeading(line);

  @override
  void stepHeading(int direction) => _navigation.stepHeading(direction);

  @override
  ({int line, int column, int lines})? get caretPlace => _navigation.caretPlace;

  @override
  LineTarget clampLineTarget(LineTarget target) =>
      _navigation.clampLineTarget(target);

  @override
  void goToLine(LineTarget target) => _navigation.goToLine(target);

  @override
  void runFoldCommand(FoldCommand command) => _navigation.runFold(command);

  @override
  void runLineCommand(LineCommand command) => _lineCommands.run(command);

  @override
  void insertAtCaret(String markdown) =>
      editorParts.commands.insertSnippetAtCaret(markdown);

  @override
  void expandSelection() => editorParts.commands.expandSelection();

  @override
  void shrinkSelection() => editorParts.commands.shrinkSelection();

  @override
  void insertColumns() => editorParts.commands.insertColumnsAtCaret();

  @override
  void insertDiagram() => unawaited(editorParts.diagramInsert.open());

  @override
  bool get caretInDiagram => editorParts.diagramEdit.caretInDiagram;

  @override
  void editDiagram() => unawaited(editorParts.diagramEdit.editAtCaret());

  @override
  void insertEisenhower() =>
      editorParts.commands.insertEisenhowerMatrixAtCaret();
}
