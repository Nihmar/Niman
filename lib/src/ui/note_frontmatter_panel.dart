/// The frontmatter fields panel over the open note (#157): how much of it
/// shows, and the field edits it makes (issue #100 moved it out of
/// `note_view.dart`).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/editor/note_column.dart';
import 'package:niman/src/links/dead_links.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/ui/frontmatter_fields.dart';
import 'package:niman/src/ui/note_frontmatter_head.dart';
import 'package:niman/src/ui/projects/note_sheet.dart';

/// The **one** panel both surfaces show (#157): the read pane puts it above
/// its preview, the live editor above its note, and neither keeps a copy of
/// the note — both hand the same head to the same widget and read the file
/// back through it.
///
/// Whether it is open is kept here ([open]), so the two panes cannot drift:
/// closed on opening a note, open while the reader says so. Where it is, is
/// the note's own scroll (`NoteHeaded`): it goes off the pane with the note's
/// first lines, and no pane shows or hides it.
final class NoteFrontmatterPanel {
  /// The panel over the note on [surface].
  new({
    required this.enabled,
    required this.surface,
    required this.sheet,
    required this.deadLinks,
    required this.onChanged,
    required this.onEdited,
  });

  /// Whether the library wants a panel at all (`NoteView.frontmatterPanel`):
  /// a library that wants none gets none.
  final bool Function() enabled;

  /// The note on the editor surface, or null before one is open.
  final MarkdownSurfaceController? Function() surface;

  /// The sheet that stands in for the panel over a note of a project (#1591).
  final NoteSheet Function() sheet;

  /// The links of the note that name nothing, those of its fields among them.
  final ValueListenable<DeadLinks> deadLinks;

  /// The panel changed: the view draws it again.
  final VoidCallback onChanged;

  /// A field edit went into the note: the preview and the statistics follow.
  final VoidCallback onEdited;

  /// Whether the reader opened the fields panel (#157).
  ///
  /// Closed until they do: the panel belongs to the note's first lines, and
  /// what it shows is a tap away rather than in the way of every note opened.
  bool open = false;

  /// Another note's head is not this one's (#157): the panel opens closed
  /// again.
  void reset() => open = false;

  /// The frontmatter fields panel, or null when the note has no readable
  /// block.
  Widget? fields() {
    if (!enabled()) return null;
    final head = frontmatterHeadOf(surface()?.buffer);
    if (head == null) return null;
    return ValueListenableBuilder(
      valueListenable: deadLinks,
      builder: (context, dead, _) => FrontmatterFields(
        note: head,
        deadLinks: dead,
        onSet: applyFieldEdit,
        onRemove: (key) => applyFieldEdit(key, null),
        open: open,
        onToggle: toggle,
      ),
    );
  }

  /// The panel as the head of a pane whose text sits in [column], or null
  /// when there is none ([fields]).
  ///
  /// The inset is the note's own: a box with an edge of its own does not run
  /// to the pane's edge when there is no column to align to.
  Widget? head(NoteColumn column) {
    if (!enabled()) return null;
    final sheet = this.sheet();
    final panel = sheet.above() ?? fields();
    if (panel == null) return null;
    final fault = sheet.fault();
    return NoteColumnPadding(
      column: column,
      minInset: NoteColumn.textInset,
      child: fault == null
          ? panel
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [fault, panel],
            ),
    );
  }

  /// Opens the closed fields panel, or closes the open one (#157).
  void toggle() {
    open = !open;
    onChanged();
  }

  /// Writes one frontmatter field through the editor's own door (#157).
  ///
  /// The named key's line only, so the rest of the block — its key order, its
  /// comments, its quoting — does not move; one `.md` file, one undo step,
  /// saved like any other edit. A null [value] removes the key. The read
  /// pane and the fields both follow from the surface's buffer, so there is no
  /// second source of truth to keep in step.
  void applyFieldEdit(String key, String? value) {
    final surface = this.surface();
    if (surface == null) return;
    final edit = frontmatterFieldEdit(surface.buffer, key, value);
    if (edit == null) return;
    // The caret is an offset into the old text: it moves by what the head
    // grew or shrank by, or stays where it is when it sits in the head
    // (clamped into the new one). And it is not followed — the edit is made
    // where the panel is, and the view jumping to a caret in the body would
    // take the panel off the screen.
    surface.replaceRange(
      0,
      edit.end,
      edit.text,
      caret: selectionAfterFieldEdit(surface.selection, edit),
      follow: false,
    );
    onEdited();
  }
}
