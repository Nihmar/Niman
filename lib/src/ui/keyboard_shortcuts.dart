/// The keyboard shortcuts (T-PP-10, #159): where the keys live.
///
/// Every command is listed, with its key or with none. A tap records new
/// keys; ↺ puts the shipped key back, × takes the key away — a command
/// without one is still reached from the command palette (#155). A
/// combination another command holds is never taken silently: the screen
/// names that command and asks. A combination the text fields and the
/// editor use (copy, undo, find) may be taken, after a plain warning.
///
/// The map is the device's: kept in its settings, never in a library.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/markdown/edit/cursor_keys.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/bookmark_shortcut.dart';
import 'package:niman/src/ui/cursor_key_labels.dart';
import 'package:niman/src/ui/dictionary_look_up_action.dart';
import 'package:niman/src/ui/key_capture_dialog.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_restore_row.dart';
import 'package:niman/src/ui/strings.dart';

/// The combinations the text fields and the editors already mean, with
/// what they mean there: taking one is allowed, with a warning.
///
/// The formatting keys (#205) are among them. They are a space of their
/// own — they apply while an editor has the focus — and the shipped app
/// commands keep off them (#370): the two formatting keys that had landed
/// on *Open file* and *Toggle side panel* moved. `Ctrl+B` is the one the
/// editor shared with the shell, bold inside it and the side panel outside:
/// the side panel ships `F9` now, which works in the editor too, and keeps
/// `Ctrl+B` only where the editor does not take it. The warning says
/// so for a key a user chooses, instead of leaving it to be discovered.
///
/// The cursor's own keys (#1404) are not among them: they are settled
/// against the commands and the formatting keys as a group of their own,
/// undo and redo included. A cursor key leaves out the formatting keys,
/// which are settled the same way.
Map<String, String> _editorKeys(
  BuildContext context, {
  bool formatting = true,
}) {
  final words = MaterialLocalizations.of(context);
  String keys(LogicalKeyboardKey key, {bool shift = false}) =>
      KeyMap.encodeKeys(SingleActivator(key, control: true, shift: shift));
  return {
    keys(LogicalKeyboardKey.keyC): words.copyButtonLabel,
    keys(LogicalKeyboardKey.keyV): words.pasteButtonLabel,
    keys(LogicalKeyboardKey.keyX): words.cutButtonLabel,
    keys(LogicalKeyboardKey.keyA): words.selectAllButtonLabel,
    keys(LogicalKeyboardKey.keyF): AppStrings.shortcutFind,
    keys(LogicalKeyboardKey.keyH): AppStrings.shortcutReplace,
    if (formatting)
      for (final item in ToolbarItem.values)
        if (AppKeyMap.current.value.editorBindingOf(item) case final format?)
          KeyMap.encodeKeys(format): item.label,
  };
}

/// Records new keys for [command] and, after whatever it collides with
/// has been settled, keeps them through [session].
Future<void> changeShortcut(
  BuildContext context,
  AppCommand command,
  LibrarySession session,
) async {
  final keys = await showKeyCaptureDialog(context, appCommandLabel(command));
  if (keys == null || !context.mounted) return;
  final map = await _cleared(context, keys, command: command);
  if (map == null) return;
  await _keep(session, map.withBinding(command, keys));
}

/// Records new keys for the formatting [item] (#205) and keeps them.
Future<void> changeEditorShortcut(
  BuildContext context,
  ToolbarItem item,
  LibrarySession session,
) async {
  final keys = await showKeyCaptureDialog(context, item.label);
  if (keys == null || !context.mounted) return;
  final map = await _cleared(context, keys, item: item);
  if (map == null) return;
  await _keep(session, map.withEditorBinding(item, keys));
}

/// Records new keys for the cursor's [key] (#1404) and keeps them.
Future<void> changeCursorShortcut(
  BuildContext context,
  CursorKey key,
  LibrarySession session,
) async {
  final keys = await showKeyCaptureDialog(context, cursorKeyLabel(key));
  if (keys == null || !context.mounted) return;
  final map = await _cleared(context, keys, cursor: key);
  if (map == null) return;
  await _keep(session, map.withCursorBinding(key, keys));
}

/// The map with whatever else holds [keys] settled — the other command,
/// the other formatting action, the other cursor key, or a key the text
/// fields and the editors already mean — or null if the user backed out.
///
/// Formatting collides with formatting and commands with commands: the
/// two are separate spaces (see [_editorKeys]), and the shipped ones keep
/// off each other's keys (#370). The cursor's keys (#1404) are the
/// editor's own and an app command wins over them, so they collide with
/// all three — and a command or a formatting key taken onto one of them
/// leaves it free. The one being given the keys is left out, so
/// re-recording its own keys asks nothing.
Future<KeyMap?> _cleared(
  BuildContext context,
  SingleActivator keys, {
  AppCommand? command,
  ToolbarItem? item,
  CursorKey? cursor,
}) async {
  var map = AppKeyMap.current.value;
  final described = describeActivator(keys);
  // Every command on the keys, not the first: F5 ships on two (#963).
  final others = command == null && cursor == null
      ? const <AppCommand>[]
      : [
          for (final holder in map.commandsOn(keys))
            if (holder != command) holder,
        ];
  if (others.isNotEmpty) {
    final move = await _ask(
      context,
      AppStrings.shortcutConflict(
        described,
        others.map(appCommandLabel).join(', '),
      ),
      AppStrings.shortcutMove,
      key: const Key('shortcut-conflict'),
    );
    if (!move || !context.mounted) return null;
    for (final holder in others) {
      map = map.withBinding(holder, null);
    }
  }
  final otherItem = item == null && cursor == null
      ? null
      : map.editorItemOn(keys);
  if (otherItem != null && otherItem != item) {
    final move = await _ask(
      context,
      AppStrings.shortcutConflict(described, otherItem.label),
      AppStrings.shortcutMove,
      key: const Key('shortcut-conflict'),
    );
    if (!move || !context.mounted) return null;
    map = map.withEditorBinding(otherItem, null);
  }
  final otherCursor = map.cursorKeyOn(keys);
  if (otherCursor != null && otherCursor != cursor) {
    final move = await _ask(
      context,
      AppStrings.shortcutConflict(described, cursorKeyLabel(otherCursor)),
      AppStrings.shortcutMove,
      key: const Key('shortcut-conflict'),
    );
    if (!move || !context.mounted) return null;
    map = map.withCursorBinding(otherCursor, null);
  }
  // A formatting row is not warned about the formatting keys: its own
  // space was settled above.
  final editor = item != null
      ? null
      : _editorKeys(context, formatting: cursor == null)[KeyMap.encodeKeys(
          keys,
        )];
  if (editor != null) {
    final take = await _ask(
      context,
      cursor == null
          ? AppStrings.shortcutTakesEditorKey(described, editor)
          : AppStrings.shortcutCursorTakesEditorKey(described, editor),
      AppStrings.shortcutUseAnyway,
      key: const Key('shortcut-editor-key'),
    );
    if (!take) return null;
  }
  return map;
}

Future<void> _keep(LibrarySession session, KeyMap map) async {
  AppKeyMap.current.value = map;
  await session.appSettings.setKeyMap(map.toJson());
}

Future<bool> _ask(
  BuildContext context,
  String question,
  String yes, {
  required Key key,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: key,
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppStrings.actionCancel),
          ),
          FilledButton(
            key: Key('${(key as ValueKey<String>).value}-yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;

/// The screen.
final class KeyboardShortcutsScreen extends StatelessWidget {
  /// The shortcuts of this device, kept through [controller]; [highlight]
  /// is the row the settings search landed on.
  const new({required this.controller, this.highlight, super.key});

  /// Where the key map is kept.
  final LibrarySession controller;

  /// The row to flash, or null.
  final Key? highlight;

  static String _groupName(PaletteGroup? group) =>
      group == null ? AppStrings.paletteCommands : paletteGroupName(group);

  Future<void> _restoreDefaults(BuildContext context) async {
    final yes = await _ask(
      context,
      AppStrings.shortcutRestoreDefaultsConfirm,
      AppStrings.shortcutRestoreDefaults,
      key: const Key('shortcut-restore-defaults'),
    );
    if (yes) await _keep(controller, KeyMap.defaults);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SettingsAreaShell(
      title: AppStrings.keyboardShortcutsTitle,
      controller: controller,
      highlight: highlight,
      body: ValueListenableBuilder<KeyMap>(
        valueListenable: AppKeyMap.current,
        builder: (context, map, _) {
          final groups = <PaletteGroup?, List<AppCommand>>{};
          for (final command in AppCommand.values) {
            (groups[paletteGroup(command)] ??= []).add(command);
          }
          // Every row built, not a lazy list: the settings search lands
          // on a row that has to exist to scroll itself into view, and
          // there are only a few dozen of them.
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsRestoreRow(
                  key: const Key('shortcuts-restore-defaults'),
                  title: AppStrings.shortcutRestoreDefaults,
                  onTap: () => unawaited(_restoreDefaults(context)),
                ),
                for (final group in [null, ...PaletteGroup.values])
                  if (groups[group] case final commands?) ...[
                    SettingsListHeading(_groupName(group)),
                    for (final command in commands)
                      _KeysRow(
                        rowKey: shortcutRowKey(command),
                        name: appCommandLabel(command),
                        id: command.name,
                        keys: map.bindingOf(command),
                        changed: map.isChanged(command),
                        onChange: () => unawaited(
                          changeShortcut(context, command, controller),
                        ),
                        onClear: () => unawaited(
                          _keep(controller, map.withBinding(command, null)),
                        ),
                        onRevert: () =>
                            unawaited(_keep(controller, map.reverted(command))),
                      ),
                  ],
                SettingsListHeading(AppStrings.shortcutFormatSection),
                for (final item in ToolbarItem.values)
                  if (item != ToolbarItem.tools)
                    _KeysRow(
                      rowKey: editorShortcutRowKey(item),
                      name: item.label,
                      id: item.id,
                      keys: map.editorBindingOf(item),
                      changed: map.isEditorChanged(item),
                      onChange: () => unawaited(
                        changeEditorShortcut(context, item, controller),
                      ),
                      onClear: () => unawaited(
                        _keep(controller, map.withEditorBinding(item, null)),
                      ),
                      onRevert: () => unawaited(
                        _keep(controller, map.editorReverted(item)),
                      ),
                    ),
                SettingsListHeading(AppStrings.shortcutCursorSection),
                for (final key in CursorKey.values)
                  _KeysRow(
                    rowKey: cursorShortcutRowKey(key),
                    name: cursorKeyLabel(key),
                    id: 'cursor-${key.id}',
                    keys: map.cursorBindingOf(key),
                    changed: map.isCursorChanged(key),
                    onChange: () => unawaited(
                      changeCursorShortcut(context, key, controller),
                    ),
                    onClear: () => unawaited(
                      _keep(controller, map.withCursorBinding(key, null)),
                    ),
                    onRevert: () =>
                        unawaited(_keep(controller, map.cursorReverted(key))),
                  ),
                SettingsListHeading(AppStrings.shortcutEditorSection),
                // The editors' own find keys, built from the chords the
                // editors bind (issue #381): `Ctrl+H` is not the key on
                // macOS, so the row cannot be a literal.
                ListTile(
                  dense: true,
                  key: const Key('shortcut-editor-find'),
                  title: ShortcutNameAndKeys(
                    AppStrings.shortcutFind,
                    ShortcutKeys(describeActivator(findInNoteKey())),
                  ),
                ),
                ListTile(
                  dense: true,
                  key: const Key('shortcut-editor-replace'),
                  title: ShortcutNameAndKeys(
                    AppStrings.shortcutReplace,
                    ShortcutKeys(
                      describeActivator(
                        ctrlHReplaceKey() ?? replaceInNoteKey(),
                      ),
                    ),
                  ),
                ),
                // Look up in the editor (#1385): the readers' key, left out
                // while a command or a formatting action holds it.
                if (editorLookUpShortcut() case final keys?)
                  ListTile(
                    dense: true,
                    key: const Key('shortcut-editor-look-up'),
                    title: ShortcutNameAndKeys(
                      AppStrings.lookUpAction,
                      ShortcutKeys(describeActivator(keys)),
                    ),
                  ),
                // The readers' own keys (#1383, #1573): not commands, so not
                // rows to change, and left out while a command holds them.
                if ([
                      if (lookUpShortcut() case final keys?)
                        ('look-up', AppStrings.lookUpAction, keys),
                      if (bookmarkShortcut() case final keys?)
                        ('bookmark', AppStrings.bookmarkAdd, keys),
                    ]
                    case final rows when rows.isNotEmpty) ...[
                  SettingsListHeading(AppStrings.shortcutReaderSection),
                  for (final (key, name, keys) in rows)
                    ListTile(
                      dense: true,
                      key: Key('shortcut-reader-$key'),
                      title: ShortcutNameAndKeys(
                        name,
                        ShortcutKeys(describeActivator(keys)),
                      ),
                    ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    AppStrings.shortcutSavingNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A list's group heading, in small capitals: the keyboard and the
/// Commands pages head their groups with it.
final class SettingsListHeading extends StatelessWidget {
  /// A heading reading [text].
  const new(this.text, {super.key});

  /// The group's name.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// The key of [command]'s row on the keyboard screen: the settings
/// search lands on it.
Key shortcutRowKey(AppCommand command) => Key('shortcut-${command.name}');

/// The key of the formatting [item]'s row (#205).
Key editorShortcutRowKey(ToolbarItem item) => Key('shortcut-format-${item.id}');

/// The key of the cursor [key]'s row (#1404).
Key cursorShortcutRowKey(CursorKey key) => Key('shortcut-cursor-${key.id}');

/// One row: a name, its keys (or none), and the ways to change them —
/// a command, or a formatting action (#205).
final class _KeysRow extends StatelessWidget {
  const new({
    required this.rowKey,
    required this.name,
    required this.id,
    required this.keys,
    required this.changed,
    required this.onChange,
    required this.onClear,
    required this.onRevert,
  });

  final Key rowKey;
  final String name;

  /// What the clear and revert buttons' keys are built from.
  final String id;
  final SingleActivator? keys;
  final bool changed;
  final VoidCallback onChange;
  final VoidCallback onClear;
  final VoidCallback onRevert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keys = this.keys;
    return HighlightRow(
      key: rowKey,
      child: ListTile(
        dense: true,
        horizontalTitleGap: 0,
        title: ShortcutNameAndKeys(
          name,
          keys == null
              ? Text(
                  AppStrings.shortcutNone,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : ShortcutKeys(describeActivator(keys)),
        ),
        onTap: onChange,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Always the same two slots, so the keys never shift under the
            // pointer as they come and go.
            SizedBox.square(
              dimension: 36,
              child: changed
                  ? IconButton(
                      key: Key('shortcut-revert-$id'),
                      tooltip: AppStrings.shortcutRevert,
                      iconSize: 18,
                      icon: const Icon(Icons.undo),
                      onPressed: onRevert,
                    )
                  : null,
            ),
            SizedBox.square(
              dimension: 36,
              child: keys != null
                  ? IconButton(
                      key: Key('shortcut-clear-$id'),
                      tooltip: AppStrings.shortcutClear,
                      iconSize: 18,
                      icon: const Icon(Icons.close),
                      onPressed: onClear,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// A row's [name] with its [keys] at the end of the line, or under the name
/// where the two do not fit on one: the name is what the row is read by, and
/// beside the keys it was left a letter a line.
final class ShortcutNameAndKeys extends StatelessWidget {
  /// The line of [name] and [keys].
  const new(this.name, this.keys, {super.key});

  /// What the keys run.
  final String name;

  /// The keycap, or the words saying there is none.
  final Widget keys;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 4,
    children: [Text(name), keys],
  );
}

/// A key combination drawn as a keycap.
final class ShortcutKeys extends StatelessWidget {
  /// A keycap reading [text].
  const new(this.text, {super.key});

  /// The keys, as `describeActivator` writes them.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(fontFamily: 'monospace'),
      ),
    );
  }
}
