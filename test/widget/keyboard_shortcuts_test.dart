// T-PP-10 and #159: the keyboard screen is where the keys live. Every
// command is listed, with its key or none; a key is changed by pressing
// it, cleared, reverted, and restored with the rest; a conflict names
// the command it collides with; the text fields' own keys may be taken
// after a warning; the map is kept in the device's settings.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/keyboard_shortcuts.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/app_font.dart';
import '../fakes/fake_library_session.dart';

void main() {
  late FakeLibrarySession session;

  setUp(() {
    session = FakeLibrarySession();
    AppKeyMap.current.value = KeyMap.defaults;
  });
  tearDown(() => AppKeyMap.current.value = KeyMap.defaults);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: KeyboardShortcutsScreen(controller: session)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    bool control = false,
    bool alt = false,
  }) async {
    if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(key);
    if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
  }

  Future<void> record(
    WidgetTester tester,
    AppCommand command,
    LogicalKeyboardKey key, {
    bool control = true,
    bool alt = false,
  }) async {
    await tester.tap(find.byKey(Key('shortcut-${command.name}')));
    await tester.pumpAndSettle();
    await press(tester, key, control: control, alt: alt);
    await tester.tap(find.byKey(const Key('key-capture-save')));
    await tester.pumpAndSettle();
  }

  testWidgets('every command is listed, a key or none', (tester) async {
    await pump(tester);
    for (final command in AppCommand.values) {
      expect(find.byKey(Key('shortcut-${command.name}')), findsOne);
    }
    expect(find.text('Ctrl+Shift+N'), findsOne);
    expect(find.text(AppStrings.shortcutNone), findsWidgets);
  });

  testWidgets('a key is changed by pressing it, and kept', (tester) async {
    await pump(tester);
    await record(
      tester,
      AppCommand.newNote,
      LogicalKeyboardKey.keyN,
      alt: true,
    );
    expect(find.text('Ctrl+Alt+N'), findsOne);
    expect(
      KeyMap.fromJson(session.keyMapJson).bindingOf(AppCommand.newNote),
      isNotNull,
    );
    // Changed, so it can go back.
    await tester.tap(find.byKey(const Key('shortcut-revert-newNote')));
    await tester.pumpAndSettle();
    expect(find.text('Ctrl+N'), findsOne);
    expect(AppKeyMap.current.value.isChanged(AppCommand.newNote), isFalse);
  });

  testWidgets('a key can be cleared: none is a valid state', (tester) async {
    await pump(tester);
    // The list grows with every command: the row is scrolled to, not hoped for.
    final clear = find.byKey(const Key('shortcut-clear-toggleSidebar'));
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value.bindingOf(AppCommand.toggleSidebar), isNull);
    expect(session.keyMapJson, contains('"toggleSidebar":null'));
  });

  testWidgets('a conflict names the other command, and moving asks', (
    tester,
  ) async {
    await pump(tester);
    await record(
      tester,
      AppCommand.newNote,
      LogicalKeyboardKey.f9,
      control: false,
    );
    final dialog = find.byKey(const Key('shortcut-conflict'));
    expect(dialog, findsOne);
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining(
          appCommandLabel(AppCommand.toggleSidebar),
        ),
      ),
      findsOne,
    );
    await tester.tap(find.byKey(const Key('shortcut-conflict-yes')));
    await tester.pumpAndSettle();
    final map = AppKeyMap.current.value;
    expect(map.commandsOn(const SingleActivator(LogicalKeyboardKey.f9)), [
      AppCommand.newNote,
    ]);
    expect(map.bindingOf(AppCommand.toggleSidebar), isNull);
  });

  // The sidebar ships F9, and Ctrl+B only as a second key that gives
  // way: the editors' bold is a warning, not a conflict with the sidebar.
  testWidgets("Ctrl+B is the editors' bold: taking it asks once, and the "
      'sidebar does not stand in the way', (tester) async {
    await pump(tester);
    expect(
      KeyMap.defaults.bindingOf(AppCommand.toggleSidebar),
      const SingleActivator(LogicalKeyboardKey.f9),
    );
    await record(tester, AppCommand.newNote, LogicalKeyboardKey.keyB);
    expect(find.byKey(const Key('shortcut-conflict')), findsNothing);
    await tester.tap(find.byKey(const Key('shortcut-editor-key-yes')));
    await tester.pumpAndSettle();
    final map = AppKeyMap.current.value;
    expect(
      map.commandsOn(
        const SingleActivator(LogicalKeyboardKey.keyB, control: true),
      ),
      [AppCommand.newNote],
    );
    expect(
      map.bindingOf(AppCommand.toggleSidebar),
      const SingleActivator(LogicalKeyboardKey.f9),
    );
  });

  testWidgets('a key two commands ship on names both, and moving frees both', (
    tester,
  ) async {
    // F5 presents slides and studies a deck, by design (#963).
    const f5 = SingleActivator(LogicalKeyboardKey.f5);
    expect(KeyMap.defaults.commandsOn(f5), [
      AppCommand.presentSlides,
      AppCommand.studyDeck,
    ]);
    await pump(tester);
    await record(
      tester,
      AppCommand.newNote,
      LogicalKeyboardKey.f5,
      control: false,
    );
    final dialog = find.byKey(const Key('shortcut-conflict'));
    expect(dialog, findsOne);
    for (final command in [AppCommand.presentSlides, AppCommand.studyDeck]) {
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining(appCommandLabel(command)),
        ),
        findsOne,
      );
    }
    await tester.tap(find.byKey(const Key('shortcut-conflict-yes')));
    await tester.pumpAndSettle();
    final map = AppKeyMap.current.value;
    expect(map.commandsOn(f5), [AppCommand.newNote]);
    expect(map.bindingOf(AppCommand.presentSlides), isNull);
    expect(map.bindingOf(AppCommand.studyDeck), isNull);
  });

  testWidgets('declining a conflict changes nothing', (tester) async {
    await pump(tester);
    await record(tester, AppCommand.newNote, LogicalKeyboardKey.keyB);
    await tester.tap(find.text(AppStrings.actionCancel));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value, KeyMap.defaults);
    expect(session.keyMapJson, isNull);
  });

  testWidgets('a text field’s key is taken only after a warning', (
    tester,
  ) async {
    await pump(tester);
    await record(tester, AppCommand.renameNote, LogicalKeyboardKey.keyC);
    expect(find.byKey(const Key('shortcut-editor-key')), findsOne);
    await tester.tap(find.byKey(const Key('shortcut-editor-key-yes')));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value.bindingOf(AppCommand.renameNote), isNotNull);
  });

  testWidgets('a key on its own is for typing; F-keys may stand alone', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('shortcut-renameNote')));
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyK);
    expect(find.byKey(const Key('key-capture-needs-modifier')), findsOne);
    final save = tester.widget<FilledButton>(
      find.byKey(const Key('key-capture-save')),
    );
    expect(save.onPressed, isNull);
    await press(tester, LogicalKeyboardKey.f2);
    await tester.tap(find.byKey(const Key('key-capture-save')));
    await tester.pumpAndSettle();
    expect(find.text('F2'), findsOne);
  });

  testWidgets('Esc and Tab are recorded; Esc held down leaves', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('shortcut-renameNote')));
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.tab, control: true);
    expect(
      find.descendant(
        of: find.byKey(const Key('key-capture-keys')),
        matching: find.text('Ctrl+${AppStrings.keyTab}'),
      ),
      findsOne,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('key-capture')), findsNothing);
    expect(AppKeyMap.current.value, KeyMap.defaults);
  });

  testWidgets("the readers' own Look up key is listed, and leaves while a "
      'command holds it', (tester) async {
    await pump(tester);
    final row = find.byKey(const Key('shortcut-reader-look-up'));
    expect(row, findsOne);
    expect(find.descendant(of: row, matching: find.text('Ctrl+D')), findsOne);
    expect(find.text(AppStrings.shortcutReaderSection.toUpperCase()), findsOne);
    // The same key works in the editor (#1385), listed with its find keys.
    final editorRow = find.byKey(const Key('shortcut-editor-look-up'));
    expect(editorRow, findsOne);
    expect(
      find.descendant(of: editorRow, matching: find.text('Ctrl+D')),
      findsOne,
    );

    await record(tester, AppCommand.newNote, LogicalKeyboardKey.keyD);
    expect(row, findsNothing);
    expect(editorRow, findsNothing);
  });

  testWidgets("the readers' bookmark key is listed, and leaves while a "
      'command holds it (#1573)', (tester) async {
    await pump(tester);
    final row = find.byKey(const Key('shortcut-reader-bookmark'));
    expect(row, findsOne);
    expect(
      find.descendant(of: row, matching: find.text('Ctrl+Shift+D')),
      findsOne,
    );
    AppKeyMap.current.value = KeyMap.defaults.withBinding(
      AppCommand.newNote,
      const SingleActivator(
        LogicalKeyboardKey.keyD,
        control: true,
        shift: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(row, findsNothing);
    expect(find.byKey(const Key('shortcut-reader-look-up')), findsOne);
    // With both taken there is nothing to head.
    AppKeyMap.current.value = AppKeyMap.current.value.withBinding(
      AppCommand.focusSearch,
      const SingleActivator(LogicalKeyboardKey.keyD, control: true),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(AppStrings.shortcutReaderSection.toUpperCase()),
      findsNothing,
    );
  });

  testWidgets('a formatting action on Ctrl+D takes the editor Look up row '
      'away; the readers one stays', (tester) async {
    AppKeyMap.current.value = KeyMap.defaults.withEditorBinding(
      ToolbarItem.bold,
      const SingleActivator(LogicalKeyboardKey.keyD, control: true),
    );
    await pump(tester);
    expect(find.byKey(const Key('shortcut-editor-look-up')), findsNothing);
    expect(find.byKey(const Key('shortcut-reader-look-up')), findsOne);
  });

  testWidgets('restore defaults puts every key back', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('shortcut-clear-newNote')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shortcuts-restore-defaults')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shortcut-restore-defaults-yes')));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value, KeyMap.defaults);
    expect(session.keyMapJson, '{}');
  });

  // At 320 wide and text at 1.6 the names were a letter a line beside "No
  // shortcut", and the restore button's words left "S…" of the title.
  group('on a narrow screen', () {
    setUpAll(loadAppFont);
    tearDown(() => AppLanguages.choice = AppLanguage.system);

    Future<void> pumpAt(
      WidgetTester tester, {
      required double width,
      double textScale = 1,
    }) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          // Another language, another page: nothing of the last one stays.
          key: UniqueKey(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: KeyboardShortcutsScreen(controller: session),
        ),
      );
      await tester.pumpAndSettle();
    }

    RenderParagraph paragraph(WidgetTester tester, Finder text) =>
        tester.renderObject<RenderParagraph>(
          find.descendant(
            of: text,
            matching: find.byType(RichText),
            matchRoot: true,
          ),
        );

    /// The row of [command], its name and what is beside it.
    (Finder name, Finder keys) partsOf(AppCommand command) {
      final row = find.byKey(shortcutRowKey(command));
      final keys = AppKeyMap.current.value.bindingOf(command);
      return (
        find.descendant(of: row, matching: find.text(appCommandLabel(command))),
        find.descendant(
          of: row,
          matching: find.text(
            keys == null ? AppStrings.shortcutNone : describeActivator(keys),
          ),
        ),
      );
    }

    for (final textScale in [1.6, 2.0]) {
      testWidgets('a name keeps its words whole, the keys under it when they '
          'do not fit beside it (320 wide, text at $textScale)', (
        tester,
      ) async {
        for (final language in [AppLanguage.english, AppLanguage.italian]) {
          AppLanguages.choice = language;
          await pumpAt(tester, width: 320, textScale: textScale);
          expect(tester.takeException(), isNull);
          var under = 0;
          for (final command in AppCommand.values) {
            final (name, keys) = partsOf(command);
            final text = paragraph(tester, name);
            expect(
              text.getMinIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(text.constraints.maxWidth),
              reason: 'a word broken: ${appCommandLabel(command)}',
            );
            if (tester.getRect(keys).top >= tester.getRect(name).bottom) {
              under++;
            } else {
              expect(
                text.getMaxIntrinsicWidth(double.infinity),
                lessThanOrEqualTo(text.size.width + 0.5),
                reason: 'beside the keys, on one line',
              );
            }
          }
          expect(under, greaterThan(0));
        }
      });
    }

    testWidgets('no language overflows at 320 wide and text at 2', (
      tester,
    ) async {
      for (final language in AppLanguages.supported) {
        AppLanguages.choice = language;
        await pumpAt(tester, width: 320, textScale: 2);
        expect(tester.takeException(), isNull, reason: language.id);
      }
    });

    testWidgets('the title is whole at 360 wide, in every language', (
      tester,
    ) async {
      for (final language in AppLanguages.supported) {
        AppLanguages.choice = language;
        await pumpAt(tester, width: 360);
        final title = find.descendant(
          of: find.byType(AppBar),
          matching: find.text(AppStrings.keyboardShortcutsTitle),
        );
        final text = paragraph(tester, title);
        expect(text.didExceedMaxLines, isFalse, reason: language.id);
        expect(
          text.size.width + 0.5,
          greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
          reason: language.id,
        );
        // On the screen, not past the bar's edge, and at its own size.
        final shown = tester.getRect(title);
        expect(shown.right, lessThanOrEqualTo(360), reason: language.id);
        expect(shown.width, closeTo(text.size.width, 0.5), reason: language.id);
      }
    });
  });

  testWidgets('on a wide window the keys stay at the end of the line', (
    tester,
  ) async {
    await pump(tester);
    for (final command in [AppCommand.newNote, AppCommand.welcomeDeck]) {
      final row = find.byKey(shortcutRowKey(command));
      final name = tester.getRect(
        find.descendant(of: row, matching: find.text(appCommandLabel(command))),
      );
      final keys = AppKeyMap.current.value.bindingOf(command);
      final shown = tester.getRect(
        find.descendant(
          of: row,
          matching: keys == null
              ? find.text(AppStrings.shortcutNone)
              : find.byType(ShortcutKeys),
        ),
      );
      expect(shown.center.dy, closeTo(name.center.dy, 1));
      // The two slots after the keys, and the row's own margin.
      expect(shown.right, closeTo(900 - 24 - 72, 0.5));
    }
  });
}
