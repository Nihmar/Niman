// The keys of the line commands (#1391): VS Code's on Windows and Linux, the
// Mac's own where ⌥↑ and ⌥↓ already go to the line's ends, and none of them
// on a key another command or the surface's own table has.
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

  /// The commands that ship with no key, as VS Code's do not.
  const unbound = {
    AppCommand.formatTable,
    AppCommand.changeToUpperCase,
    AppCommand.changeToLowerCase,
    AppCommand.changeToTitleCase,
    AppCommand.sortLinesAscending,
    AppCommand.sortLinesDescending,
  };

  /// The line commands that ship with a key.
  final bound = [
    for (final command in lineCommandOf.keys)
      if (!unbound.contains(command)) command,
  ];

  test('every line command has a name, and a key unless it ships without', () {
    for (final command in lineCommandOf.keys) {
      expect(appCommandLabel(command), isNotEmpty, reason: command.name);
      expect(
        KeyMap.defaultOf(command),
        unbound.contains(command) ? isNull : isNotNull,
        reason: command.name,
      );
    }
  });

  test('the line commands wait on a note open in an editor', () {
    for (final command in lineCommandOf.keys) {
      expect(commandNeeds(command), {
        CommandNeed.textNote,
        CommandNeed.editorOpen,
      }, reason: command.name);
      expect(commandNeedLabel(CommandNeed.editorOpen), isNotEmpty);
    }
  });

  test('the comment key answers on every layout that types a slash', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final bindings = appShortcutBindings({AppCommand.toggleComment: () {}});
    for (final keys in const [
      SingleActivator(LogicalKeyboardKey.slash, control: true),
      SingleActivator(LogicalKeyboardKey.slash, control: true, shift: true),
      SingleActivator(LogicalKeyboardKey.numpadDivide, control: true),
    ]) {
      expect(
        bindings.keys.whereType<SingleActivator>().any(
          (bound) => _same(bound, keys),
        ),
        isTrue,
        reason: '$keys',
      );
    }
  });

  test("on Windows and Linux the keys are VS Code's", () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    void expectKeys(AppCommand command, SingleActivator expected) => expect(
      _same(KeyMap.defaultOf(command)!, expected),
      isTrue,
      reason: command.name,
    );
    expectKeys(
      AppCommand.moveLineUp,
      const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true),
    );
    expectKeys(
      AppCommand.moveLineDown,
      const SingleActivator(LogicalKeyboardKey.arrowDown, alt: true),
    );
    expectKeys(
      AppCommand.duplicateLineUp,
      const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true, shift: true),
    );
    expectKeys(
      AppCommand.duplicateLineDown,
      const SingleActivator(
        LogicalKeyboardKey.arrowDown,
        alt: true,
        shift: true,
      ),
    );
    expectKeys(
      AppCommand.deleteLine,
      const SingleActivator(
        LogicalKeyboardKey.keyK,
        control: true,
        shift: true,
      ),
    );
    expectKeys(
      AppCommand.insertLineBelow,
      const SingleActivator(LogicalKeyboardKey.enter, control: true),
    );
    expectKeys(
      AppCommand.insertLineAbove,
      const SingleActivator(
        LogicalKeyboardKey.enter,
        control: true,
        shift: true,
      ),
    );
    expectKeys(
      AppCommand.selectLine,
      const SingleActivator(LogicalKeyboardKey.keyL, control: true),
    );
    expectKeys(
      AppCommand.goToMatchingBracket,
      const SingleActivator(
        LogicalKeyboardKey.backslash,
        control: true,
        shift: true,
      ),
    );
    expectKeys(
      AppCommand.toggleComment,
      const SingleActivator(LogicalKeyboardKey.slash, control: true),
    );
    expectKeys(
      AppCommand.joinLines,
      const SingleActivator(LogicalKeyboardKey.keyJ, control: true),
    );
  });

  test('on a Mac move and duplicate take Control too, the rest Command', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    String keys(AppCommand command) =>
        describeActivator(KeyMap.defaultOf(command)!);
    expect(keys(AppCommand.moveLineUp), startsWith('⌃⌥'));
    expect(keys(AppCommand.moveLineDown), startsWith('⌃⌥'));
    expect(keys(AppCommand.duplicateLineUp), startsWith('⌃⌥⇧'));
    expect(keys(AppCommand.duplicateLineDown), startsWith('⌃⌥⇧'));
    expect(keys(AppCommand.deleteLine), '⇧⌘K');
    expect(keys(AppCommand.insertLineBelow), startsWith('⌘'));
    expect(keys(AppCommand.insertLineAbove), startsWith('⇧⌘'));
    expect(keys(AppCommand.selectLine), '⌘L');
    expect(keys(AppCommand.goToMatchingBracket), r'⇧⌘\');
    expect(keys(AppCommand.toggleComment), '⌘/');
    expect(keys(AppCommand.joinLines), '⌘J');
  });

  for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
    test('no line key is another shipped key on $platform', () {
      debugDefaultTargetPlatformOverride = platform;
      final surface = sourceShortcuts(
        _actions(),
        platform: platform,
      ).keys.whereType<SingleActivator>().toList();
      final editor = [
        for (final keys in editorShortcutDefaults.values) hostKeys(keys),
      ];
      for (final command in bound) {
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

  testWidgets("a text field has the keyboard, the note's editor does not", (
    tester,
  ) async {
    final field = FocusNode();
    final plain = FocusNode();
    addTearDown(field.dispose);
    addTearDown(plain.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            EditableText(
              controller: TextEditingController(),
              focusNode: field,
              style: const TextStyle(),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF000000),
            ),
            Focus(focusNode: plain, child: const SizedBox()),
          ],
        ),
      ),
    );
    field.requestFocus();
    await tester.pump();
    expect(textFieldHasFocus(), isTrue);
    plain.requestFocus();
    await tester.pump();
    expect(textFieldHasFocus(), isFalse);
  });
}
