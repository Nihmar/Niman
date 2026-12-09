import 'package:flutter/services.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/ui/note_session.dart';
import 'package:niman/src/ui/note_text_cache.dart';

/// The edits a note's kind makes to it (split out of `NoteViewParts`): its
/// `type` set or removed, and a kind GUI's rewrite of the whole text.
final class NoteKindEdits {
  /// The edits of the note [session] holds, whose text [text] reads; [save]
  /// writes it in the background.
  const new({required this.session, required this.text, required this.save});

  /// The note's session, whose surface takes the edit.
  final NoteSession session;

  /// The note's text as the surface has it.
  final NoteTextCache text;

  /// Saves the note in the background.
  final VoidCallback save;

  /// Sets the note's kind (the frontmatter `type`), or removes it.
  void setNoteKind(String? type) {
    // Once: a long note's text is joined for each ask (see [NoteTextCache]).
    final current = text.text;
    final next = type == null
        ? removeFrontmatterKey(current, 'type')
        : setFrontmatterKey(current, 'type', type);
    if (next == current) return;
    apply(next);
  }

  /// A kind GUI's byte-stable edit: the buffer takes the new text (the
  /// highlighter, stats and preview follow it as with any edit) and the
  /// note is saved immediately.
  void apply(String newText) {
    final surface = session.surface;
    if (surface != null && newText != text.text) {
      // The kind GUI stands in front of the surface, so there may be no view:
      // the controller edits the buffer itself, and it is that buffer the save
      // below writes.
      surface.applyEdit(
        newText,
        TextSelection.collapsed(
          offset: surface.selection.extent.clamp(0, newText.length),
        ),
      );
    }
    // An edit that changes the note's `type` (Make flashcards, #533) turns
    // the view to the kind it names, as a note opened with it would be.
    session.kindEdited(newText);
    save();
  }
}
