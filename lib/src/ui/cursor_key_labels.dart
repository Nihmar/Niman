import 'package:niman/src/markdown/edit/cursor_keys.dart';
import 'package:niman/src/ui/strings.dart';

/// What [key] is called on the keyboard screen (#1404): a motion by its
/// name, the same motion extending the selection as *Select: …*.
String cursorKeyLabel(CursorKey key) {
  final plain = switch (key.plain) {
    CursorKey.wordLeft => AppStrings.cursorWordLeft,
    CursorKey.wordRight => AppStrings.cursorWordRight,
    CursorKey.rowStart => AppStrings.cursorRowStart,
    CursorKey.rowEnd => AppStrings.cursorRowEnd,
    CursorKey.lineStart => AppStrings.cursorLineStart,
    CursorKey.lineEnd => AppStrings.cursorLineEnd,
    CursorKey.noteStart => AppStrings.cursorNoteStart,
    CursorKey.noteEnd => AppStrings.cursorNoteEnd,
    CursorKey.paragraphUp => AppStrings.cursorParagraphUp,
    CursorKey.paragraphDown => AppStrings.cursorParagraphDown,
    CursorKey.pageUp => AppStrings.cursorPageUp,
    CursorKey.pageDown => AppStrings.cursorPageDown,
    CursorKey.deleteWordBefore => AppStrings.cursorDeleteWordBefore,
    CursorKey.deleteWordAfter => AppStrings.cursorDeleteWordAfter,
    CursorKey.deleteToLineStart => AppStrings.cursorDeleteToLineStart,
    CursorKey.deleteToLineEnd => AppStrings.cursorDeleteToLineEnd,
    CursorKey.undo => AppStrings.shortcutUndo,
    CursorKey.redo => AppStrings.shortcutRedo,
    _ => throw StateError('${key.name} is not a plain key'),
  };
  return key.extend ? AppStrings.cursorSelect(plain) : plain;
}
