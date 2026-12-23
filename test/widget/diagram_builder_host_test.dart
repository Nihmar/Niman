// The builder's host (#1415): a full-screen page on a phone, a dialog on
// the desktop with the Mermaid text under the preview, and how it is left.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/add_button.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

const List<DiagramKind> _builders = [
  DiagramKind.pie,
  DiagramKind.flowchart,
  DiagramKind.sequence,
];

void main() {
  testWidgets('on a phone it is a page of its own, the drawing first, with '
      'Insert on top and no text', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart, size: phoneSize);
    expect(_key('diagram-builder-dialog'), findsNothing);
    expect(find.byType(AppBar), findsOne);
    expect(find.text('New flowchart'), findsOne);
    expect(_key('builder-insert'), findsOne);
    expect(_key('builder-close'), findsOne);
    expect(_key('builder-mermaid-text'), findsNothing);
    expect(_key('builder-preview-canvas'), findsOne);
  });

  testWidgets('on the desktop it is a dialog: form left, preview right, the '
      'text under it, read-only', (tester) async {
    await openBuilder(tester, DiagramKind.sequence);
    expect(_key('diagram-builder-dialog'), findsOne);
    expect(tester.getSize(_key('diagram-builder-body')), const Size(1100, 760));
    final form = tester.getCenter(_key('sequence-items'));
    final preview = tester.getCenter(_key('builder-preview-canvas'));
    final text = tester.getCenter(_key('builder-mermaid-text'));
    expect(form.dx, lessThan(preview.dx));
    expect(text.dy, greaterThan(preview.dy));
    expect(text.dx, greaterThan(form.dx));
    final field = tester.widget<SelectableText>(_key('builder-mermaid-text'));
    expect(field.data, startsWith('sequenceDiagram'));
    expect(field.style!.fontFamily, 'monospace');
    expect(
      find.byType(TextField).evaluate().where((e) {
        return (e.widget as TextField).readOnly;
      }),
      isEmpty,
    );
  });

  testWidgets('the preview has a short summary for a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openBuilder(tester, DiagramKind.flowchart);
    expect(find.bySemanticsLabel('Flowchart. Steps: 3. Arrows: 3.'), findsOne);
    handle.dispose();
  });

  testWidgets('Insert is off while the draft is not complete', (tester) async {
    await openBuilder(tester, DiagramKind.pie);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
    }
    expect(
      tester.widget<FilledButton>(_key('builder-insert')).onPressed,
      isNull,
    );
  });

  testWidgets('closing with nothing changed just closes', (tester) async {
    final answers = await openBuilder(tester, DiagramKind.pie);
    await tester.tap(_key('builder-close'));
    await tester.pumpAndSettle();
    expect(_key('diagram-builder-dialog'), findsNothing);
    expect(answers, [null]);
  });

  testWidgets('closing with changes asks first; Keep editing stays', (
    tester,
  ) async {
    final answers = await openBuilder(tester, DiagramKind.pie);
    await tester.enterText(_key('slice-label-0'), 'Birds');
    await tester.pump();
    await tester.tap(_key('builder-close'));
    await tester.pumpAndSettle();
    expect(find.text('Discard this diagram?'), findsOne);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(_key('diagram-builder-dialog'), findsOne);
    expect(answers, isEmpty);

    await tester.tap(_key('builder-close'));
    await tester.pumpAndSettle();
    await tester.tap(_key('builder-discard'));
    await tester.pumpAndSettle();
    expect(_key('diagram-builder-dialog'), findsNothing);
    expect(answers, [null]);
  });

  testWidgets('Esc with changes asks, on the desktop', (tester) async {
    await openBuilder(tester, DiagramKind.flowchart);
    await tester.tap(_key('flowchart-add-step'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Discard this diagram?'), findsOne);
  });

  testWidgets('the system Back with changes asks, on a phone', (tester) async {
    final answers = await openBuilder(
      tester,
      DiagramKind.flowchart,
      size: phoneSize,
    );
    await showList(tester);
    await tester.tap(_key('flowchart-add-step'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard this diagram?'), findsOne);
    await tester.tap(_key('builder-discard'));
    await tester.pumpAndSettle();
    expect(answers, [null]);
    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('Ctrl+Enter inserts, on the desktop', (tester) async {
    final answers = await openBuilder(tester, DiagramKind.pie);
    await tester.enterText(_key('slice-label-0'), 'Birds');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(answers.single, contains('Birds'));
    expect(_key('diagram-builder-dialog'), findsNothing);
  });

  group('undo and redo', () {
    IconButton button(WidgetTester tester, String key) =>
        tester.widget<IconButton>(_key(key));

    testWidgets('the buttons take back an edit and put it back', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      final before = mermaidText(tester);
      expect(button(tester, 'builder-undo').onPressed, isNull);
      expect(button(tester, 'builder-redo').onPressed, isNull);
      await tester.tap(_key('flowchart-add-step'));
      await tester.pumpAndSettle();
      final after = mermaidText(tester);
      await tester.tap(_key('builder-undo'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), before);
      expect(button(tester, 'builder-undo').onPressed, isNull);
      await tester.tap(_key('builder-redo'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), after);
    });

    testWidgets('the keys undo the draft from inside a field, and from no '
        'field', (tester) async {
      await openBuilder(tester, DiagramKind.flowchart);
      final before = mermaidText(tester);
      Future<void> press({
        bool shift = false,
        LogicalKeyboardKey key = LogicalKeyboardKey.keyZ,
      }) async {
        final modifiers = [
          LogicalKeyboardKey.controlLeft,
          if (shift) LogicalKeyboardKey.shiftLeft,
        ];
        for (final modifier in modifiers) {
          await tester.sendKeyDownEvent(modifier);
        }
        await tester.sendKeyEvent(key);
        for (final modifier in modifiers.reversed) {
          await tester.sendKeyUpEvent(modifier);
        }
        await tester.pumpAndSettle();
      }

      await tester.enterText(_key('step-label-A'), 'Be');
      await tester.enterText(_key('step-label-A'), 'Begin');
      await tester.pump();
      final typed = mermaidText(tester);
      await press();
      expect(mermaidText(tester), before);
      expect(
        tester.widget<TextField>(_key('step-label-A')).controller!.text,
        'Start',
      );
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pump();
      await press(shift: true);
      expect(mermaidText(tester), typed);
      await press();
      expect(mermaidText(tester), before);
      await press(key: LogicalKeyboardKey.keyY);
      expect(mermaidText(tester), typed);
    });

    testWidgets('a field left and typed in again is undone in two steps', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.flowchart);
      await tester.enterText(_key('step-label-A'), 'Begin');
      await tester.showKeyboard(_key('step-label-B'));
      await tester.pump();
      await tester.enterText(_key('step-label-A'), 'Go');
      await tester.pump();
      await tester.tap(_key('builder-undo'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('Begin'));
    });

    testWidgets('a deleted row comes back where it was', (tester) async {
      await openBuilder(tester, DiagramKind.pie);
      final before = mermaidText(tester);
      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), isNot(before));
      await tester.tap(_key('builder-undo'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), before);
      expect(_key('slice-label-2'), findsOne);
    });

    testWidgets('undone back to the start, it closes without asking', (
      tester,
    ) async {
      final answers = await openBuilder(tester, DiagramKind.sequence);
      await tester.tap(_key('sequence-add-message'));
      await tester.pumpAndSettle();
      await tester.tap(_key('builder-undo'));
      await tester.pumpAndSettle();
      await tester.tap(_key('builder-close'));
      await tester.pumpAndSettle();
      expect(answers, [null]);
    });
  });

  for (final kind in _builders) {
    for (final size in [phoneSize, desktopSize]) {
      testWidgets('with text at 200% nothing overflows: $kind at $size', (
        tester,
      ) async {
        await openBuilder(tester, kind, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
        if (size == phoneSize && kind != DiagramKind.pie) {
          await showList(tester);
        }
        final add = switch (kind) {
          DiagramKind.pie => 'pie-add-slice',
          DiagramKind.flowchart => 'flowchart-add-step',
          _ => 'sequence-add-message',
        };
        await tester.tap(_key(add));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AddButton), findsWidgets);
      });
    }
  }
}
