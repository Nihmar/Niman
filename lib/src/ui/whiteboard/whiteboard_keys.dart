/// The whiteboard's keys (#1610): what each one asks for while the surface has
/// the keyboard. While a text is written in a card the keys are the text's.
library;

import 'package:flutter/services.dart';

/// What a key asks of the surface.
enum WhiteboardKeyCommand {
  /// Take back the last edit.
  undo,

  /// Repeat the edit taken back.
  redo,

  /// Copy the selected cards.
  copy,

  /// Copy the selected cards and remove them.
  cut,

  /// Put in what the clipboard holds.
  paste,

  /// Select every card.
  selectAll,

  /// Remove what is selected.
  delete,

  /// Leave one thing: what is being dragged, the arrow being drawn, else the
  /// selection.
  leave,

  /// Go to the next card.
  next,

  /// Go to the previous card.
  previous,

  /// Keep the current card selected while going to others.
  keep,

  /// Open or edit what is selected; join the card an arrow was offered.
  activate,

  /// Open the commands of what is selected.
  menu,

  /// Go to the bars.
  bars,

  /// Offer everything that can be added.
  add,

  /// Add a text card.
  addText,

  /// Add a note or a file of the library.
  addFile,

  /// Add a web page.
  addWebPage,

  /// Put the selected cards in a group, or add an empty one.
  addGroup,

  /// Draw an arrow from the selected card.
  connect,

  /// Zoom in.
  zoomIn,

  /// Zoom out.
  zoomOut,

  /// Go back to one to one.
  zoomReset,

  /// Show everything.
  fit,

  /// Move the selected cards, or the surface.
  move,
}

/// What [event] asks for with the modifiers held, or null for nothing of the
/// whiteboard's: the key goes on to the app.
WhiteboardKeyCommand? whiteboardKeyCommand(
  KeyEvent event, {
  required bool control,
  required bool shift,
  required bool alt,
}) {
  if (event is KeyUpEvent) return null;
  final key = event.logicalKey;
  if (control) {
    if (alt) return null;
    return switch (key) {
      LogicalKeyboardKey.keyZ when shift => WhiteboardKeyCommand.redo,
      LogicalKeyboardKey.keyZ => WhiteboardKeyCommand.undo,
      LogicalKeyboardKey.equal ||
      LogicalKeyboardKey.add ||
      LogicalKeyboardKey.numpadAdd => WhiteboardKeyCommand.zoomIn,
      _ when shift => null,
      LogicalKeyboardKey.keyY => WhiteboardKeyCommand.redo,
      LogicalKeyboardKey.keyC => WhiteboardKeyCommand.copy,
      LogicalKeyboardKey.keyX => WhiteboardKeyCommand.cut,
      LogicalKeyboardKey.keyV => WhiteboardKeyCommand.paste,
      LogicalKeyboardKey.keyA => WhiteboardKeyCommand.selectAll,
      LogicalKeyboardKey.minus ||
      LogicalKeyboardKey.numpadSubtract => WhiteboardKeyCommand.zoomOut,
      LogicalKeyboardKey.digit0 ||
      LogicalKeyboardKey.numpad0 => WhiteboardKeyCommand.zoomReset,
      _ => null,
    };
  }
  if (alt) return null;
  if (whiteboardArrowKey(key) != null) return WhiteboardKeyCommand.move;
  return switch (key) {
    LogicalKeyboardKey.tab when shift => WhiteboardKeyCommand.previous,
    LogicalKeyboardKey.tab => WhiteboardKeyCommand.next,
    LogicalKeyboardKey.f10 when shift => WhiteboardKeyCommand.menu,
    LogicalKeyboardKey.contextMenu => WhiteboardKeyCommand.menu,
    _ when shift => null,
    LogicalKeyboardKey.delete ||
    LogicalKeyboardKey.backspace => WhiteboardKeyCommand.delete,
    LogicalKeyboardKey.escape => WhiteboardKeyCommand.leave,
    LogicalKeyboardKey.space => WhiteboardKeyCommand.keep,
    LogicalKeyboardKey.enter ||
    LogicalKeyboardKey.numpadEnter => WhiteboardKeyCommand.activate,
    LogicalKeyboardKey.f6 => WhiteboardKeyCommand.bars,
    LogicalKeyboardKey.insert ||
    LogicalKeyboardKey.keyA => WhiteboardKeyCommand.add,
    LogicalKeyboardKey.keyT => WhiteboardKeyCommand.addText,
    LogicalKeyboardKey.keyN => WhiteboardKeyCommand.addFile,
    LogicalKeyboardKey.keyW => WhiteboardKeyCommand.addWebPage,
    LogicalKeyboardKey.keyG => WhiteboardKeyCommand.addGroup,
    LogicalKeyboardKey.keyC => WhiteboardKeyCommand.connect,
    LogicalKeyboardKey.home => WhiteboardKeyCommand.fit,
    _ => null,
  };
}

/// The direction an arrow [key] points, or null for another key.
Offset? whiteboardArrowKey(LogicalKeyboardKey key) => switch (key) {
  LogicalKeyboardKey.arrowLeft => const Offset(-1, 0),
  LogicalKeyboardKey.arrowRight => const Offset(1, 0),
  LogicalKeyboardKey.arrowUp => const Offset(0, -1),
  LogicalKeyboardKey.arrowDown => const Offset(0, 1),
  _ => null,
};
