// T-PP-10: the accelerator registry is the single source for what runs and
// what the in-app reference documents.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/editor_shortcuts.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/palette/command_needs.dart';
import 'package:niman/src/ui/palette/palette_command.dart';

void main() {
  // Since the command palette (#155) a command may have no key at all:
  // the palette reaches it. What must hold is that none has two.
  test('no command has more than one accelerator', () {
    final commands = nimanAppShortcuts.map((s) => s.command).toList();
    expect(commands.toSet().length, commands.length);
  });

  test('Ctrl+1..8 select the destinations in order, Ctrl+, Settings', () {
    const order = [
      AppCommand.tabHome,
      AppCommand.tabFiles,
      AppCommand.tabTodo,
      AppCommand.tabJournal,
      AppCommand.tabShelf,
      AppCommand.tabStudy,
      AppCommand.tabSearch,
      AppCommand.tabQuickNote,
    ];
    const digits = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit8,
    ];
    for (var i = 0; i < order.length; i++) {
      expect(
        KeyMap.sameKeys(
          KeyMap.defaults.bindingOf(order[i])!,
          SingleActivator(digits[i], control: true),
        ),
        isTrue,
        reason: order[i].name,
      );
    }
    expect(
      KeyMap.sameKeys(
        KeyMap.defaults.bindingOf(AppCommand.tabSettings)!,
        const SingleActivator(LogicalKeyboardKey.comma, control: true),
      ),
      isTrue,
    );
    // A Mac swaps Ctrl for ⌘, which is its Settings key.
    final settings = nimanAppShortcuts.singleWhere(
      (s) => s.command == AppCommand.tabSettings,
    );
    expect(settings.apple, isNull);
  });

  test('the palette and Go to note have their keys', () {
    final bound = nimanAppShortcuts.map((s) => s.command).toSet();
    expect(bound, containsAll([AppCommand.openPalette, AppCommand.goToNote]));
  });

  test('every command has a palette name, grouped or on its own', () {
    for (final command in AppCommand.values) {
      final name = PaletteCommand.of(command).name;
      expect(name, isNotEmpty, reason: command.name);
      if (paletteGroup(command) != null) {
        expect(name, contains(': '), reason: command.name);
      }
      expect(name.endsWith('…'), paletteAsks(command), reason: command.name);
    }
  });

  // F5 presents slides and studies a deck (#533): the one exception, since
  // each waits on a different kind of note on screen and the shell binds
  // only the commands that can run, at most one answers the key.
  test('no two commands share a key combination, bar one per kind of note', () {
    final byKeys = <String, List<AppCommand>>{};
    for (final shortcut in nimanAppShortcuts) {
      byKeys
          .putIfAbsent(describeActivator(shortcut.activation), () => [])
          .add(shortcut.command);
    }
    const kinds = {CommandNeed.slidesNote, CommandNeed.flashcardNote};
    for (final MapEntry(key: keys, value: commands) in byKeys.entries) {
      if (commands.length == 1) continue;
      final waits = [
        for (final command in commands)
          commandNeeds(command).where(kinds.contains).toSet(),
      ];
      expect(
        waits.every((need) => need.length == 1) &&
            waits.expand((need) => need).toSet().length == commands.length,
        isTrue,
        reason: '$keys is shared by ${commands.map((c) => c.name)}',
      );
    }
  });

  // #370: the editor's formatting keys and the shell's commands must not
  // answer the same chord. The editor's early handler takes a key while it
  // has the focus, so a command that shares one never runs there — the two
  // formatting keys that sat on *Open file* and *Toggle side panel* did
  // nothing for it. Ctrl+B is the one the editor has always shared with
  // the shell (bold inside it, the side panel outside; see
  // `ui/keyboard_shortcuts.dart`), and the fault was the two, not it.
  test('no formatting key is also an app command key', () {
    final appKeys = {
      for (final shortcut in nimanAppShortcuts)
        describeActivator(shortcut.activation),
    };
    final shared = [
      for (final MapEntry(key: item, value: keys)
          in editorShortcutDefaults.entries)
        if (item != ToolbarItem.bold &&
            appKeys.contains(describeActivator(keys)))
          '${describeActivator(keys)} (${item.name})',
    ];
    expect(shared, isEmpty);
  });

  // #1458: Reveal in tree ships with a key on every layout, and no other
  // command or formatting key sits on it.
  test('Reveal in tree is on Ctrl/Cmd+Shift+R, which nothing else has', () {
    for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final keys = KeyMap.defaultOf(AppCommand.revealInTree)!;
      expect(keys.trigger, LogicalKeyboardKey.keyR, reason: '$platform');
      expect(keys.shift, isTrue);
      expect(
        platform == TargetPlatform.macOS ? keys.meta : keys.control,
        isTrue,
        reason: '$platform',
      );
      expect(KeyMap.defaults.commandsOn(keys), [AppCommand.revealInTree]);
      for (final editor in editorShortcutDefaults.values) {
        expect(
          KeyMap.sameKeys(keys, hostKeys(editor)),
          isFalse,
          reason: '$platform',
        );
      }
    }
  });

  // #1452: the browsers' key for Reopen closed tab, which typewriter mode
  // gave up for Ctrl/Cmd+Shift+Y.
  test(
    'Reopen closed tab is on Ctrl/Cmd+Shift+T, typewriter on Ctrl+Shift+Y',
    () {
      for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final mac = platform == TargetPlatform.macOS;
        final keys = KeyMap.defaultOf(AppCommand.reopenClosedTab)!;
        expect(keys.trigger, LogicalKeyboardKey.keyT, reason: '$platform');
        expect(keys.shift, isTrue);
        expect(mac ? keys.meta : keys.control, isTrue, reason: '$platform');
        expect(KeyMap.defaults.commandsOn(keys), [AppCommand.reopenClosedTab]);
        final typewriter = KeyMap.defaultOf(AppCommand.typewriterMode)!;
        expect(
          typewriter.trigger,
          LogicalKeyboardKey.keyY,
          reason: '$platform',
        );
        expect(typewriter.alt, isFalse);
        expect(typewriter.shift, isTrue);
        expect(mac ? typewriter.meta : typewriter.control, isTrue);
        expect(KeyMap.defaults.commandsOn(typewriter), [
          AppCommand.typewriterMode,
        ]);
      }
    },
  );

  // Ctrl+Y is redo in the editors; Ctrl+Shift+Y is a chord of its own, which
  // an activator tells apart by its modifiers.
  testWidgets('Ctrl+Shift+Y switches typewriter mode and does not redo', (
    tester,
  ) async {
    var redone = 0;
    var typewriter = 0;
    await tester.pumpWidget(
      CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyY, control: true): () =>
              redone++,
          hostKeys(KeyMap.defaultOf(AppCommand.typewriterMode)!): () =>
              typewriter++,
        },
        child: const Focus(autofocus: true, child: SizedBox()),
      ),
    );
    await tester.pump();

    Future<void> chord({required bool shift}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyY);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    }

    await chord(shift: true);
    expect((redone, typewriter), (0, 1));
    await chord(shift: false);
    expect((redone, typewriter), (1, 1));
  });

  test('every command has a non-empty label', () {
    for (final command in AppCommand.values) {
      expect(appCommandLabel(command), isNotEmpty, reason: command.name);
    }
  });

  test('an activator reads the way a user types it', () {
    expect(
      describeActivator(
        const SingleActivator(LogicalKeyboardKey.keyN, control: true),
      ),
      'Ctrl+N',
    );
    expect(
      describeActivator(
        const SingleActivator(
          LogicalKeyboardKey.keyN,
          control: true,
          shift: true,
        ),
      ),
      'Ctrl+Shift+N',
    );
    expect(
      describeActivator(
        const SingleActivator(LogicalKeyboardKey.digit5, control: true),
      ),
      'Ctrl+5',
    );
  });

  test('bindings carry exactly the commands with a handler', () {
    var ran = 0;
    final bindings = appShortcutBindings({AppCommand.newNote: () => ran++});
    expect(bindings, hasLength(1));
    bindings.values.single();
    expect(ran, 1);
    expect(
      bindings.keys.single,
      isA<SingleActivator>().having(
        (a) => a.trigger,
        'trigger',
        LogicalKeyboardKey.keyN,
      ),
    );
  });

  test('zoom in on the + of every layout, and the numpad (#577)', () {
    /// The keys bound to zoom in and out, as `trigger/shift`.
    Set<String> zoomKeys() {
      final bindings = appShortcutBindings({
        AppCommand.zoomIn: () {},
        AppCommand.zoomOut: () {},
      });
      return {
        for (final keys in bindings.keys.cast<SingleActivator>())
          '${keys.trigger.keyLabel}${keys.shift ? '+shift' : ''}',
      };
    }

    expect(zoomKeys(), {
      // Its listed key, the `+` key of Italian and German keyboards, the
      // US Ctrl++, the numpad's.
      '=', '+', '=+shift', 'Numpad Add',
      '-', 'Numpad Subtract',
    });
    // A key the user chose is the only one.
    addTearDown(() => AppKeyMap.current.value = KeyMap.defaults);
    AppKeyMap.current.value = const KeyMap({
      AppCommand.zoomIn: SingleActivator(
        LogicalKeyboardKey.keyZ,
        control: true,
      ),
    });
    expect(zoomKeys(), {'Z', '-', 'Numpad Subtract'});
  });

  // F9 is the sidebar's key, and works in an editor, which Ctrl+B
  // does not (it is bold there). The old key still answers where the editor
  // does not take it, and gives way to anything the user chose.
  test('the sidebar ships F9, and Ctrl+B as a second key that gives way', () {
    addTearDown(() => AppKeyMap.current.value = KeyMap.defaults);
    expect(
      KeyMap.defaults.bindingOf(AppCommand.toggleSidebar),
      const SingleActivator(LogicalKeyboardKey.f9),
    );
    var toggled = 0;
    var created = 0;
    Map<ShortcutActivator, VoidCallback> bindings() => appShortcutBindings({
      AppCommand.toggleSidebar: () => toggled++,
      AppCommand.newNote: () => created++,
    });
    const ctrlB = SingleActivator(LogicalKeyboardKey.keyB, control: true);
    const f9 = SingleActivator(LogicalKeyboardKey.f9);
    bindings()[ctrlB]!();
    bindings()[f9]!();
    expect(toggled, 2);

    // A key the user gave another command is theirs.
    AppKeyMap.current.value = KeyMap.defaults.withBinding(
      AppCommand.newNote,
      ctrlB,
    );
    bindings()[ctrlB]!();
    expect(created, 1);
    expect(toggled, 2);
    bindings()[f9]!();
    expect(toggled, 3);

    // A key the user chose for the sidebar replaces both.
    AppKeyMap.current.value = KeyMap.defaults.withBinding(
      AppCommand.toggleSidebar,
      const SingleActivator(LogicalKeyboardKey.f8),
    );
    expect(bindings().containsKey(ctrlB), isFalse);
    expect(bindings().containsKey(f9), isFalse);
  });

  group('on a Mac or an iPad', () {
    /// [actual] is [expected]: an activator has no `==` of its own.
    void expectKeys(SingleActivator? actual, SingleActivator expected) {
      expect(
        actual != null && KeyMap.sameKeys(actual, expected),
        isTrue,
        reason: 'not ${describeActivator(expected, apple: false)}',
      );
    }

    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.macOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('the shipped Ctrl is ⌘', () {
      expectKeys(
        KeyMap.defaultOf(AppCommand.newNote),
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true),
      );
      expectKeys(
        KeyMap.editorDefaultOf(ToolbarItem.bold),
        const SingleActivator(LogicalKeyboardKey.keyB, meta: true),
      );
    });

    test('a key the system keeps takes its Mac counterpart', () {
      // ⌘Q quits, ⌘Tab switches apps, ⌥← moves by a word, F11 shows the
      // desktop.
      expectKeys(
        KeyMap.defaultOf(AppCommand.quickNote),
        const SingleActivator(LogicalKeyboardKey.keyQ, control: true),
      );
      expectKeys(
        KeyMap.defaultOf(AppCommand.nextTab),
        const SingleActivator(LogicalKeyboardKey.tab, control: true),
      );
      expectKeys(
        KeyMap.defaultOf(AppCommand.noteBack),
        const SingleActivator(LogicalKeyboardKey.bracketLeft, meta: true),
      );
      expectKeys(
        KeyMap.defaultOf(AppCommand.zenMode),
        const SingleActivator(
          LogicalKeyboardKey.keyF,
          control: true,
          meta: true,
        ),
      );
    });

    test('a key without Ctrl stays as shipped', () {
      expectKeys(
        KeyMap.defaultOf(AppCommand.renameNote),
        const SingleActivator(LogicalKeyboardKey.f2),
      );
    });

    test('keys read as the system writes them', () {
      expect(
        describeActivator(
          const SingleActivator(
            LogicalKeyboardKey.keyN,
            meta: true,
            shift: true,
          ),
        ),
        '⇧⌘N',
      );
      expect(
        describeActivator(
          const SingleActivator(
            LogicalKeyboardKey.keyN,
            meta: true,
            shift: true,
          ),
          apple: false,
        ),
        'Meta+Shift+N',
      );
    });
  });
}
