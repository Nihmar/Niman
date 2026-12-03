// #1413: the toolbar's buttons are named and say on or off to a screen
// reader, not only by their tooltip and their fill. A button that only runs
// (an indent, an insert) has no state to report, as the panel's tiles.
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/toolbar_item.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/strings.dart';

/// A note with a word to put in bold, in a window of [size]: [dense] is the
/// desktop's bar, at the top and compact; the other is a phone's row.
Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required bool dense,
  double inset = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: inset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        visualDensity: dense ? VisualDensity.compact : VisualDensity.standard,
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
  final surface = tester.state<MarkdownSourceViewState>(
    find.byType(MarkdownSourceView),
  );
  surface.focusNode.requestFocus();
  await tester.pumpAndSettle();
  surface.select(const SelectionModel(anchor: 0, extent: 3));
  await tester.pump();
}

SemanticsData _data(WidgetTester tester, ToolbarItem item) =>
    tester.getSemantics(find.byKey(item.widgetKey)).getSemanticsData();

Tristate _toggled(WidgetTester tester, ToolbarItem item) =>
    _data(tester, item).flagsCollection.isToggled;

void main() {
  for (final (name, size, dense, inset) in [
    ('touch row', const Size(400, 800), false, 300.0),
    ('dense bar', const Size(1280, 800), true, 0.0),
  ]) {
    group(name, () {
      testWidgets('a button is named without its keys and is a button', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, size: size, dense: dense, inset: inset);
        final bold = _data(tester, ToolbarItem.bold);
        expect(bold.label, ToolbarItem.bold.label);
        expect(bold.flagsCollection.isButton, isTrue);
        expect(bold.hasAction(SemanticsAction.tap), isTrue);
        final undo = tester
            .getSemantics(find.byKey(const Key('toolbar-undo')))
            .getSemanticsData();
        expect(undo.label, AppStrings.shortcutUndo);
        expect(undo.flagsCollection.isToggled, Tristate.none);
        handle.dispose();
      });

      testWidgets('a format says on or off, and follows the caret', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, size: size, dense: dense, inset: inset);
        expect(_toggled(tester, ToolbarItem.bold), Tristate.isFalse);
        expect(_toggled(tester, ToolbarItem.link), Tristate.isFalse);

        await tester.tap(find.byKey(ToolbarItem.bold.widgetKey));
        await tester.pump();

        expect(_toggled(tester, ToolbarItem.bold), Tristate.isTrue);
        expect(_toggled(tester, ToolbarItem.italic), Tristate.isFalse);
        handle.dispose();
      });

      testWidgets('a button that only runs carries no state', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, size: size, dense: dense, inset: inset);
        for (final item in [
          ToolbarItem.indent,
          ToolbarItem.outdent,
          ToolbarItem.image,
          ToolbarItem.table,
        ]) {
          expect(_toggled(tester, item), Tristate.none, reason: item.id);
          expect(_data(tester, item).label, item.label, reason: item.id);
        }
        handle.dispose();
      });
    });
  }
}
