import 'package:flutter/material.dart';
import 'package:niman/src/library/note_gone.dart';
import 'package:niman/src/ui/note_save_pipeline.dart';
import 'package:niman/src/ui/strings.dart';

/// Says [text] under the note, in place of what was being said.
void sayInNote(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Says the first [failure] of a run of saves, once; the status row keeps
/// saying it, and offers the retry (#1054). A note gone from disk is not a
/// disk that would not take its text: the text is kept and the way back is
/// said (#1321).
void saySaveFailure(BuildContext context, SaveFailure? failure) {
  if (failure == null || failure.attempts != 1) return;
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: Text(
        failure.error is NoteGoneException
            ? AppStrings.noteGoneSnack
            : AppStrings.noteSaveFailedSnack,
      ),
    ),
  );
}
