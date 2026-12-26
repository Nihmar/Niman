import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/editor/note_fence.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/ui/note_diagram_edit.dart';
import 'package:niman/src/ui/note_fence_write.dart';
import 'package:niman/src/ui/note_fences.dart';
import 'package:niman/src/ui/note_view_parts.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/views/editor/view_editor.dart';

/// The `view` blocks of the open note in their editor (#1599): a new one put
/// at the caret, and one of the note's opened again from its pencil.
final class NoteViewEdit {
  /// The command over the note of [_parts].
  new(this._parts);

  final NoteViewParts _parts;

  /// The same command for the diagrams: its surface, its say on whether the
  /// note takes an edit, and the ways from the read pane and back.
  NoteDiagramEdit get _note => _parts.diagramEdit;

  /// The library, null outside one.
  ProjectSheets? get _sheets => _parts.view.services.projects;

  /// The note, library-relative.
  String? get _path => _parts.libraryPath;

  /// Puts a new one at the caret; null where there are no notes to make a view
  /// of.
  VoidCallback? insertion() =>
      _sheets == null || _path == null ? null : () => unawaited(_insert());

  /// What draws the note's `todo` and `view` fences, the read pane's when
  /// [read].
  Map<String, FenceBuilder> fences({required bool read}) => noteFences(
    _path,
    tasks: _parts.view.services.tasks,
    sheets: _sheets,
    features: _parts.features,
    onEditView: read ? requestFromRead : requestFromEditor,
  );

  /// Opens the editor on a new block, and puts it at the caret.
  Future<void> _insert() async {
    final (sheets, path) = (_sheets, _path);
    if (sheets == null || path == null || !_note.canEdit()) return;
    final body = await showViewEditor(
      _note.context(),
      sheets: sheets,
      notePath: path,
    );
    if (!_note.mounted()) return;
    if (body != null && _note.canEdit()) {
      _note.surface()?.applyLineCommand(
        (text, selection) => insertDrawnFence(
          text: text,
          selection: selection,
          body: body,
          language: 'view',
        ),
        context: 1,
      );
    }
    _note.focus();
  }

  /// Opens the block whose fence opens on line [open] of the note in the
  /// editor: a stable tear-off, so what is built on it is not told to draw
  /// again.
  void requestFromEditor(int open) => unawaited(_edit(open, fromRead: false));

  /// Opens the block whose fence opens on line [open] of the note the read
  /// pane shows, while it shows the note as it is.
  void requestFromRead(int open) => unawaited(_edit(open, fromRead: true));

  Future<void> _edit(int open, {required bool fromRead}) async {
    final (sheets, path) = (_sheets, _path);
    final surface = _note.surface();
    if (sheets == null || path == null || surface == null || !_note.canEdit()) {
      return;
    }
    if (fromRead && _note.snapshot(surface.buffer) == null) return;
    NoteFence? at(int line) => noteFenceAt(
      surface.buffer.lineAt,
      surface.buffer.lineCount,
      line,
      language: 'view',
    );
    void showText() => _note.showLine(open + 1, fromRead: fromRead);
    final read = at(open);
    // One in a quote or in a list has marks of theirs at the start of every
    // line: it is changed there.
    if (read == null) return showText();
    final body = await showViewEditor(
      _note.context(),
      sheets: sheets,
      notePath: path,
      source: read.body,
      onShowText: showText,
    );
    if (!_note.mounted() || body == null || !_note.canEdit()) return;
    final now = at(open);
    // The note was changed meanwhile, by a sync: nothing of it is lost.
    if (now?.body == read.body) {
      replaceFenceBody(surface, now!, body);
    } else {
      addFenceBelow(surface, now, body, language: 'view');
    }
    if (fromRead) {
      _note.onEdited();
    } else {
      _note.focus();
    }
  }
}
