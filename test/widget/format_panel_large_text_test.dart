// #1413, design B-4: at a large text scale the format panel never clips. The
// heading strip wraps (Body takes a row, H1 to H6 two rows of three) where
// its labels do not fit one row, and the page scrolls where the tiles do not
// fit the keyboard's height.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/format_panel_tab.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';

final Finder _button = find.byKey(const Key('format-panel-button'));

/// The note in a window [width] dp wide, its text [scale] times the usual,
/// with a keyboard 300 dp tall under it on a phone.
Future<void> _pump(
  WidgetTester tester, {
  required double scale,
  double width = 412,
  bool dense = false,
}) async {
  tester.view.physicalSize = Size(width, dense ? 900 : 800);
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: dense ? 0 : 300);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        visualDensity: dense ? VisualDensity.compact : VisualDensity.standard,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: NoteView(
          path: '/notes/a.md',
          options: const NoteEditorOptions(
            showLineNumbers: false,
            autofocusEditor: false,
          ),
          toolbarTop: dense,
          services: NoteServices(
            libraryRoot: '/notes',
            readNote: (_) async => 'one two three\n',
            writeNote: (_, _) async {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  tester
      .state<MarkdownSourceViewState>(find.byType(MarkdownSourceView))
      .focusNode
      .requestFocus();
  await tester.pumpAndSettle();
}

/// Opens the panel on its Paragraph tab: the keyboard goes, the panel stays.
Future<void> _openParagraph(WidgetTester tester, {required bool dense}) async {
  await tester.tap(_button);
  await tester.pump();
  if (!dense) {
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pump();
  }
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('format-panel-tab-${'paragraph'}')));
  await tester.pumpAndSettle();
}

Finder _cell(ToolbarItem item) => find.byKey(Key('format-panel-${item.id}'));

/// Scrolls the page [cell] is on, up or down, until it shows. The pages
/// themselves stay: they are turned, not scrolled to a tile.
Future<void> _scrollTo(WidgetTester tester, Finder cell) async {
  await Scrollable.of(tester.element(cell)).position
      .ensureVisible(tester.renderObject(cell));
  await tester.pumpAndSettle();
}

final List<ToolbarItem> _strip = FormatPanelTab.paragraph.strip;

void main() {
  testWidgets('at the usual size the strip is one row', (tester) async {
    await _pump(tester, scale: 1);
    await _openParagraph(tester, dense: false);
    expect(tester.takeException(), isNull);
    expect({
      for (final item in _strip) tester.getTopLeft(_cell(item)).dy,
    }, hasLength(1));
  });

  testWidgets('at 1.6x Body takes a row and H1 to H6 wrap into two of three', (
    tester,
  ) async {
    await _pump(tester, scale: 1.6);
    await _openParagraph(tester, dense: false);
    expect(tester.takeException(), isNull);

    double top(ToolbarItem item) => tester.getTopLeft(_cell(item)).dy;
    final levels = _strip.where((item) => item.headingLevel != null).toList();
    expect(levels, hasLength(6));
    expect(
      tester.getSize(_cell(ToolbarItem.body)).width,
      greaterThan(300),
      reason: 'Body has the width to itself',
    );
    expect(top(levels[0]), greaterThan(top(ToolbarItem.body)));
    expect(top(levels[1]), top(levels[0]));
    expect(top(levels[2]), top(levels[0]));
    expect(top(levels[3]), greaterThan(top(levels[0])));
    expect(top(levels[4]), top(levels[3]));
    expect(top(levels[5]), top(levels[3]));
    expect(
      tester.getTopLeft(_cell(levels[3])).dx,
      tester.getTopLeft(_cell(levels[0])).dx,
      reason: 'the rows line up',
    );
    for (final item in _strip) {
      expect(tester.getSize(_cell(item)).height, greaterThanOrEqualTo(52));
    }
  });

  testWidgets('every heading cell can be reached by scrolling, and tapped', (
    tester,
  ) async {
    await _pump(tester, scale: 1.6);
    await _openParagraph(tester, dense: false);
    for (final item in _strip) {
      await _scrollTo(tester, _cell(item));
      expect(_cell(item).hitTestable(), findsOne, reason: item.id);
    }
    // The tiles under the strip are there to scroll to as well.
    for (final item in FormatPanelTab.paragraph.items) {
      final tile = _cell(item);
      await _scrollTo(tester, tile);
      expect(tile.hitTestable(), findsOne, reason: item.id);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the popover wraps its strip in a narrow window', (tester) async {
    await _pump(tester, scale: 1.6, width: 320, dense: true);
    await _openParagraph(tester, dense: true);
    expect(tester.takeException(), isNull);
    double top(ToolbarItem item) => tester.getTopLeft(_cell(item)).dy;
    expect(top(ToolbarItem.heading1), greaterThan(top(ToolbarItem.body)));
    expect(top(ToolbarItem.heading4), greaterThan(top(ToolbarItem.heading1)));
    for (final item in _strip) {
      expect(_cell(item).hitTestable(), findsOne, reason: item.id);
    }
  });

  testWidgets('no tab clips at 1.6x: each control scrolls into reach', (
    tester,
  ) async {
    await _pump(tester, scale: 1.6);
    await _openParagraph(tester, dense: false);
    for (final tab in FormatPanelTab.values) {
      await tester.tap(find.byKey(Key('format-panel-tab-${tab.name}')));
      await tester.pumpAndSettle();
      for (final item in tab.controls) {
        final cell = _cell(item);
        await _scrollTo(tester, cell);
        expect(cell.hitTestable(), findsOne, reason: '${tab.name} ${item.id}');
      }
    }
    expect(tester.takeException(), isNull);
  });
}
