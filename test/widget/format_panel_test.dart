// #1413, the spike: a format panel takes the soft keyboard's place without
// the note moving, and the editor keeps its focus, caret and connection.
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/editor/toolbar_layout.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_format_panel.dart';
import 'package:niman/src/ui/note_format_panel_state.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';

const String _note = 'one two three\n';

/// The window: a phone, one logical pixel per physical one.
const Size _phone = Size(400, 800);

NoteView _view({
  bool toolbarTop = false,
  ToolbarLayout layout = ToolbarLayout.defaults,
}) => NoteView(
  path: '/notes/a.md',
  options: NoteEditorOptions(
    showLineNumbers: false,
    autofocusEditor: false,
    toolbarLayout: layout,
  ),
  toolbarTop: toolbarTop,
  services: NoteServices(
    readNote: (_) async => _note,
    writeNote: (_, _) async {},
  ),
);

/// Records the calls on the text input channel, answering none of them.
List<String> _recordTextInput() {
  final calls = <String>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.textInput, (call) async {
        calls.add(call.method);
        return null;
      });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.textInput, null),
  );
  return calls;
}

/// A phone's window, with the keyboard [inset] tall, and the note in it, on
/// a shell with a [bottomBar] under the body when one is given.
Future<void> _pump(
  WidgetTester tester, {
  double inset = 0,
  Widget? bottomBar,
  NoteView? view,
  VisualDensity density = VisualDensity.standard,
}) async {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: inset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(visualDensity: density),
      home: Scaffold(body: view ?? _view(), bottomNavigationBar: bottomBar),
    ),
  );
  await tester.pumpAndSettle();
}

MarkdownSourceViewState _surface(WidgetTester tester) =>
    tester.state<MarkdownSourceViewState>(find.byType(MarkdownSourceView));

NoteFormatPanelState _panel(WidgetTester tester) =>
    tester.widget<NoteFormatPanel>(find.byType(NoteFormatPanel)).state;

/// The caret in the editor, which brings the toolbar up.
Future<void> _focus(WidgetTester tester) async {
  _surface(tester).focusNode.requestFocus();
  await tester.pumpAndSettle();
}

Future<void> _setInset(WidgetTester tester, double inset) async {
  tester.view.viewInsets = FakeViewPadding(bottom: inset);
  await tester.pump();
}

/// Lets the keyboard's height settle: what the panel caches.
Future<void> _settle(WidgetTester tester) =>
    tester.pump(NoteFormatPanelState.settleDelay * 2);

final Finder _button = find.byKey(const Key('format-panel-button'));

/// Where the toolbar row is: what must not move.
double _rowTop(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(const Key('toolbar-undo'))).dy;

void main() {
  testWidgets('open: the keyboard goes, the focus, the caret and the '
      'connection stay, the tabs show', (tester) async {
    final calls = _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    _surface(tester).select(const SelectionModel(anchor: 4, extent: 7));
    await tester.pump();
    expect(_button, findsOne);
    expect(find.byKey(const Key('format-panel-tab-format')), findsNothing);

    await tester.tap(_button);
    await tester.pump();

    expect(calls, contains('TextInput.hide'));
    expect(calls, isNot(contains('TextInput.clearClient')));
    final surface = _surface(tester);
    expect(surface.focusNode.hasFocus, isTrue);
    expect(surface.isKeyboardAttached, isTrue);
    expect(surface.selection, const SelectionModel(anchor: 4, extent: 7));
    expect(_panel(tester).isOpen, isTrue);
    for (final tab in FormatPanelTab.values) {
      expect(find.byKey(Key('format-panel-tab-${tab.name}')), findsOne);
    }
    // The row keeps undo and redo and gives its formats up to the panel.
    expect(find.byKey(const Key('toolbar-undo')), findsOne);
    expect(find.byKey(const Key('toolbar-bold')), findsNothing);
    expect(find.byTooltip('Back to the keyboard'), findsOne);
  });

  testWidgets('the note does not jump while the keyboard gives way to the '
      'panel, nor when it comes back', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    await _settle(tester);
    final top = _rowTop(tester);
    final note = tester.getRect(find.byType(MarkdownSourceView));

    await tester.tap(_button);
    await tester.pump();
    expect(_rowTop(tester), closeTo(top, 0.5), reason: 'start');

    // The keyboard slides down.
    for (final inset in [240.0, 150.0, 60.0, 0.0]) {
      await _setInset(tester, inset);
      expect(_rowTop(tester), closeTo(top, 0.5), reason: 'inset $inset');
      expect(
        tester.getRect(find.byType(MarkdownSourceView)).bottom,
        closeTo(note.bottom, 0.5),
        reason: 'the note at inset $inset',
      );
    }
    expect(find.byKey(const Key('format-panel')), findsOne);

    // And back: the panel is the keyboard's remainder, and goes with it.
    for (final inset in [90.0, 200.0, 300.0]) {
      await _setInset(tester, inset);
      expect(_rowTop(tester), closeTo(top, 0.5), reason: 'inset $inset');
    }
    await _settle(tester);
    expect(_panel(tester).isOpen, isFalse);
    expect(find.byKey(const Key('format-panel')), findsNothing);
    expect(_rowTop(tester), closeTo(top, 0.5), reason: 'end');
  });

  testWidgets('a shell with a bar under the note: the note still does not '
      'jump', (tester) async {
    _recordTextInput();
    const bar = SizedBox(key: Key('bar'), height: 80);
    await _pump(tester, inset: 300, bottomBar: bar);
    await _focus(tester);
    await _settle(tester);
    final top = _rowTop(tester);
    await tester.tap(_button);
    await tester.pump();

    // The panel does not know the bar until the keyboard is out of the way
    // of it: it is measured the moment the inset is, and from then on it is
    // right. The keyboard comes down in steps, as the platform animates it.
    for (final inset in [200.0, 120.0, 70.0, 40.0, 0.0]) {
      await _setInset(tester, inset);
      await tester.pump();
      if (inset < 80) {
        expect(_rowTop(tester), closeTo(top, 0.5), reason: 'inset $inset');
      }
    }
    expect(_rowTop(tester), closeTo(top, 0.5), reason: 'end');
  });

  testWidgets('no keyboard measured: the panel opens at its default height', (
    tester,
  ) async {
    _recordTextInput();
    await _pump(tester);
    await _focus(tester);
    final state = _panel(tester);
    expect(state.cachedHeight, isNull);

    await tester.tap(_button);
    await tester.pump();

    // 40% of 800, kept between 240 and 360.
    expect(state.height, 320);
    expect(state.visibleHeight, 320);
    expect(tester.getSize(find.byKey(const Key('format-panel'))).height, 320);
  });

  testWidgets('the keyboard height is kept for next time, by orientation', (
    tester,
  ) async {
    _recordTextInput();
    await _pump(tester, inset: 280);
    await _focus(tester);
    await _settle(tester);
    final state = _panel(tester);
    expect(state.cachedHeight, 280);

    // Put away with Back: the keyboard is gone, the focus stays, and the
    // panel opens as tall as the keyboard was.
    await _setInset(tester, 0);
    await _settle(tester);
    expect(state.cachedHeight, 280);
    await tester.tap(_button);
    await tester.pump();
    expect(state.height, 280);

    // The other way round has no keyboard of its own yet.
    state.close();
    await tester.pump();
    tester.view.physicalSize = const Size(800, 400);
    await tester.pump();
    expect(state.cachedHeight, isNull);
  });

  testWidgets('the keyboard button closes the panel and asks for the '
      'keyboard', (tester) async {
    final calls = _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);
    calls.clear();

    await tester.tap(_button);
    await tester.pump();

    expect(_panel(tester).isOpen, isFalse);
    expect(calls, contains('TextInput.show'));
    expect(find.byKey(const Key('toolbar-bold')), findsOne, reason: 'the row');
    expect(find.byTooltip('Format panel'), findsOne);
    // A hardware keyboard raises none: the panel does not hang on.
    await _settle(tester);
    expect(find.byKey(const Key('format-panel')), findsNothing);
  });

  testWidgets('a tap in the note brings the keyboard back and closes the '
      'panel', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);
    expect(_panel(tester).isOpen, isTrue);

    await _setInset(tester, 40);

    expect(_panel(tester).isOpen, isFalse);
    await _setInset(tester, 300);
    await _settle(tester);
    expect(find.byKey(const Key('format-panel')), findsNothing);
  });

  testWidgets('the note losing its focus closes the panel', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);

    _surface(tester).focusNode.unfocus();
    await tester.pump();

    expect(_panel(tester).isOpen, isFalse);
    expect(find.byKey(const Key('format-panel')), findsNothing);
  });

  testWidgets('a tile applies its command, takes no focus and leaves the '
      'panel open', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    _surface(tester).select(const SelectionModel(anchor: 0, extent: 3));
    await tester.pump();
    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);

    await tester.tap(find.byKey(const Key('format-panel-bold')));
    await tester.pump();

    expect(_surface(tester).widget.buffer.text, '**one** two three\n');
    expect(_surface(tester).focusNode.hasFocus, isTrue);
    expect(_panel(tester).isOpen, isTrue);

    await tester.tap(find.byKey(const Key('format-panel-tab-paragraph')));
    await tester.pump();
    expect(find.byKey(const Key('format-panel-list')), findsOne);
    expect(find.byKey(const Key('format-panel-bold')), findsNothing);
    final tile = tester.getSize(find.byKey(const Key('format-panel-list')));
    expect(tile.height, greaterThanOrEqualTo(48));
  });

  testWidgets('a format on at the caret is a filled tile and says so', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);
    await tester.tap(find.byKey(const Key('format-panel-tab-paragraph')));
    await tester.pump();
    final list = find.byKey(const Key('format-panel-list'));
    Tristate toggled() =>
        tester.getSemantics(list).getSemanticsData().flagsCollection.isToggled;
    expect(toggled(), Tristate.isFalse);

    await tester.tap(list);
    await tester.pump();

    expect(toggled(), Tristate.isTrue);
    expect(
      tester
          .widget<Material>(
            find.descendant(of: list, matching: find.byType(Material)),
          )
          .color,
      ThemeData().colorScheme.primaryContainer,
    );
    handle.dispose();
  });

  testWidgets('what the user hid from the row is still in the panel', (
    tester,
  ) async {
    _recordTextInput();
    await _pump(
      tester,
      inset: 300,
      view: _view(
        layout: ToolbarLayout.defaults.withVisible(
          ToolbarItem.bold,
          visible: false,
        ),
      ),
    );
    await _focus(tester);
    expect(find.byKey(const Key('toolbar-bold')), findsNothing);
    expect(find.byKey(const Key('toolbar-italic')), findsOne);

    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);

    expect(find.byKey(const Key('format-panel-bold')), findsOne);
  });

  test('the tabs hold every item of the catalogue, once', () {
    // A fenced block is an insert.
    expect(FormatPanelTab.insert.items, contains(ToolbarItem.code));
    expect(FormatPanelTab.format.items, isNot(contains(ToolbarItem.code)));
    final items = [for (final tab in FormatPanelTab.values) ...tab.items];
    expect(items.toSet(), ToolbarItem.values.toSet());
    expect(items.length, ToolbarItem.values.length);
  });

  testWidgets('a desktop has no panel button', (tester) async {
    await _pump(
      tester,
      view: _view(toolbarTop: true),
      density: VisualDensity.compact,
    );
    expect(find.byKey(const Key('toolbar-undo')), findsOne);
    expect(_button, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
