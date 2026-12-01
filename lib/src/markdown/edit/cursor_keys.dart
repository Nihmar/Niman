/// The keys that move the caret, select and delete in the source surface
/// (#1404) — the ones Settings → Keyboard shortcuts lets the user change.
///
/// What stays fixed is not here: plain arrows, `Shift`+arrows, Backspace,
/// Delete, Enter, Tab and the clipboard keys ([sourceFixedKeys]).
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';

/// One rebindable key of the surface: a motion, the same motion extending
/// the selection, a deletion, undo or redo.
enum CursorKey {
  /// A word to the left.
  wordLeft('word-left', motion: CaretMotion.wordLeft),

  /// Select a word to the left.
  wordLeftSelect(
    'word-left-select',
    motion: CaretMotion.wordLeft,
    extend: true,
  ),

  /// A word to the right.
  wordRight('word-right', motion: CaretMotion.wordRight),

  /// Select a word to the right.
  wordRightSelect(
    'word-right-select',
    motion: CaretMotion.wordRight,
    extend: true,
  ),

  /// The start of the row, and then of the line.
  rowStart('row-start', motion: CaretMotion.rowTextStart),

  /// Select to the start of the row.
  rowStartSelect(
    'row-start-select',
    motion: CaretMotion.rowTextStart,
    extend: true,
  ),

  /// The end of the row, and then of the line.
  rowEnd('row-end', motion: CaretMotion.rowEnd),

  /// Select to the end of the row.
  rowEndSelect('row-end-select', motion: CaretMotion.rowEnd, extend: true),

  /// The start of the source line (the Mac's `⌥↑`).
  lineStart('line-start', motion: CaretMotion.lineStart),

  /// Select to the start of the source line.
  lineStartSelect(
    'line-start-select',
    motion: CaretMotion.lineStart,
    extend: true,
  ),

  /// The end of the source line (the Mac's `⌥↓`).
  lineEnd('line-end', motion: CaretMotion.lineEnd),

  /// Select to the end of the source line.
  lineEndSelect('line-end-select', motion: CaretMotion.lineEnd, extend: true),

  /// The start of the note.
  noteStart('note-start', motion: CaretMotion.documentStart),

  /// Select to the start of the note.
  noteStartSelect(
    'note-start-select',
    motion: CaretMotion.documentStart,
    extend: true,
  ),

  /// The end of the note.
  noteEnd('note-end', motion: CaretMotion.documentEnd),

  /// Select to the end of the note.
  noteEndSelect(
    'note-end-select',
    motion: CaretMotion.documentEnd,
    extend: true,
  ),

  /// The start of the paragraph, or of the one before.
  paragraphUp('paragraph-up', motion: CaretMotion.paragraphBefore),

  /// Select to the start of the paragraph.
  paragraphUpSelect(
    'paragraph-up-select',
    motion: CaretMotion.paragraphBefore,
    extend: true,
  ),

  /// The start of the next paragraph.
  paragraphDown('paragraph-down', motion: CaretMotion.paragraphAfter),

  /// Select to the start of the next paragraph.
  paragraphDownSelect(
    'paragraph-down-select',
    motion: CaretMotion.paragraphAfter,
    extend: true,
  ),

  /// A page up.
  pageUp('page-up'),

  /// Select a page up.
  pageUpSelect('page-up-select', extend: true),

  /// A page down.
  pageDown('page-down'),

  /// Select a page down.
  pageDownSelect('page-down-select', extend: true),

  /// Delete the word before the caret.
  deleteWordBefore('delete-word-before'),

  /// Delete the word after the caret.
  deleteWordAfter('delete-word-after'),

  /// Delete to the start of the line (the Mac's `⌘⌫`).
  deleteToLineStart('delete-to-line-start'),

  /// Delete to the end of the line (the Mac's `⌘⌦`).
  deleteToLineEnd('delete-to-line-end'),

  /// Undo the last edit.
  undo('undo'),

  /// Redo the last undone edit.
  redo('redo');

  new(this.id, {this.motion, this.extend = false});

  /// What the stored form calls it: stable, whatever the name becomes.
  final String id;

  /// The motion of a key that only moves the caret; null for a page, a
  /// deletion, undo and redo.
  final CaretMotion? motion;

  /// Whether the key extends the selection: the same key as its plain
  /// twin, with `Shift`.
  final bool extend;

  /// The key without selecting: itself unless it [extend]s.
  CursorKey get plain => switch (this) {
    wordLeftSelect => wordLeft,
    wordRightSelect => wordRight,
    rowStartSelect => rowStart,
    rowEndSelect => rowEnd,
    lineStartSelect => lineStart,
    lineEndSelect => lineEnd,
    noteStartSelect => noteStart,
    noteEndSelect => noteEnd,
    paragraphUpSelect => paragraphUp,
    paragraphDownSelect => paragraphDown,
    pageUpSelect => pageUp,
    pageDownSelect => pageDown,
    _ => this,
  };
}

/// The keys each [CursorKey] answers to: the shipped ones, or the one
/// the user chose.
typedef CursorBindings = Map<CursorKey, List<SingleActivator>>;

/// The keys [key] ships with: the first is the one the keyboard screen
/// shows, the rest answer too while the key is not changed — the way a
/// Mac keeps `Home` and a Windows keyboard `Ctrl+Y`. None for a motion
/// the platform does not have (the line's ends on Windows and Linux).
List<SingleActivator> cursorKeyDefaults(CursorKey key, {required bool apple}) {
  if (key.extend) {
    return [
      for (final keys in cursorKeyDefaults(key.plain, apple: apple))
        SingleActivator(
          keys.trigger,
          control: keys.control,
          alt: keys.alt,
          meta: keys.meta,
          shift: true,
        ),
    ];
  }
  return (apple ? _appleKeys : _controlKeys)[key] ?? const [];
}

/// Every [CursorKey] on its shipped keys.
CursorBindings cursorDefaultBindings({required bool apple}) => {
  for (final key in CursorKey.values) key: cursorKeyDefaults(key, apple: apple),
};

/// Windows and Linux: `Ctrl` for a word, a paragraph and the note's ends;
/// `Home` and `End` for the row's.
const Map<CursorKey, List<SingleActivator>> _controlKeys = {
  CursorKey.wordLeft: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, control: true),
  ],
  CursorKey.wordRight: [
    SingleActivator(LogicalKeyboardKey.arrowRight, control: true),
  ],
  CursorKey.rowStart: [SingleActivator(LogicalKeyboardKey.home)],
  CursorKey.rowEnd: [SingleActivator(LogicalKeyboardKey.end)],
  CursorKey.noteStart: [
    SingleActivator(LogicalKeyboardKey.home, control: true),
  ],
  CursorKey.noteEnd: [SingleActivator(LogicalKeyboardKey.end, control: true)],
  CursorKey.paragraphUp: [
    SingleActivator(LogicalKeyboardKey.arrowUp, control: true),
  ],
  CursorKey.paragraphDown: [
    SingleActivator(LogicalKeyboardKey.arrowDown, control: true),
  ],
  CursorKey.pageUp: [SingleActivator(LogicalKeyboardKey.pageUp)],
  CursorKey.pageDown: [SingleActivator(LogicalKeyboardKey.pageDown)],
  CursorKey.deleteWordBefore: [
    SingleActivator(LogicalKeyboardKey.backspace, control: true),
    SingleActivator(LogicalKeyboardKey.backspace, alt: true),
  ],
  CursorKey.deleteWordAfter: [
    SingleActivator(LogicalKeyboardKey.delete, control: true),
    SingleActivator(LogicalKeyboardKey.delete, alt: true),
  ],
  CursorKey.undo: [
    SingleActivator(LogicalKeyboardKey.keyZ, control: true),
    SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
  ],
  CursorKey.redo: [
    SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true),
    SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true),
    SingleActivator(LogicalKeyboardKey.keyY, control: true),
  ],
};

/// macOS and iOS: `⌥` for a word and the source line's ends, `⌘` for the
/// row's ends and the note's, `⌘⌫` and `⌘⌦` to delete to the line's.
const Map<CursorKey, List<SingleActivator>> _appleKeys = {
  CursorKey.wordLeft: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true),
  ],
  CursorKey.wordRight: [
    SingleActivator(LogicalKeyboardKey.arrowRight, alt: true),
  ],
  CursorKey.rowStart: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, meta: true),
    SingleActivator(LogicalKeyboardKey.home),
  ],
  CursorKey.rowEnd: [
    SingleActivator(LogicalKeyboardKey.arrowRight, meta: true),
    SingleActivator(LogicalKeyboardKey.end),
  ],
  CursorKey.lineStart: [SingleActivator(LogicalKeyboardKey.arrowUp, alt: true)],
  CursorKey.lineEnd: [SingleActivator(LogicalKeyboardKey.arrowDown, alt: true)],
  CursorKey.noteStart: [
    SingleActivator(LogicalKeyboardKey.arrowUp, meta: true),
  ],
  CursorKey.noteEnd: [
    SingleActivator(LogicalKeyboardKey.arrowDown, meta: true),
  ],
  CursorKey.pageUp: [SingleActivator(LogicalKeyboardKey.pageUp)],
  CursorKey.pageDown: [SingleActivator(LogicalKeyboardKey.pageDown)],
  CursorKey.deleteWordBefore: [
    SingleActivator(LogicalKeyboardKey.backspace, alt: true),
  ],
  CursorKey.deleteWordAfter: [
    SingleActivator(LogicalKeyboardKey.delete, alt: true),
  ],
  CursorKey.deleteToLineStart: [
    SingleActivator(LogicalKeyboardKey.backspace, meta: true),
  ],
  CursorKey.deleteToLineEnd: [
    SingleActivator(LogicalKeyboardKey.delete, meta: true),
  ],
  CursorKey.undo: [
    SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
    SingleActivator(LogicalKeyboardKey.keyZ, control: true),
  ],
  CursorKey.redo: [
    SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true),
    SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true),
    SingleActivator(LogicalKeyboardKey.keyY, control: true),
  ],
};

/// The keys the surface answers that cannot be changed: the plain arrows
/// and `Shift`+arrows, Backspace and Delete (plain, and `Shift`+Backspace),
/// Tab and the clipboard keys. Enter is not here: the platform sends the
/// line break as text.
const List<SingleActivator> sourceFixedKeys = [
  SingleActivator(LogicalKeyboardKey.arrowUp),
  SingleActivator(LogicalKeyboardKey.arrowDown),
  SingleActivator(LogicalKeyboardKey.arrowUp, shift: true),
  SingleActivator(LogicalKeyboardKey.arrowDown, shift: true),
  SingleActivator(LogicalKeyboardKey.arrowLeft),
  SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true),
  SingleActivator(LogicalKeyboardKey.arrowRight),
  SingleActivator(LogicalKeyboardKey.arrowRight, shift: true),
  SingleActivator(LogicalKeyboardKey.tab),
  SingleActivator(LogicalKeyboardKey.tab, shift: true),
  SingleActivator(LogicalKeyboardKey.keyC, control: true),
  SingleActivator(LogicalKeyboardKey.keyC, meta: true),
  SingleActivator(LogicalKeyboardKey.keyX, control: true),
  SingleActivator(LogicalKeyboardKey.keyX, meta: true),
  SingleActivator(LogicalKeyboardKey.keyV, control: true),
  SingleActivator(LogicalKeyboardKey.keyV, meta: true),
  SingleActivator(LogicalKeyboardKey.keyA, control: true),
  SingleActivator(LogicalKeyboardKey.keyA, meta: true),
  SingleActivator(LogicalKeyboardKey.backspace),
  SingleActivator(LogicalKeyboardKey.backspace, shift: true),
  SingleActivator(LogicalKeyboardKey.delete),
];
