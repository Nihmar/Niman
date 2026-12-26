// #1413: on a desktop the format panel is a popover under the button that
// ends the dense toolbar row. It opens from the button and from Ctrl+., a
// press runs on the editor's selection without taking its focus, and a click
// away or Esc closes it.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/format_on.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';

const String _note = 'one two three\n';

final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

final Finder _button = find.byKey(const Key('format-panel-button'));
final Finder _popover = find.byKey(const Key('format-popover'));

late GlobalKey<State<NoteView>> _key;

/// A desktop window with the note in it, the panel's key bound over it as the
/// shell binds it.
Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _key = GlobalKey<State<NoteView>>();
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(visualDensity: VisualDensity.compact),
      home: Scaffold(
        body: CallbackShortcuts(
          bindings: appShortcutBindings({
            AppCommand.formatPanel: () =>
                (_key.currentState! as NoteViewHandle).toggleFormatPanel(),
          }),
          child: NoteView(
            key: _key,
            path: '/notes/a.md',
            options: const NoteEditorOptions(
              showLineNumbers: false,
              autofocusEditor: false,
            ),
            toolbarTop: true,
            services: NoteServices(
              libraryRoot: '/notes',
              readNote: (_) async => _note,
              writeNote: (_, _) async {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

MarkdownSourceViewState _surface(WidgetTester tester) =>
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

/// The caret on the note's first word.
Future<void> _focus(WidgetTester tester) async {
  _surface(tester).focusNode.requestFocus();
  await tester.pumpAndSettle();
  _surface(tester).select(const SelectionModel(anchor: 0, extent: 3));
  await tester.pump();
}

Future<void> _ctrlPeriod(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.period);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

void main() {
  testWidgets('the pilcrow ends the dense row at 32 px and opens a popover '
      'under itself', (tester) async {
    await _pump(tester);
    await _focus(tester);
    expect(tester.getSize(find.byType(EditorToolbar)).height, 32);
    expect(_button, findsOne);
    expect(find.text('¶'), findsOne);
    expect(_popover, findsNothing);
    // A keyboard is there (the host's), so the tooltip names the key.
    expect(find.byTooltip('Format panel (Ctrl+.)'), findsOne);
    expect(
      tester.getRect(_button).left,
      greaterThan(tester.getRect(find.byKey(const Key('toolbar-bold'))).right),
      reason: 'it ends the row',
    );

    await tester.tap(_button);
    await tester.pump();

    expect(_popover, findsOne);
    final box = tester.getRect(_popover);
    final button = tester.getRect(_button);
    expect(box.width, 380);
    expect(box.top, greaterThanOrEqualTo(button.bottom));
    expect(box.right, closeTo(button.right, 0.5));
    for (final tab in FormatPanelTab.values) {
      expect(find.byKey(Key('format-panel-tab-${tab.name}')), findsOne);
    }
    // The pilcrow stays, a pill says it is open.
    expect(find.text('¶'), findsOne);
    expect(
      tester
          .widget<Container>(
            find.descendant(of: _button, matching: find.byType(Container)),
          )
          .decoration,
      isNotNull,
    );
    expect(tester.getSize(find.byType(EditorToolbar)).height, 32);
    expect(_surface(tester).focusNode.hasFocus, isTrue);
  }, variant: _windows);

  testWidgets('Ctrl+. opens and closes it, and the editor lets the key '
      'through', (tester) async {
    await _pump(tester);
    await _focus(tester);

    await _ctrlPeriod(tester);
    expect(_popover, findsOne);
    expect(_surface(tester).focusNode.hasFocus, isTrue);

    await _ctrlPeriod(tester);
    expect(_popover, findsNothing);
  }, variant: _windows);

  testWidgets('a control runs on the selection, the editor keeps its focus '
      'and the popover stays', (tester) async {
    await _pump(tester);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();

    await tester.tap(find.byKey(const Key('format-panel-bold')));
    await tester.pump();

    expect(_surface(tester).widget.buffer.text, '**one** two three\n');
    expect(_surface(tester).focusNode.hasFocus, isTrue);
    expect(_popover, findsOne);
    // The item is lit now: the caret is in bold.
    expect(
      tester
          .widget<Material>(
            find.descendant(
              of: find.byKey(const Key('format-panel-bold')),
              matching: find.byType(Material),
            ),
          )
          .color,
      formatOnFill(ThemeData().colorScheme),
    );
    // And the paragraphs' tab has the heading strip.
    await tester.tap(find.byKey(const Key('format-panel-tab-paragraph')));
    await tester.pump();
    expect(find.byKey(const Key('format-panel-bold')), findsNothing);
    expect(find.text('H3'), findsOne);
    expect(
      tester.getSize(find.byKey(const Key('format-panel-list'))).height,
      32,
      reason: 'dense items',
    );
    await tester.tap(find.byKey(const Key('format-panel-heading_2')));
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, '## **one** two three\n');
    expect(_surface(tester).focusNode.hasFocus, isTrue);
  }, variant: _windows);

  testWidgets('Esc closes it', (tester) async {
    await _pump(tester);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();
    expect(_popover, findsOne);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(_popover, findsNothing);
    expect(_surface(tester).focusNode.hasFocus, isTrue);
  }, variant: _windows);

  testWidgets('a click away closes it, a click inside does not', (
    tester,
  ) async {
    await _pump(tester);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();

    await tester.tapAt(tester.getTopLeft(_popover) + const Offset(30, 20));
    await tester.pump();
    expect(_popover, findsOne);

    await tester.tapAt(tester.getCenter(find.byType(MarkdownSourceView)));
    await tester.pump();
    expect(_popover, findsNothing);
    expect(_surface(tester).focusNode.hasFocus, isTrue);
  }, variant: _windows);

  testWidgets('the button closes it too, and a narrow window keeps it '
      'inside', (tester) async {
    await _pump(tester, size: const Size(420, 700));
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();
    final box = tester.getRect(_popover);
    expect(box.left, greaterThanOrEqualTo(0));
    expect(box.right, lessThanOrEqualTo(420));

    await tester.tap(_button);
    await tester.pump();
    expect(_popover, findsNothing);
  }, variant: _windows);

  testWidgets("the note's handle opens and closes it, the palette's way", (
    tester,
  ) async {
    await _pump(tester);
    await _focus(tester);
    (_key.currentState! as NoteViewHandle).toggleFormatPanel();
    await tester.pump();
    expect(_popover, findsOne);
    (_key.currentState! as NoteViewHandle).toggleFormatPanel();
    await tester.pump();
    expect(_popover, findsNothing);
  }, variant: _windows);

  testWidgets("Ctrl+. is the panel's key, on a Mac too, and nothing else "
      'ships on it', (tester) async {
    const ctrlPeriod = SingleActivator(
      LogicalKeyboardKey.period,
      control: true,
    );
    final keys = KeyMap.defaultOf(AppCommand.formatPanel)!;
    expect(KeyMap.sameKeys(keys, ctrlPeriod), isTrue);
    expect(KeyMap.defaults.commandsOn(ctrlPeriod), [AppCommand.formatPanel]);
    // The palette lists it by the panel's name.
    expect(appCommandLabel(AppCommand.formatPanel), 'Format panel');
  }, variant: TargetPlatformVariant.all());
}
