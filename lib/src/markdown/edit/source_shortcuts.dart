import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/edit/caret_motion.dart';
import 'package:niman/src/markdown/edit/cursor_keys.dart';

/// What the source view's own keys do: the logical motions, the table's
/// Tab and Down, the clipboard, deleting and undo — the actions
/// [sourceShortcuts] binds.
final class SourceKeyActions {
  /// The view's own actions, one per kind of key.
  const new({
    required this.moveVertically,
    required this.moveBy,
    required this.downOutOfTable,
    required this.page,
    required this.tab,
    required this.copy,
    required this.cut,
    required this.paste,
    required this.selectAll,
    required this.deleteBackward,
    required this.deleteForward,
    required this.deleteTo,
    required this.undo,
    required this.redo,
  });

  /// Moves the caret a number of visual rows up (negative) or down.
  final void Function(int rows, {bool extend}) moveVertically;

  /// Moves the caret by a logical motion.
  final void Function(CaretMotion motion, {bool extend}) moveBy;

  /// Down from a table's last row in `live`; whether it was that.
  final bool Function() downOutOfTable;

  /// Moves the caret a page up (negative) or down.
  final void Function(int direction, {bool extend}) page;

  /// Tab: the next cell of a table in `live`, an indent elsewhere.
  final void Function({required bool forward}) tab;

  /// Copies the selection.
  final VoidCallback copy;

  /// Cuts the selection.
  final VoidCallback cut;

  /// Pastes at the caret.
  final VoidCallback paste;

  /// Selects the whole note.
  final VoidCallback selectAll;

  /// Deletes before the caret: a character, or a word.
  final void Function({bool word}) deleteBackward;

  /// Deletes after the caret: a character, or a word.
  final void Function({bool word}) deleteForward;

  /// Deletes from the caret to where a motion goes: the line's start or end,
  /// the Mac's `⌘⌫` and `⌘⌦`.
  final void Function(CaretMotion motion) deleteTo;

  /// Undoes the last edit.
  final VoidCallback undo;

  /// Redoes the last undone edit.
  final VoidCallback redo;
}

/// The keys the surface answers itself, for [platform] — the one the app runs
/// on unless a test says otherwise.
///
/// The *logical* motions and undo/redo, which are this surface's own
/// business. What the shell binds — the remappable command table, the
/// toolbar, find — is dispatched to it by the shell, not captured here, so a
/// user's rebinding wins.
///
/// The word, line and note motions are the platform's own chords: `Ctrl` on
/// Windows and Linux, `⌥` for a word and `⌘` for a line and the note on a Mac
/// and an iPad's keyboard, where `Ctrl+←` is Mission Control and a text field
/// that answers only `Ctrl` does nothing for the chords every Mac user has
/// (#1351).
///
/// [keys] are the keys the motions, deletions, undo and redo answer to —
/// the user's, from Settings → Keyboard shortcuts (#1404) — and the shipped
/// ones of [platform] when null. The keys of [sourceFixedKeys] stay as they
/// are.
Map<ShortcutActivator, VoidCallback> sourceShortcuts(
  SourceKeyActions actions, {
  TargetPlatform? platform,
  CursorBindings? keys,
}) {
  final apple = switch (platform ?? defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => true,
    _ => false,
  };
  // Activators are compared by identity, so a chord on two entries would
  // be two entries and the first one would answer: the table is built by
  // chord, and the cursor's keys, which are the user's, replace a fixed
  // one they were given.
  final byChord = <String, MapEntry<ShortcutActivator, VoidCallback>>{
    for (final entry in _fixed(actions).entries)
      _chord(entry.key as SingleActivator): entry,
  };
  for (final MapEntry(:key, value: chords)
      in (keys ?? cursorDefaultBindings(apple: apple)).entries) {
    for (final chord in chords) {
      byChord[_chord(chord)] = MapEntry(chord, _run(key, actions));
    }
  }
  return <ShortcutActivator, VoidCallback>{
    for (final entry in byChord.values) entry.key: entry.value,
  };
}

/// [chord]'s keys as one string: what two activators have in common when
/// they are the same combination.
String _chord(SingleActivator chord) =>
    '${chord.trigger.keyId}:${chord.control}:${chord.alt}:${chord.meta}:'
    '${chord.shift}';

/// What [key] does when pressed.
VoidCallback _run(CursorKey key, SourceKeyActions actions) {
  final motion = key.motion;
  if (motion != null) return () => actions.moveBy(motion, extend: key.extend);
  return switch (key) {
    CursorKey.pageUp ||
    CursorKey.pageUpSelect => () => actions.page(-1, extend: key.extend),
    CursorKey.pageDown ||
    CursorKey.pageDownSelect => () => actions.page(1, extend: key.extend),
    CursorKey.deleteWordBefore => () => actions.deleteBackward(word: true),
    CursorKey.deleteWordAfter => () => actions.deleteForward(word: true),
    CursorKey.deleteToLineStart => () => actions.deleteTo(
      CaretMotion.lineStart,
    ),
    CursorKey.deleteToLineEnd => () => actions.deleteTo(CaretMotion.lineEnd),
    CursorKey.undo => actions.undo,
    CursorKey.redo => actions.redo,
    _ => throw StateError('${key.name} has no action'),
  };
}

/// A motion bound to [key], and — with `Shift` added — the same motion
/// extending the selection.
Map<ShortcutActivator, VoidCallback> _motion(
  SourceKeyActions actions,
  LogicalKeyboardKey key,
  CaretMotion motion,
) => <ShortcutActivator, VoidCallback>{
  SingleActivator(key): () => actions.moveBy(motion),
  SingleActivator(key, shift: true): () => actions.moveBy(motion, extend: true),
};

/// What no setting changes: the plain arrows, Backspace and Delete, Tab and
/// the clipboard ([sourceFixedKeys]).
Map<ShortcutActivator, VoidCallback> _fixed(
  SourceKeyActions actions,
) => <ShortcutActivator, VoidCallback>{
  const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
      actions.moveVertically(-1),
  const SingleActivator(LogicalKeyboardKey.arrowDown): () {
    if (!actions.downOutOfTable()) actions.moveVertically(1);
  },
  const SingleActivator(LogicalKeyboardKey.arrowUp, shift: true): () =>
      actions.moveVertically(-1, extend: true),
  const SingleActivator(LogicalKeyboardKey.arrowDown, shift: true): () =>
      actions.moveVertically(1, extend: true),
  ..._motion(actions, LogicalKeyboardKey.arrowLeft, CaretMotion.characterLeft),
  ..._motion(
    actions,
    LogicalKeyboardKey.arrowRight,
    CaretMotion.characterRight,
  ),
  // Tab is the note's: left to the app it moves the focus away, and the
  // keyboard with it.
  // In a table in `live` it goes from cell to cell instead (#261).
  const SingleActivator(LogicalKeyboardKey.tab): () =>
      actions.tab(forward: true),
  const SingleActivator(LogicalKeyboardKey.tab, shift: true): () =>
      actions.tab(forward: false),
  const SingleActivator(LogicalKeyboardKey.keyC, control: true): actions.copy,
  const SingleActivator(LogicalKeyboardKey.keyC, meta: true): actions.copy,
  const SingleActivator(LogicalKeyboardKey.keyX, control: true): actions.cut,
  const SingleActivator(LogicalKeyboardKey.keyX, meta: true): actions.cut,
  const SingleActivator(LogicalKeyboardKey.keyV, control: true): actions.paste,
  const SingleActivator(LogicalKeyboardKey.keyV, meta: true): actions.paste,
  const SingleActivator(LogicalKeyboardKey.keyA, control: true):
      actions.selectAll,
  const SingleActivator(LogicalKeyboardKey.keyA, meta: true): actions.selectAll,
  // Backspace and Delete *are* bound: no embedder edits the text for them
  // (Linux says so in its source, and Android's hardware key reaches the
  // framework first), so a surface that leaves them to the platform is one
  // that cannot delete. Handling the key stops it here, so it is never
  // applied twice.
  const SingleActivator(LogicalKeyboardKey.backspace): actions.deleteBackward,
  const SingleActivator(LogicalKeyboardKey.backspace, shift: true):
      actions.deleteBackward,
  const SingleActivator(LogicalKeyboardKey.delete): actions.deleteForward,
  // Enter is deliberately *not* bound here. The platform already sends the
  // line break as text — an IME commits it, and the Linux embedder inserts
  // it and then calls the newline action, which inserts nothing (see
  // `SourceInput.performAction`) — so the delta is the only source.
};
