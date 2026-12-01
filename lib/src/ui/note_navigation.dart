import 'package:flutter/foundation.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/surface_controller.dart';

/// The open note's moves by heading and by line number (#1395) and its folds
/// (#1396): what the palette's Go to heading and Go to line, the keys for the
/// next and the previous heading, and Toggle fold, Fold all and Unfold all,
/// run.
///
/// Read off the outline the editor already holds and the note's buffer: no
/// scan of the note. The note view owns this and hands it the surface and the
/// source pane through callbacks read when a command runs.
final class NoteNavigation {
  /// The moves over the note on [surface].
  ///
  /// [outline] is the headings as the view last counted them, for a note
  /// whose source pane is not built; [showHeading] brings a heading into
  /// view; [focus] gives the editor the keyboard back.
  new({
    required this.surface,
    required this.sourceView,
    required this.outline,
    required this.showHeading,
    required this.canMove,
    required this.focus,
  });

  /// The note on the editor surface, or null before one is open.
  final MarkdownSurfaceController? Function() surface;

  /// The source pane's state, when it is built.
  final MarkdownSourceViewState? Function() sourceView;

  /// The headings the view last counted.
  final List<OutlineEntry> Function() outline;

  /// Takes the caret to the heading on a line, to the start of its text, and
  /// shows it in every pane.
  final void Function(int line) showHeading;

  /// Whether the note's text is on screen in an editor, where a caret moves.
  final bool Function() canMove;

  /// Gives the editor the focus back.
  final VoidCallback focus;

  /// The note's headings as the source pane has them now — read off the scan
  /// that follows every edit — or, with no source pane, as the view last
  /// counted them.
  List<OutlineEntry> get headings => sourceView()?.headings ?? outline();

  /// The caret's line and column, counted from 1, and the note's lines; null
  /// where there is no editor to move in.
  ({int line, int column, int lines})? get caretPlace {
    final surface = this.surface();
    if (surface == null || !canMove()) return null;
    final buffer = surface.buffer;
    final extent = surface.selection.extent.clamp(0, buffer.length);
    final line = buffer.lineOf(extent);
    return (
      line: line + 1,
      column: extent - buffer.offsetOfLine(line) + 1,
      lines: buffer.lineCount,
    );
  }

  /// Where [target] lands in the note: [clampedLineTarget].
  LineTarget clampLineTarget(LineTarget target) {
    final surface = this.surface();
    return surface == null ? target : clampedLineTarget(surface.buffer, target);
  }

  /// Goes to the heading on [line]: the caret at its text, the heading shown.
  void goToHeading(int line) {
    showHeading(line);
    focus();
  }

  /// Puts the caret on [target], clamped into the note, and shows it in the
  /// middle of the view.
  void goToLine(LineTarget target) {
    final surface = this.surface();
    if (surface == null || !canMove()) return;
    final buffer = surface.buffer;
    final offset = lineTargetOffset(buffer, target);
    surface.jumpToLine(buffer.lineOf(offset), offset: offset, centered: true);
    focus();
  }

  /// Folds or unfolds the note's ranges (#1396); the source pane is where
  /// they are drawn, and where there is none nothing happens.
  void runFold(FoldCommand command) {
    final view = sourceView();
    if (view == null || !canMove()) return;
    view.runFoldCommand(command);
    focus();
  }

  /// Goes to the next heading below the caret's line, or with a negative
  /// [direction] to the previous one above it; nothing when there is none.
  void stepHeading(int direction) {
    final surface = this.surface();
    if (surface == null || !canMove()) return;
    final buffer = surface.buffer;
    final line = buffer.lineOf(
      surface.selection.extent.clamp(0, buffer.length),
    );
    final entries = headings;
    final next = direction < 0
        ? headingBefore(entries, line)
        : headingAfter(entries, line);
    if (next != null) goToHeading(next.line);
  }
}
