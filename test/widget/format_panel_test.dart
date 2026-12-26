// #1413, the spike: a format panel takes the soft keyboard's place without
// the note moving, and the editor keeps its focus, caret and connection.
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/editor/format_on.dart';
import 'package:niman/src/editor/toolbar.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/editor/toolbar_layout.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/format_panel_dot.dart';
import 'package:niman/src/ui/format_panel_page.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_format_panel.dart';
import 'package:niman/src/ui/note_format_panel_state.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/strings.dart';

const String _note = 'one two three\n';

/// The window: a phone, one logical pixel per physical one.
const Size _phone = Size(400, 800);

/// The tests' font has square letters, twice as wide as a real one's: at half
/// the size a label is about as wide as on a phone, for the tests of what fits.
const double _narrowType = 0.5;

NoteView _view({
  bool toolbarTop = false,
  bool library = true,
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
    // A library to copy images into: the Image tile runs.
    libraryRoot: library ? '/notes' : null,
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
  Size size = _phone,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: inset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(visualDensity: density),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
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

/// The panel open on the note's first word, the keyboard gone.
Future<void> _openPanel(WidgetTester tester) async {
  await _focus(tester);
  _surface(tester).select(const SelectionModel(anchor: 0, extent: 3));
  await tester.pump();
  await tester.tap(_button);
  await tester.pump();
  await _setInset(tester, 0);
}

Future<void> _setInset(WidgetTester tester, double inset) async {
  tester.view.viewInsets = FakeViewPadding(bottom: inset);
  await tester.pump();
}

/// Lets the keyboard's height settle: what the panel caches.
Future<void> _settle(WidgetTester tester) =>
    tester.pump(NoteFormatPanelState.settleDelay * 2);

final Finder _button = find.byKey(const Key('format-panel-button'));

/// Taps [tab] in the row, as a thumb does.
Future<void> _tab(WidgetTester tester, FormatPanelTab tab) async {
  await tester.tap(find.byKey(Key('format-panel-tab-${tab.name}')));
  await tester.pumpAndSettle();
  expect(_panel(tester).tab, tab);
}

Finder _tile(ToolbarItem item) => find.byKey(Key('format-panel-${item.id}'));

/// How much of [tab]'s page is below its foot, to scroll to.
double _below(WidgetTester tester, FormatPanelTab tab) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is FormatPanelPage && widget.tab == tab,
        ),
        matching: find.byType(Scrollable),
      ),
    )
    .position
    .maxScrollExtent;

/// Where the pages are, in tabs.
double _at(WidgetTester tester) => _panel(tester).position.value;

/// The pages, that a finger turns.
final Finder _pages = find.byKey(const Key('format-panel-pages'));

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

    await _tab(tester, FormatPanelTab.paragraph);
    expect(_tile(ToolbarItem.list).hitTestable(), findsOne);
    expect(_tile(ToolbarItem.bold).hitTestable(), findsNothing);
    final tile = tester.getSize(find.byKey(const Key('format-panel-list')));
    expect(tile.height, greaterThanOrEqualTo(48));
  });

  testWidgets('a format on at the caret is a tinted, outlined tile and says '
      'so', (tester) async {
    final handle = tester.ensureSemantics();
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);
    await _tab(tester, FormatPanelTab.paragraph);
    final list = find.byKey(const Key('format-panel-list'));
    Tristate toggled() =>
        tester.getSemantics(list).getSemanticsData().flagsCollection.isToggled;
    expect(toggled(), Tristate.isFalse);

    await tester.tap(list);
    await tester.pump();

    expect(toggled(), Tristate.isTrue);
    final material = tester.widget<Material>(
      find.descendant(of: list, matching: find.byType(Material)),
    );
    final scheme = ThemeData().colorScheme;
    expect(material.color, formatOnFill(scheme));
    expect(
      (material.shape! as RoundedRectangleBorder).side,
      BorderSide(color: scheme.primary, width: 2),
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

  test('the tabs hold the catalogue but the dialog and the tools', () {
    expect(FormatPanelTab.format.items, [
      ToolbarItem.bold,
      ToolbarItem.italic,
      ToolbarItem.strikethrough,
      ToolbarItem.underline,
      ToolbarItem.highlight,
      ToolbarItem.inlineCode,
      ToolbarItem.superscript,
      ToolbarItem.subscript,
      ToolbarItem.inlineMath,
    ]);
    expect(FormatPanelTab.paragraph.strip, [
      ToolbarItem.body,
      for (var level = 1; level <= 6; level++) ToolbarItem.headingOf(level)!,
    ]);
    expect(FormatPanelTab.paragraph.items, [
      ToolbarItem.list,
      ToolbarItem.orderedList,
      ToolbarItem.checklist,
      ToolbarItem.quote,
      ToolbarItem.outdent,
      ToolbarItem.indent,
    ]);
    expect(FormatPanelTab.insert.items, [
      ToolbarItem.link,
      ToolbarItem.image,
      ToolbarItem.embedNote,
      ToolbarItem.table,
      ToolbarItem.columns,
      ToolbarItem.diagram,
      ToolbarItem.view,
      ToolbarItem.eisenhower,
      ToolbarItem.code,
      ToolbarItem.mathBlock,
      ToolbarItem.footnote,
      ToolbarItem.rule,
    ]);
    // A fenced block is an insert, inline code a format.
    expect(FormatPanelTab.format.items, isNot(contains(ToolbarItem.code)));
    final controls = [for (final tab in FormatPanelTab.values) ...tab.controls];
    expect(controls.toSet(), {
      for (final item in ToolbarItem.values)
        if (item != ToolbarItem.heading && item != ToolbarItem.tools) item,
    });
    expect(controls.length, controls.toSet().length, reason: 'once each');
  });

  testWidgets('a tile of the Format tab wraps the selection, and so does '
      'embed a note', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300, textScale: _narrowType);
    await _openPanel(tester);

    await tester.tap(find.byKey(const Key('format-panel-inline_math')));
    await tester.pump();
    expect(
      _surface(tester).widget.buffer.text,
      r'$one$ two three'
      '\n',
    );

    _surface(tester).select(const SelectionModel(anchor: 6, extent: 9));
    await tester.tap(find.byKey(const Key('format-panel-subscript')));
    await tester.pump();
    expect(
      _surface(tester).widget.buffer.text,
      r'$one$ <sub>two</sub> three'
      '\n',
    );

    await _tab(tester, FormatPanelTab.insert);
    _surface(tester).select(const SelectionModel(anchor: 0, extent: 0));
    await tester.tap(find.byKey(const Key('format-panel-embed_note')));
    await tester.pump();
    expect(
      _surface(tester).widget.buffer.text,
      startsWith('![[]]'),
      reason: 'the caret inside the pair, as the link button leaves it',
    );
    expect(_surface(tester).selection.extent, 3);
  });

  testWidgets(
    'the Insert tab holds its twelve tiles, and a block insert runs',
    (tester) async {
      _recordTextInput();
      await _pump(tester, inset: 300, textScale: _narrowType);
      await _openPanel(tester);
      await _tab(tester, FormatPanelTab.insert);
      for (final item in FormatPanelTab.insert.items) {
        expect(
          find.byKey(Key('format-panel-${item.id}')),
          findsOne,
          reason: item.id,
        );
      }

      await tester.tap(find.byKey(const Key('format-panel-rule')));
      await tester.pump();

      expect(_surface(tester).widget.buffer.text, contains('---'));
      expect(_panel(tester).isOpen, isTrue);
    },
  );

  testWidgets("the heading strip lights the caret's level, and a tap sets "
      'it', (tester) async {
    final handle = tester.ensureSemantics();
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _openPanel(tester);
    await _tab(tester, FormatPanelTab.paragraph);
    Tristate toggled(ToolbarItem item) => tester
        .getSemantics(find.byKey(Key('format-panel-${item.id}')))
        .getSemanticsData()
        .flagsCollection
        .isToggled;
    // Body and the six levels, in one row.
    final strip = [
      for (final item in FormatPanelTab.paragraph.strip)
        tester.getTopLeft(find.byKey(Key('format-panel-${item.id}'))).dy,
    ];
    expect(strip.toSet(), hasLength(1));
    expect(find.text('H1'), findsOne);
    expect(find.text('H6'), findsOne);
    expect(
      tester.getSize(find.byKey(const Key('format-panel-body'))).width,
      greaterThan(
        tester.getSize(find.byKey(const Key('format-panel-heading_1'))).width,
      ),
    );
    expect(toggled(ToolbarItem.body), Tristate.isTrue);
    expect(toggled(ToolbarItem.heading2), Tristate.isFalse);

    await tester.tap(find.byKey(const Key('format-panel-heading_2')));
    await tester.pump();

    expect(_surface(tester).widget.buffer.text, '## one two three\n');
    expect(toggled(ToolbarItem.heading2), Tristate.isTrue);
    expect(toggled(ToolbarItem.body), Tristate.isFalse);
    expect(_surface(tester).focusNode.hasFocus, isTrue);

    await tester.tap(find.byKey(const Key('format-panel-heading_3')));
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, '### one two three\n');
    expect(toggled(ToolbarItem.heading3), Tristate.isTrue);
    expect(toggled(ToolbarItem.heading2), Tristate.isFalse);

    await tester.tap(find.byKey(const Key('format-panel-body')));
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, 'one two three\n');
    expect(toggled(ToolbarItem.body), Tristate.isTrue);
    handle.dispose();
  });

  testWidgets('every tab fits a 412 x 915 phone with a 300 dp panel without '
      'scrolling', (tester) async {
    _recordTextInput();
    await _pump(
      tester,
      inset: 300,
      textScale: _narrowType,
      size: const Size(412, 915),
    );
    await _openPanel(tester);
    expect(_panel(tester).height, 300);
    for (final tab in FormatPanelTab.values) {
      await _tab(tester, tab);
      expect(_below(tester, tab), 0, reason: tab.name);
      for (final item in tab.controls) {
        expect(
          tester.getRect(find.byKey(Key('format-panel-${item.id}'))).bottom,
          lessThanOrEqualTo(
            tester.getRect(find.byKey(const Key('format-panel'))).bottom,
          ),
          reason: item.id,
        );
      }
    }
  });

  testWidgets('at a large text size a tab scrolls instead of clipping', (
    tester,
  ) async {
    _recordTextInput();
    await _pump(tester, inset: 300, textScale: 2, size: const Size(412, 915));
    await _openPanel(tester);
    await _tab(tester, FormatPanelTab.insert);
    expect(_below(tester, FormatPanelTab.insert), greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the touch row is 48 dp tall with the keyboard up and with the '
      'panel open, and its icons stay 20', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _focus(tester);
    final bar = find.byType(EditorToolbar);
    expect(tester.getSize(bar).height, kMinInteractiveDimension);
    expect(
      tester.getSize(find.byKey(const Key('toolbar-bold'))).height,
      kMinInteractiveDimension,
      reason: 'a button is the whole row',
    );
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byKey(const Key('toolbar-bold')),
              matching: find.byType(Icon),
            ),
          )
          .height,
      20,
    );

    await tester.tap(_button);
    await tester.pump();
    await _setInset(tester, 0);

    expect(tester.getSize(bar).height, kMinInteractiveDimension);
    expect(
      tester.getSize(find.byKey(const Key('format-panel-button'))).height,
      kMinInteractiveDimension,
    );
    for (final tab in FormatPanelTab.values) {
      expect(
        tester.getSize(find.byKey(Key('format-panel-tab-${tab.name}'))).height,
        kMinInteractiveDimension,
        reason: tab.name,
      );
    }
  });

  testWidgets('the tabs share the room between undo and the panel button, '
      'a long language included, and every one can be tapped', (tester) async {
    AppLanguages.choice = AppLanguage.italian;
    addTearDown(() => AppLanguages.choice = AppLanguage.system);
    _recordTextInput();
    await _pump(tester, inset: 300, size: const Size(360, 780));
    await _openPanel(tester);
    // Formato, Paragrafo, Inserisci.
    expect(find.text('Paragrafo').hitTestable(), findsOne);

    final rects = {
      for (final tab in FormatPanelTab.values)
        tab: tester.getRect(find.byKey(Key('format-panel-tab-${tab.name}'))),
    };
    final redo = tester.getRect(find.byKey(const Key('toolbar-redo')));
    final button = tester.getRect(find.byKey(const Key('format-panel-button')));
    expect(rects[FormatPanelTab.format]!.left, greaterThan(redo.right));
    expect(rects[FormatPanelTab.insert]!.right, lessThanOrEqualTo(button.left));
    final widths = {for (final rect in rects.values) rect.width.round()};
    expect(widths, hasLength(1), reason: 'equal shares');
    expect(
      tester.getRect(find.text('Paragrafo').hitTestable()).width,
      lessThanOrEqualTo(rects[FormatPanelTab.paragraph]!.width),
      reason: 'the label is scaled to its share',
    );

    for (final tab in FormatPanelTab.values.reversed) {
      await _tab(tester, tab);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets("the panel's key opens and closes it with the editor focused, "
      'and does nothing without', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    void toggle() => (tester.state(find.byType(NoteView)) as NoteViewHandle)
        .toggleFormatPanel();

    toggle();
    await tester.pump();
    expect(_panel(tester).isOpen, isFalse, reason: 'no focus, no panel');

    await _focus(tester);
    toggle();
    await tester.pump();
    expect(_panel(tester).isOpen, isTrue);

    toggle();
    await tester.pump();
    expect(_panel(tester).isOpen, isFalse);
  });

  testWidgets('a swipe turns to the next section, the tabs with it, and the '
      'editor keeps its focus', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _openPanel(tester);
    await tester.pumpAndSettle();
    expect(_at(tester), 0);

    // Under the finger the pages are half way, and the tab is still the first.
    final finger = await tester.startGesture(tester.getCenter(_pages));
    await finger.moveBy(const Offset(-30, 0));
    await finger.moveBy(const Offset(-150, 0));
    await tester.pump();
    expect(_at(tester), inExclusiveRange(0.2, 0.8));
    expect(_panel(tester).tab, FormatPanelTab.format);
    await finger.moveBy(const Offset(-60, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(_at(tester), 1);
    expect(_panel(tester).tab, FormatPanelTab.paragraph);
    expect(_tile(ToolbarItem.list).hitTestable(), findsOne);

    // A flick is one section, however hard.
    await tester.fling(_pages, const Offset(60, 0), 4000);
    await tester.pumpAndSettle();
    expect(_panel(tester).tab, FormatPanelTab.format);
    // Before the first there is nothing, and it does not go round.
    await tester.fling(_pages, const Offset(200, 0), 2000);
    await tester.pumpAndSettle();
    expect(_at(tester), 0);
    expect(_panel(tester).tab, FormatPanelTab.format);

    expect(_surface(tester).focusNode.hasFocus, isTrue);
    expect(_panel(tester).isOpen, isTrue);
  });

  testWidgets("the next section's edge shows, and a tap on it turns to it "
      'without running what is there', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _openPanel(tester);
    await tester.pumpAndSettle();
    final panel = tester.getRect(find.byKey(const Key('format-panel')));
    final next = tester.getRect(_tile(ToolbarItem.body));
    expect(next.left, lessThan(panel.right - 16));

    await tester.tapAt(Offset(panel.right - 6, next.center.dy));
    await tester.pumpAndSettle();

    expect(_panel(tester).tab, FormatPanelTab.paragraph);
    expect(_surface(tester).widget.buffer.text, _note);
  });

  testWidgets('with reduced motion a tab brings its section at once', (
    tester,
  ) async {
    _recordTextInput();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, inset: 300);
    await _openPanel(tester);
    await tester.tap(find.byKey(const Key('format-panel-tab-insert')));
    await tester.pump();
    expect(_at(tester), 2);
  });

  testWidgets("a drag from the screen's edge is the system's, and turns "
      'nothing', (tester) async {
    _recordTextInput();
    tester.view.systemGestureInsets = const FakeViewPadding(
      left: 24,
      right: 24,
    );
    await _pump(tester, inset: 300);
    await _openPanel(tester);
    await _tab(tester, FormatPanelTab.paragraph);
    final panel = tester.getRect(find.byKey(const Key('format-panel')));

    await tester.dragFrom(
      Offset(panel.left + 4, panel.center.dy),
      const Offset(300, 0),
    );
    await tester.pumpAndSettle();
    expect(_at(tester), 1);

    await tester.dragFrom(
      Offset(panel.left + 40, panel.center.dy),
      const Offset(300, 0),
    );
    await tester.pumpAndSettle();
    expect(_at(tester), 0);
  });

  testWidgets('a section with a format on has a dot on its tab, body text '
      'aside', (tester) async {
    _recordTextInput();
    await _pump(tester, inset: 300);
    await _openPanel(tester);
    bool lit(FormatPanelTab tab) => tester
        .widget<FormatPanelDot>(
          find.descendant(
            of: find.byKey(Key('format-panel-tab-${tab.name}')),
            matching: find.byType(FormatPanelDot),
          ),
        )
        .lit;
    expect(FormatPanelTab.values.where(lit), isEmpty);

    await tester.tap(_tile(ToolbarItem.bold));
    await tester.pump();
    expect(FormatPanelTab.values.where(lit), [FormatPanelTab.format]);

    await _tab(tester, FormatPanelTab.paragraph);
    await tester.tap(_tile(ToolbarItem.heading2));
    await tester.pump();
    expect(lit(FormatPanelTab.paragraph), isTrue);
  });

  testWidgets('outside a library Image keeps its place, greyed, and says '
      'why', (tester) async {
    final handle = tester.ensureSemantics();
    _recordTextInput();
    await _pump(tester, inset: 300, view: _view(library: false));
    await _openPanel(tester);
    await _tab(tester, FormatPanelTab.insert);
    final image = _tile(ToolbarItem.image);
    expect(
      tester.getSemantics(image).getSemanticsData().flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    // Second in its row, as ever.
    expect(
      tester.getTopLeft(image).dx,
      greaterThan(tester.getTopLeft(_tile(ToolbarItem.link)).dx),
    );

    await tester.tap(image);
    await tester.pump();
    expect(find.text(AppStrings.formatPanelNoImage), findsOne);
    await tester.tap(_tile(ToolbarItem.view));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.formatPanelNoView), findsOne);
    expect(_surface(tester).widget.buffer.text, _note);
    expect(_panel(tester).isOpen, isTrue);
    handle.dispose();
  });

  testWidgets("the panel's button stands where the pilcrow stood", (
    tester,
  ) async {
    _recordTextInput();
    // The faults this holds off showed on a phone on its side most of all.
    await _pump(tester, inset: 200, size: const Size(844, 390));
    await _focus(tester);
    final closed = tester.getRect(_button);
    await tester.tap(_button);
    await tester.pump();
    expect(tester.getRect(_button), closed);
    final tab = tester.getRect(
      find.byKey(const Key('format-panel-tab-insert')),
    );
    expect(closed.left - tab.right, lessThan(16), reason: 'no empty room');
  });

  testWidgets('a panel wide enough has the three sections side by side, '
      'and no tabs', (tester) async {
    _recordTextInput();
    await _pump(
      tester,
      inset: 340,
      textScale: _narrowType,
      size: const Size(1000, 1200),
    );
    await _openPanel(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('format-panel-tab-format')), findsNothing);
    expect(_pages, findsNothing);
    for (final tab in FormatPanelTab.values) {
      expect(find.text(tab.label), findsOne);
      for (final item in tab.controls) {
        expect(_tile(item).hitTestable(), findsOne, reason: item.id);
      }
    }
    await tester.tap(_tile(ToolbarItem.rule));
    await tester.pump();
    expect(_surface(tester).widget.buffer.text, contains('---'));
  });
}
