/// What a note's owner may forbid the editor to change (#1535).
///
/// The buffer asks its guard before every edit it applies, whichever path the
/// edit came by: typing, an IME, a paste, a cut, an undo, a command, a
/// replacement. A note with no guard is as free as ever.
library;

import 'package:niman/src/markdown/source_edit.dart';

/// Decides which lines of a note may be edited.
abstract interface class EditGuard {
  /// Why an edit that changes the lines of [spans] — first and last line of
  /// each, in the note as it is now — may not be made; null when it may.
  String? refusal(Iterable<(int, int)> spans);

  /// Tells that an edit was refused for [reason].
  void refused(String reason);

  /// Tells that [edit] was applied: the guard follows the lines it moved.
  void applied(SourceEdit edit);
}
