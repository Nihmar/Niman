// #1404: the *Cursor and selection* group of Settings → Keyboard shortcuts.
// Every motion, deletion, undo and redo of the source surface is a row with
// its shipped keys, changeable, removable and restorable, and settled against
// the other cursor keys, the formatting keys and the app's commands.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/edit/cursor_keys.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/cursor_key_labels.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/keyboard_shortcuts.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_library_session.dart';

const _altJ = SingleActivator(LogicalKeyboardKey.keyJ, alt: true);
const _ctrlLeft = SingleActivator(LogicalKeyboardKey.arrowLeft, control: true);

void main() {
  late FakeLibrarySession session;

  setUp(() {
    session = FakeLibrarySession();
    AppKeyMap.current.value = KeyMap.defaults;
  });
  tearDown(() => AppKeyMap.current.value = KeyMap.defaults);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 12000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: KeyboardShortcutsScreen(controller: session)),
    );
    await tester.pumpAndSettle();
  }

  /// Taps [row], presses [key] and saves.
  Future<void> record(
    WidgetTester tester,
    Key row,
    LogicalKeyboardKey key, {
    bool control = false,
    bool alt = false,
  }) async {
    await tester.tap(find.byKey(row));
    await tester.pumpAndSettle();
    if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(key);
    if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.tap(find.byKey(const Key('key-capture-save')));
    await tester.pumpAndSettle();
  }

  Finder conflict() => find.byKey(const Key('shortcut-conflict'));

  Future<void> move(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('shortcut-conflict-yes')));
    await tester.pumpAndSettle();
  }

  testWidgets('every cursor key is listed, with its shipped keys', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text(AppStrings.shortcutCursorSection.toUpperCase()), findsOne);
    for (final key in CursorKey.values) {
      expect(find.byKey(cursorShortcutRowKey(key)), findsOne, reason: key.id);
    }
    String shown(CursorKey key) => describeActivator(
      KeyMap.cursorDefaultsOf(key, apple: platformModifierIsMeta).first,
    );
    for (final key in [CursorKey.wordLeft, CursorKey.undo, CursorKey.pageUp]) {
      expect(
        find.descendant(
          of: find.byKey(cursorShortcutRowKey(key)),
          matching: find.text(shown(key)),
        ),
        findsOne,
        reason: key.id,
      );
    }
    // A motion the platform does not ship a key for is listed with none.
    expect(
      find.descendant(
        of: find.byKey(cursorShortcutRowKey(CursorKey.lineStart)),
        matching: find.text(AppStrings.shortcutNone),
      ),
      findsOne,
    );
  });

  testWidgets('the select rows are named after their plain row', (
    tester,
  ) async {
    await pump(tester);
    expect(cursorKeyLabel(CursorKey.wordLeft), AppStrings.cursorWordLeft);
    expect(
      cursorKeyLabel(CursorKey.wordLeftSelect),
      AppStrings.cursorSelect(AppStrings.cursorWordLeft),
    );
    expect(find.text(cursorKeyLabel(CursorKey.noteEndSelect)), findsOne);
  });

  testWidgets('a key is changed by pressing it, kept, and put back', (
    tester,
  ) async {
    await pump(tester);
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.wordLeft),
      LogicalKeyboardKey.keyJ,
      alt: true,
    );
    final map = AppKeyMap.current.value;
    expect(map.cursorKeyOn(_altJ), CursorKey.wordLeft);
    expect(map.isCursorChanged(CursorKey.wordLeft), isTrue);
    expect(session.keyMapJson, contains('cursor:word-left'));
    expect(KeyMap.fromJson(session.keyMapJson), map);
    // The old combination is free, the select twin is not touched.
    expect(map.cursorKeyOn(_ctrlLeft), isNull);
    expect(
      map.cursorKeyOn(
        const SingleActivator(
          LogicalKeyboardKey.arrowLeft,
          control: true,
          shift: true,
        ),
      ),
      CursorKey.wordLeftSelect,
    );
    await tester.tap(find.byKey(const Key('shortcut-revert-cursor-word-left')));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value, KeyMap.defaults);
  });

  testWidgets('a key can be taken away, and restored', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('shortcut-clear-cursor-redo')));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value.cursorBindingsOf(CursorKey.redo), isEmpty);
    expect(session.keyMapJson, contains('"cursor:redo":null'));
    await tester.tap(find.byKey(const Key('shortcut-revert-cursor-redo')));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value, KeyMap.defaults);
  });

  testWidgets('two cursor keys on one combination: asked, and moved', (
    tester,
  ) async {
    await pump(tester);
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.wordRight),
      LogicalKeyboardKey.arrowLeft,
      control: true,
    );
    expect(conflict(), findsOne);
    expect(
      find.descendant(
        of: conflict(),
        matching: find.textContaining(AppStrings.cursorWordLeft),
      ),
      findsOne,
    );
    await move(tester);
    final map = AppKeyMap.current.value;
    expect(map.cursorKeyOn(_ctrlLeft), CursorKey.wordRight);
    expect(map.cursorBindingsOf(CursorKey.wordLeft), isEmpty);
  });

  testWidgets('declining a conflict changes nothing', (tester) async {
    await pump(tester);
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.wordRight),
      LogicalKeyboardKey.arrowLeft,
      control: true,
    );
    await tester.tap(find.text(AppStrings.actionCancel));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value, KeyMap.defaults);
    expect(session.keyMapJson, isNull);
  });

  testWidgets('a cursor key and a formatting key on one combination', (
    tester,
  ) async {
    await pump(tester);
    // Ctrl+U is underline.
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.pageDown),
      LogicalKeyboardKey.keyU,
      control: true,
    );
    expect(conflict(), findsOne);
    expect(
      find.descendant(
        of: conflict(),
        matching: find.textContaining(ToolbarItem.underline.label),
      ),
      findsOne,
    );
    await move(tester);
    final map = AppKeyMap.current.value;
    expect(map.editorBindingOf(ToolbarItem.underline), isNull);
    expect(
      map.cursorKeyOn(
        const SingleActivator(LogicalKeyboardKey.keyU, control: true),
      ),
      CursorKey.pageDown,
    );
  });

  testWidgets('a formatting key onto a cursor key frees the cursor key', (
    tester,
  ) async {
    await pump(tester);
    await record(
      tester,
      editorShortcutRowKey(ToolbarItem.underline),
      LogicalKeyboardKey.arrowLeft,
      control: true,
    );
    expect(conflict(), findsOne);
    expect(
      find.descendant(
        of: conflict(),
        matching: find.textContaining(AppStrings.cursorWordLeft),
      ),
      findsOne,
    );
    await move(tester);
    final map = AppKeyMap.current.value;
    expect(map.cursorBindingsOf(CursorKey.wordLeft), isEmpty);
    expect(map.editorItemOn(_ctrlLeft), ToolbarItem.underline);
  });

  testWidgets('a cursor key onto an app command: asked, the command freed', (
    tester,
  ) async {
    await pump(tester);
    // Ctrl+N is New note.
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.wordLeft),
      LogicalKeyboardKey.keyN,
      control: true,
    );
    expect(conflict(), findsOne);
    expect(
      find.descendant(
        of: conflict(),
        matching: find.textContaining(appCommandLabel(AppCommand.newNote)),
      ),
      findsOne,
    );
    await move(tester);
    final map = AppKeyMap.current.value;
    expect(map.bindingOf(AppCommand.newNote), isNull);
    expect(map.cursorBindingOf(CursorKey.wordLeft), isNotNull);
  });

  testWidgets('an app command onto a cursor key: asked, the cursor key freed', (
    tester,
  ) async {
    await pump(tester);
    // Ctrl+Z is Undo, and so is its Meta twin: both go.
    await record(
      tester,
      shortcutRowKey(AppCommand.renameNote),
      LogicalKeyboardKey.keyZ,
      control: true,
    );
    expect(conflict(), findsOne);
    expect(
      find.descendant(
        of: conflict(),
        matching: find.textContaining(AppStrings.shortcutUndo),
      ),
      findsOne,
    );
    await move(tester);
    final map = AppKeyMap.current.value;
    expect(map.cursorBindingsOf(CursorKey.undo), isEmpty);
    expect(map.bindingOf(AppCommand.renameNote), isNotNull);
  });

  testWidgets('a key the editor keeps fixed is taken only after a warning', (
    tester,
  ) async {
    await pump(tester);
    // Ctrl+C copies, and is not a cursor key.
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.wordLeft),
      LogicalKeyboardKey.keyC,
      control: true,
    );
    expect(find.byKey(const Key('shortcut-editor-key')), findsOne);
    // The warning speaks of a cursor key, not of a command.
    expect(find.textContaining('This cursor key'), findsOne);
    await tester.tap(find.byKey(const Key('shortcut-editor-key-yes')));
    await tester.pumpAndSettle();
    expect(
      AppKeyMap.current.value.cursorBindingOf(CursorKey.wordLeft),
      isNotNull,
    );
  });

  testWidgets('re-recording a key on its own combination asks nothing', (
    tester,
  ) async {
    await pump(tester);
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.wordLeft),
      LogicalKeyboardKey.arrowLeft,
      control: true,
    );
    expect(conflict(), findsNothing);
    expect(AppKeyMap.current.value, KeyMap.defaults);
  });

  testWidgets('restore defaults puts the cursor keys back', (tester) async {
    await pump(tester);
    await record(
      tester,
      cursorShortcutRowKey(CursorKey.wordLeft),
      LogicalKeyboardKey.keyJ,
      alt: true,
    );
    await tester.tap(find.byKey(const Key('shortcut-clear-cursor-undo')));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value.cursorOverrides, hasLength(2));
    await tester.tap(find.byKey(const Key('shortcuts-restore-defaults')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shortcut-restore-defaults-yes')));
    await tester.pumpAndSettle();
    expect(AppKeyMap.current.value, KeyMap.defaults);
    expect(AppKeyMap.current.value.cursorOverrides, isEmpty);
  });
}
