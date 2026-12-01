// The keys that go to a heading or a line (#1395): Ctrl+G and Ctrl+Shift+G, the
// steps on Ctrl+PageDown and Ctrl+PageUp, the Mac's own where the system keeps
// the ordinary ones — and none of them on a key another command, the surface
// or a formatting action has.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/editor_shortcuts.dart';
import 'package:niman/src/markdown/edit/source_shortcuts.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/line_command_map.dart';
import 'package:niman/src/ui/palette/command_needs.dart';

SourceKeyActions _actions() => SourceKeyActions(
  moveVertically: (rows, {extend = false}) {},
  moveBy: (motion, {extend = false}) {},
  downOutOfTable: () => false,
  page: (direction, {extend = false}) {},
  tab: ({required forward}) {},
  copy: () {},
  cut: () {},
  paste: () {},
  selectAll: () {},
  deleteBackward: ({word = false}) {},
  deleteForward: ({word = false}) {},
  deleteTo: (motion) {},
  undo: () {},
  redo: () {},
);

bool _same(SingleActivator a, SingleActivator b) => KeyMap.sameKeys(a, b);

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  const commands = [
    AppCommand.goToLine,
    AppCommand.goToHeading,
    AppCommand.nextHeading,
    AppCommand.previousHeading,
  ];

  test("every command has a name and a key, and a key of the note's", () {
    for (final command in commands) {
      expect(appCommandLabel(command), isNotEmpty, reason: command.name);
      expect(KeyMap.defaultOf(command), isNotNull, reason: command.name);
      expect(noteKeyedCommands, contains(command));
    }
  });

  test('they wait on a text note, the steps and Go to line on an editor', () {
    expect(commandNeeds(AppCommand.goToHeading), {CommandNeed.textNote});
    for (final command in [
      AppCommand.goToLine,
      AppCommand.nextHeading,
      AppCommand.previousHeading,
    ]) {
      expect(commandNeeds(command), {
        CommandNeed.textNote,
        CommandNeed.editorOpen,
      }, reason: command.name);
    }
  });

  test('on Windows and Linux: Ctrl+G, Ctrl+Shift+G and Ctrl+Page keys', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    void expectKeys(AppCommand command, SingleActivator expected) => expect(
      _same(KeyMap.defaultOf(command)!, expected),
      isTrue,
      reason: command.name,
    );
    expectKeys(
      AppCommand.goToLine,
      const SingleActivator(LogicalKeyboardKey.keyG, control: true),
    );
    expectKeys(
      AppCommand.goToHeading,
      const SingleActivator(
        LogicalKeyboardKey.keyG,
        control: true,
        shift: true,
      ),
    );
    expectKeys(
      AppCommand.nextHeading,
      const SingleActivator(LogicalKeyboardKey.pageDown, control: true),
    );
    expectKeys(
      AppCommand.previousHeading,
      const SingleActivator(LogicalKeyboardKey.pageUp, control: true),
    );
  });

  test('on a Mac Go to line is ⌃G, as ⌘L is Select line', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    String keys(AppCommand command) =>
        describeActivator(KeyMap.defaultOf(command)!);
    expect(keys(AppCommand.goToLine), '⌃G');
    expect(keys(AppCommand.goToHeading), '⌃⇧G');
    expect(keys(AppCommand.nextHeading), startsWith('⌃⌘'));
    expect(keys(AppCommand.previousHeading), startsWith('⌃⌘'));
    expect(
      keys(AppCommand.nextHeading),
      isNot(keys(AppCommand.previousHeading)),
    );
  });

  for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
    test('no key is another shipped key on $platform', () {
      debugDefaultTargetPlatformOverride = platform;
      final surface = sourceShortcuts(
        _actions(),
        platform: platform,
      ).keys.whereType<SingleActivator>().toList();
      final editor = [
        for (final keys in editorShortcutDefaults.values) hostKeys(keys),
      ];
      for (final command in commands) {
        final keys = KeyMap.defaultOf(command)!;
        expect(
          surface.any((other) => _same(other, keys)),
          isFalse,
          reason: "${command.name} on the surface's own key",
        );
        expect(
          editor.any((other) => _same(other, keys)),
          isFalse,
          reason: '${command.name} on a formatting key',
        );
        expect(KeyMap.defaults.commandsOn(keys), [
          command,
        ], reason: '${command.name} shares its key with another command');
      }
    });
  }

  test('they leave Ctrl+Alt+↑ and ↓ — and ⌥⌘↑ and ↓ — alone', () {
    for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
      debugDefaultTargetPlatformOverride = platform;
      for (final command in commands) {
        final keys = KeyMap.defaultOf(command)!;
        final cursors = [
          for (final key in [
            LogicalKeyboardKey.arrowUp,
            LogicalKeyboardKey.arrowDown,
          ]) ...[
            SingleActivator(key, control: true, alt: true),
            SingleActivator(key, alt: true, meta: true),
          ],
        ];
        expect(
          cursors.any((other) => _same(other, keys)),
          isFalse,
          reason: '${command.name} on $platform',
        );
      }
    }
  });
}
