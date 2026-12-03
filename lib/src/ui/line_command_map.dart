import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/edit/line_command.dart';
import 'package:niman/src/markdown/render/fold_command.dart';
import 'package:niman/src/ui/app_shortcuts.dart';

/// The [AppCommand]s that run a [LineCommand] on the note on screen (#1391),
/// each with the one it runs.
///
/// Their keys are the editor's: a text field elsewhere on screen keeps them
/// (see `ShellCommands.keyHandlers`), and the Mac's menu bar, whose keys
/// reach it before the note does, leaves them to the note.
const Map<AppCommand, LineCommand> lineCommandOf = {
  AppCommand.moveLineUp: LineCommand.moveUp,
  AppCommand.moveLineDown: LineCommand.moveDown,
  AppCommand.duplicateLineUp: LineCommand.duplicateUp,
  AppCommand.duplicateLineDown: LineCommand.duplicateDown,
  AppCommand.deleteLine: LineCommand.delete,
  AppCommand.insertLineBelow: LineCommand.insertBelow,
  AppCommand.insertLineAbove: LineCommand.insertAbove,
  AppCommand.selectLine: LineCommand.select,
  AppCommand.goToMatchingBracket: LineCommand.goToMatchingBracket,
  AppCommand.formatTable: LineCommand.formatTable,
  AppCommand.toggleComment: LineCommand.toggleComment,
  AppCommand.joinLines: LineCommand.join,
  AppCommand.changeToUpperCase: LineCommand.upperCase,
  AppCommand.changeToLowerCase: LineCommand.lowerCase,
  AppCommand.changeToTitleCase: LineCommand.titleCase,
  AppCommand.sortLinesAscending: LineCommand.sortAscending,
  AppCommand.sortLinesDescending: LineCommand.sortDescending,
};

/// The [AppCommand]s that fold the note on screen (#1396), each with the one
/// it runs.
const Map<AppCommand, FoldCommand> foldCommandOf = {
  AppCommand.toggleFold: FoldCommand.toggle,
  AppCommand.foldAll: FoldCommand.foldAll,
  AppCommand.unfoldAll: FoldCommand.unfoldAll,
};

/// The [AppCommand]s whose keys are the note's: the line commands, the ones
/// that move through the note by heading and by line number (#1395), and the
/// folding ones (#1396).
///
/// A text field elsewhere keeps their keys (see `ShellCommands.keyHandlers`),
/// and the Mac's menu bar leaves them to the note.
final Set<AppCommand> noteKeyedCommands = {
  ...lineCommandOf.keys,
  ...foldCommandOf.keys,
  AppCommand.formatPanel,
  AppCommand.goToHeading,
  AppCommand.goToLine,
  AppCommand.nextHeading,
  AppCommand.previousHeading,
};

/// Whether a text field has the keyboard: the note's editor is no text field
/// in this sense (it paints its own text), a search box, a rename field or the
/// find bar is.
bool textFieldHasFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<EditableText>() !=
    null;
