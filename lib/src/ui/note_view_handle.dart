import 'package:flutter/foundation.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/editor/task_items.dart';
import 'package:niman/src/editor/task_items_edit.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_issue.dart';
import 'package:niman/src/spellcheck/spell_language_row.dart';

/// Text a paste put in a note: where it starts, and the text as the note
/// stored it — its line endings the note's own.
typedef PastedText = ({int start, String text});

/// A note's spelling, as a review lists and fixes it (#712): a pass over
/// the note, the suggestions for a word, a word replaced and a word shown,
/// a word added to the library's dictionary, the words ignored, and what
/// tells of an edit.
///
/// `apply` and `reveal` answer whether they acted: false when the note no
/// longer holds the issue's word where the pass found it (#908), and then
/// they have touched nothing.
typedef SpellReview = ({
  SpellScan Function() start,
  List<String> Function(String word) suggest,
  bool Function(SpellIssue issue, String replacement) apply,
  bool Function(SpellIssue issue) reveal,
  Future<void> Function(String word) addWord,
  Set<String> ignored,
  Listenable edited,
  bool available,
  SpellLanguageChoice? language,
});

/// What of an open note the panels beside it read and drive (#175): the
/// right dock on a wide window, the ⋮ menu's sheets on a phone.
///
/// A note's view implements it; the shell reaches the one it needs
/// through the view's key.
abstract interface class NoteViewHandle {
  /// The note's headings, as the editor last counted them: it changes as
  /// the note is edited, a moment after the typing stops.
  ValueListenable<List<OutlineEntry>> get outline;

  /// The note's text as it is in the editor now, saved or not.
  ///
  /// The note joined into one string: O(the note) to make, and a copy of
  /// it. A panel that follows the note as it is edited asks for what it
  /// shows instead ([currentTags]).
  String get currentText;

  /// The note's tags as it is in the editor now: the frontmatter's, then
  /// its inline `#tags` as the index reads them — read off the editor's
  /// lines, without joining the note (#1197).
  Future<List<String>> currentTags();

  /// The text selected in the editor now, or an empty string when nothing is
  /// selected or the note takes no text there ([canInsert]): what New task
  /// (#1152) makes the description of the task.
  String get selectedText;

  /// The checkbox items under the selection (the caret's own when nothing is
  /// selected), each with whether Move to tasks can move it (#1152). Empty
  /// when the note takes no text there ([canInsert]).
  List<TaskItem> get taskItems;

  /// Takes [items] out of the note as one undoable edit, saved like any other,
  /// and answers what was taken, to put back; null when the note no longer
  /// holds them where they were.
  TakenTaskItems? takeOutTaskItems(List<TaskItem> items);

  /// Puts [taken] back where the lines stood, or at the nearest place there
  /// is: Undo of a move to tasks. False when the note is gone or takes no
  /// text, and nothing was put back.
  bool putBackTaskItems(TakenTaskItems taken);

  /// Reads the note aloud (#1476): from the caret in the editor, from the top
  /// of the read view in the preview.
  Future<void> readAloud();

  /// Takes the caret to the heading on source [line] and shows it.
  void jumpToHeading(int line);

  /// The note's headings as the editor has them now, which the outline's
  /// [outline] reaches a moment after the typing stops (#1395).
  List<OutlineEntry> get headings;

  /// Takes the caret to the start of the text of the heading on source
  /// [line], past its `#`s, and shows it, unfolding what hides it (#1395).
  void goToHeading(int line);

  /// Goes to the next heading below the caret's line, or with a negative
  /// [direction] the previous one above it; nothing where there is none, or
  /// where the note is not open in an editor (#1395).
  void stepHeading(int direction);

  /// The caret's line and column, counted from 1, and how many lines the note
  /// has; null where the note is not open in an editor (#1395).
  ({int line, int column, int lines})? get caretPlace;

  /// Where [target] lands: its line and column clamped into the note, the
  /// column kept absent when it was (#1395).
  LineTarget clampLineTarget(LineTarget target);

  /// Puts the caret on [target], clamped into the note, and shows it in the
  /// middle of the view; nothing where the note is not open in an editor
  /// (#1395).
  void goToLine(LineTarget target);

  /// Whether the note takes Markdown where its caret is: a Markdown note
  /// whose text is on screen, not a kind's own view of it.
  bool get canInsert;

  /// Rewrites the note's frontmatter `type` — the kind its body is built
  /// from — as one undoable edit, saved at once. Null removes the key and
  /// leaves a plain note. The note's ⋮ menu is the caller: a list turns
  /// into a shopping list and back (#309).
  void setNoteKind(String? type);

  /// Replaces the note's whole text with [newText] as one undoable edit,
  /// saved at once: what a kind's own view does to its note, and the ⋮
  /// menu does for it (a deck's question and answer columns, #533).
  void applyKindEdit(String newText);

  /// Puts [markdown] at the caret, one undo step: on the caret's line when
  /// it is one line, on lines of its own when it is more (#265).
  void insertAtCaret(String markdown);

  /// Selects one step more of the note at the caret or the selection: the
  /// word, the construct, the sentence, the line, the block, up to the note
  /// (#1398). Nothing happens where the note's text is not on screen.
  void expandSelection();

  /// Opens or closes the format panel (#1413): the desktop's popover, or the
  /// phone's panel in the keyboard's place. Nothing where the toolbar that
  /// holds its button is not on screen.
  void toggleFormatPanel();

  /// Takes back the last [expandSelection].
  void shrinkSelection();

  /// Puts two columns at the caret, on lines of their own, one undo step,
  /// the first column's text selected (#729).
  void insertColumns();

  /// Opens the Diagram picker and drops the kind chosen at the caret, one
  /// undo step, its first label selected (#1415).
  void insertDiagram();

  /// Whether the caret is in a pie chart, a flowchart or a sequence diagram
  /// the builder can reopen (#1415).
  bool get caretInDiagram;

  /// Reopens the diagram the caret is in, in its builder (#1415).
  void editDiagram();

  /// Puts an Eisenhower matrix at the caret, on lines of its own, one undo
  /// step, the caret in its first quadrant (#1139).
  void insertEisenhower();

  /// Runs a line command (move, copy, delete, open or select lines) on the
  /// lines the editor's selection touches, one undo step; nothing where the
  /// source editor is not on screen (#1391).
  void runLineCommand(LineCommand command);

  /// Folds or unfolds the note's ranges — the one at the caret, or all of
  /// them; nothing where the source editor is not on screen, or the note is
  /// too long or has no line numbers to fold on (#1396).
  void runFoldCommand(FoldCommand command);

  /// Puts [text] in place of the selection, as a paste does, one undo
  /// step; what the note stored, and where, or null when the note takes
  /// no text there ([canInsert]).
  PastedText? pasteText(String text);

  /// Copies the files at [paths] into the library's attachments folder (a
  /// file already in the library stays where it is) and links them at the
  /// caret, one undo step (#1249, #1250). True when there were files to
  /// attach; false when the note takes none — no library, no text there
  /// ([canInsert]) — or [paths] names no file.
  Future<bool> attachFiles(List<String> paths);

  /// Puts [text] in place of what [pasted] put in, while the note still
  /// says it there: Paste as Markdown's Undo, which leaves the plain text
  /// (#531). Does nothing once that part of the note has changed.
  void replacePasted(PastedText pasted, String text);

  /// Replaces the list at the caret with a `mindmap` fence, one undo step
  /// (#530). Does nothing when the caret is not in a list.
  void convertListToMindMap();

  /// Opens the find bar over the note, as Ctrl+F does with the editor
  /// focused; [replace] opens the replace row too. The screen that shows
  /// the note asks when the key was pressed with the focus anywhere else —
  /// a file open on its own takes no focus into the editor by itself.
  /// Nothing happens in preview-only mode, where the editor and its bar are
  /// not on screen.
  void openFind({bool replace = false});

  /// Puts the keyboard in the note: the editor's caret, or the read pane's
  /// keys in the preview. A note still loading takes it as it appears. The
  /// deck asks it of the note that comes on stage when the keyboard was in
  /// the one that left (#1074).
  void takeFocus();

  /// Back, asked of the note first: it closes what it holds over the note —
  /// the format panel (#1413) — and answers whether there was one, in which
  /// case Back has been taken and nothing else should leave.
  bool handleBack();

  /// The path of the note on screen, as the shell gave it.
  String get notePath;

  /// The note's slash-separated path in the open library — what a link to
  /// it is made from — or null for a note opened from outside one.
  String? get notePathInLibrary;

  /// The note's spelling review, for the dock's pane (#712); null where
  /// the note has no spell check.
  SpellReview? get spellReview;

  /// The absolute path a picture's [target] names in this note, or null.
  Future<String?> resolveEmbed(String target);
}
