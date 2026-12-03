import 'package:niman/src/editor/touched_lines.dart';
import 'package:niman/src/markdown/edit/case_edit.dart';
import 'package:niman/src/markdown/edit/comment_edit.dart';
import 'package:niman/src/markdown/edit/join_edit.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/edit/line_delete_edit.dart';
import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/line_insert_edit.dart';
import 'package:niman/src/markdown/edit/line_move_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/edit/sort_edit.dart';
import 'package:niman/src/markdown/render/source_folds.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Replaces `[start, end)` of the note with a text, as one undoable edit, the
/// caret at the one given; with [verbatim] the text's line endings are kept.
typedef LineReplace = void Function(
  int start,
  int end,
  String text, {
  SelectionModel? caret,
  bool verbatim,
});

/// The line commands (#1391) over the source view's note: it asks the pure
/// edits (`line_*_edit.dart`) what to do to the lines the selection touches,
/// makes it as one edit, and keeps the folds of the lines that moved.
///
/// The view owns it and calls it from its commands.
final class SourceLineCommands {
  /// The commands over the view's [_buffer], [_selection] and [_folds].
  new({
    required this._buffer,
    required this._selection,
    required this._folds,
    required this._indentWidth,
    required this._isPlainLine,
    required this._tableExit,
    required this._formatTable,
    required this._select,
    required this._bracketTarget,
    required this._replace,
    required this._restoreFolds,
  });

  /// The note the view draws.
  final SourceBuffer Function() _buffer;

  /// The caret and what it has selected.
  final SelectionModel Function() _selection;

  /// The folded sections.
  final SourceFolds Function() _folds;

  /// How many spaces Tab indents by.
  final int Function() _indentWidth;

  /// Whether a line is ordinary Markdown, not code, maths or the frontmatter.
  final bool Function(int line) _isPlainLine;

  /// Out of a table `live` draws, when the caret is in one: what Ctrl+Enter
  /// does there, which a line opened below would break. Whether it was in one.
  final bool Function() _tableExit;

  /// Format table, on the table the caret is in, whatever the editor draws:
  /// whether it was in one.
  final bool Function() _formatTable;

  /// Makes a selection the view's, scrolled into view.
  final void Function(SelectionModel next) _select;

  /// Where the caret goes to reach the bracket's partner, or null.
  final int? Function() _bracketTarget;

  /// The view's one way to edit the note.
  final LineReplace _replace;

  /// Folds the sections again: each heading's line and where its section
  /// ends.
  final void Function(List<(int, int)> folds) _restoreFolds;

  /// Runs [command] on the lines the selection touches.
  void run(LineCommand command) {
    final buffer = _buffer();
    final selection = _selection().clampTo(buffer.length);
    final folded = _folds().foldedRangeAt;
    switch (command) {
      case LineCommand.moveUp:
        _apply(moveLinesEdit(buffer, selection, up: true, folded: folded));
      case LineCommand.moveDown:
        _apply(moveLinesEdit(buffer, selection, up: false, folded: folded));
      case LineCommand.duplicateUp:
        _apply(duplicateLinesEdit(buffer, selection, up: true, folded: folded));
      case LineCommand.duplicateDown:
        _apply(
          duplicateLinesEdit(buffer, selection, up: false, folded: folded),
        );
      case LineCommand.delete:
        _apply(deleteLinesEdit(buffer, selection, folded: folded));
      case LineCommand.insertBelow:
        _insert(buffer, selection, below: true);
      case LineCommand.insertAbove:
        _insert(buffer, selection, below: false);
      case LineCommand.select:
        final next = selectLineSelection(buffer, selection);
        if (next != null) _select(next);
      case LineCommand.goToMatchingBracket:
        final target = _bracketTarget();
        if (target != null) _select(selection.collapsedTo(target));
      case LineCommand.formatTable:
        _formatTable();
      case LineCommand.toggleComment:
        _apply(toggleCommentEdit(buffer, selection));
      case LineCommand.join:
        _apply(joinLinesEdit(buffer, selection));
      case LineCommand.upperCase:
        _apply(caseEdit(buffer, selection, CaseChange.upper));
      case LineCommand.lowerCase:
        _apply(caseEdit(buffer, selection, CaseChange.lower));
      case LineCommand.titleCase:
        _apply(caseEdit(buffer, selection, CaseChange.title));
      case LineCommand.sortAscending:
        _apply(sortLinesEdit(buffer, selection, descending: false));
      case LineCommand.sortDescending:
        _apply(sortLinesEdit(buffer, selection, descending: true));
    }
  }

  void _insert(
    SourceBuffer buffer,
    SelectionModel selection, {
    required bool below,
  }) {
    // In a table, the key that opens a line leaves the table instead.
    if (_tableExit()) return;
    final touched = touchedBufferLines(buffer, selection);
    _apply(
      insertLineEdit(
        buffer,
        selection,
        below: below,
        indentWidth: _indentWidth(),
        plain: _isPlainLine(below ? touched.last : touched.first),
        folded: _folds().foldedRangeAt,
      ),
    );
  }

  /// Makes [edit], and folds again what it unfolded.
  void _apply(LineEdit? edit) {
    if (edit == null) return;
    final folds = _folds();
    final restored = <(int, int)>[
      for (final (:from, :count, :to) in edit.carried)
        for (final (anchor, end) in folds.foldedWithin(from, from + count))
          if (end <= from + count) (anchor - from + to, end - from + to),
    ];
    _replace(
      edit.start,
      edit.end,
      edit.text,
      caret: edit.selection,
      verbatim: edit.verbatim,
    );
    if (restored.isNotEmpty) _restoreFolds(restored);
  }
}
