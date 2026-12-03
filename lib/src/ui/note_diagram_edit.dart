import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/diagram_draft.dart';
import 'package:niman/src/diagrams/builder/diagram_header.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_size.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/mermaid_fence.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/diagram_builder/diagram_builder.dart';
import 'package:niman/src/ui/diagram_builder/diagram_refusal_dialog.dart';
import 'package:niman/src/ui/diagram_builder/draft_issue_message.dart';
import 'package:niman/src/ui/note_diagram_insert.dart';
import 'package:niman/src/ui/strings.dart';

/// Reopening a diagram of the note in its builder (#1415).
///
/// The Edit button of a pie, flowchart or sequence, the editor menu's and
/// the palette's **Edit diagram** all come here. The block is read back
/// into a draft; a block the builder cannot hold exactly is not opened, and
/// the person is told which line and offered the text instead. Save writes
/// the new body over the old as one undo step, and only if the note still
/// says what was read.
final class NoteDiagramEdit {
  /// The command over the note [insert] holds: its surface, its say on
  /// whether the note takes an edit, the note view's context and the focus
  /// it gives back are this command's too.
  ///
  /// [snapshot] answers, for the read pane, the note as the pane shows it
  /// when that is the editor's buffer as it is now. [showEditor] leaves the
  /// read pane for the editor, and [onEdited] hears of an edit made from
  /// the read pane.
  new({
    required this.insert,
    required this.snapshot,
    required this.showEditor,
    required this.onEdited,
  });

  /// The Diagram insert of the same note.
  final NoteDiagramInsert insert;

  /// The note on the editor surface, or null before one is open.
  MarkdownSurfaceController? Function() get surface => insert.surface;

  /// Whether the note takes an edit from outside the editor.
  bool Function() get canEdit => insert.canInsert;

  /// The note view's context.
  BuildContext Function() get context => insert.context;

  /// Whether the note view is still mounted.
  bool Function() get mounted => insert.mounted;

  /// Gives the editor the focus back.
  VoidCallback get focus => insert.focus;

  /// The buffer the read pane shows, given the editor's, when it is that
  /// buffer as it is now; null when the pane is behind.
  final SourceBuffer? Function(SourceBuffer editor) snapshot;

  /// Leaves the read pane for the editor; null where there is none.
  final VoidCallback? showEditor;

  /// The note took an edit.
  final VoidCallback onEdited;

  /// The line a pie, flowchart or sequence fence opens on when the caret is
  /// in it, or null.
  int? get fenceAtCaret {
    final surface = this.surface();
    if (surface == null) return null;
    final buffer = surface.buffer;
    final caret = buffer.lineOf(
      surface.selection.extent.clamp(0, buffer.length),
    );
    final open = mermaidFenceAround(buffer.lineAt, buffer.lineCount, caret);
    if (open == null) return null;
    final fence = mermaidFenceAt(buffer.lineAt, buffer.lineCount, open);
    return fence != null && sourceHasBuilder(fence.body) ? open : null;
  }

  /// Whether the caret is in a block the builder offers to open.
  bool get caretInDiagram => fenceAtCaret != null;

  /// Opens the block the caret is in.
  Future<void> editAtCaret() async {
    final open = fenceAtCaret;
    if (open != null) await editFromEditor(open);
  }

  /// Opens the block whose fence opens on [open] of the note in the editor.
  Future<void> editFromEditor(int open) => _edit(open, fromRead: false);

  /// Opens the block whose fence opens on [open] of the note the read pane
  /// shows: only while the pane shows the editor's note as it is, since a
  /// line number of an older snapshot is not this note's.
  Future<void> editFromRead(int open) => _edit(open, fromRead: true);

  /// [editFromEditor] for a callback that cannot wait on it: a stable
  /// tear-off, so what is built on it is not told to draw again.
  void requestFromEditor(int open) => unawaited(editFromEditor(open));

  /// [editFromRead] for a callback that cannot wait on it.
  void requestFromRead(int open) => unawaited(editFromRead(open));

  Future<void> _edit(int open, {required bool fromRead}) async {
    final surface = this.surface();
    if (surface == null || !canEdit()) return;
    final buffer = surface.buffer;
    if (fromRead && snapshot(buffer) == null) return;
    final fence = mermaidFenceAt(buffer.lineAt, buffer.lineCount, open);
    if (fence == null) {
      await _refuse(
        message: AppStrings.diagramRefusedNested,
        line: open,
        fromRead: fromRead,
      );
      return;
    }
    switch (readDraft(fence.body)) {
      case final DraftUnsupported unsupported:
        await _refuse(
          // The note's line, counted from 1 as the editor counts them.
          message: AppStrings.diagramRefusedLine(
            open + 1 + unsupported.line,
            draftIssueMessage(unsupported.issue),
          ),
          detail: unsupported.detail,
          line: open + unsupported.line,
          fromRead: fromRead,
        );
      case final DraftOk ok when isTooLargeToEdit(ok.draft):
        await _refuse(
          message: AppStrings.diagramRefusedTooLarge,
          line: open,
          fromRead: fromRead,
        );
      case final DraftOk ok:
        await _build(ok.draft, fence, fromRead: fromRead);
    }
  }

  Future<void> _refuse({
    required String message,
    required int line,
    required bool fromRead,
    String? detail,
  }) async {
    final asText = await showDiagramRefusal(
      context(),
      message: message,
      detail: detail,
    );
    if (!asText || !mounted()) return;
    final surface = this.surface();
    if (surface == null) return;
    if (!fromRead) {
      surface.jumpToLine(line, centered: true);
      focus();
      return;
    }
    // The editor is not on screen yet: the caret is asked for now, so the
    // editor opens on it, and again once it is there.
    showEditor?.call();
    surface.jumpToLine(line, centered: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted()) return;
      this.surface()?.jumpToLine(line, centered: true);
      focus();
    });
  }

  Future<void> _build(
    DiagramDraft draft,
    MermaidFence read, {
    required bool fromRead,
  }) async {
    final body = await showDiagramBuilder(
      context(),
      kind: diagramKindOfDraft(draft),
      initial: draft,
    );
    if (!mounted()) return;
    // Nothing changed, or the builder was left: nothing is written.
    if (body == null || body == writeDraft(draft)) {
      if (!fromRead) focus();
      return;
    }
    final surface = this.surface();
    if (surface == null || !canEdit()) return;
    final buffer = surface.buffer;
    final now = mermaidFenceAt(buffer.lineAt, buffer.lineCount, read.open);
    if (now != null && now.body == read.body) {
      _replace(surface, now, body);
    } else {
      final below = await showDiagramChanged(context());
      if (!below || !mounted()) return;
      _addBelow(surface, now, body);
    }
    if (fromRead) {
      onEdited();
    } else {
      focus();
    }
  }

  /// Puts [body] where [fence]'s body is, one undo step, the caret on the
  /// line after the closing fence.
  void _replace(
    MarkdownSurfaceController surface,
    MermaidFence fence,
    String body,
  ) {
    final buffer = surface.buffer;
    final last = fence.bodyEnd(buffer.lineCount) - 1;
    final start = buffer.offsetOfLine(fence.bodyStart);
    final end = buffer.offsetOfLine(last) + buffer.lineLengthAt(last);
    final close = fence.close;
    var caret = start + body.length;
    if (close != null) {
      caret += 1 + buffer.lineLengthAt(close);
      if (close + 1 < buffer.lineCount) caret += 1;
    }
    surface.replaceRange(start, end, body, caret: SelectionModel.at(caret));
  }

  /// Adds [body] as a new diagram below [fence] (the end of the note when it
  /// is gone from where it was), one undo step.
  void _addBelow(
    MarkdownSurfaceController surface,
    MermaidFence? fence,
    String body,
  ) {
    final buffer = surface.buffer;
    final line = fence == null
        ? buffer.lineCount - 1
        : (fence.close ?? buffer.lineCount - 1);
    surface
      ..placeCaret(buffer.offsetOfLine(line) + buffer.lineLengthAt(line))
      ..applyLineCommand(
        (text, selection) =>
            insertDiagramFence(text: text, selection: selection, body: body),
        context: 1,
      );
  }
}
