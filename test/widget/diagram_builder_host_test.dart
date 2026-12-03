// The builder's host (#1415): a full-screen page on a phone, a dialog on
// the desktop with the Mermaid text under the preview, and how it is left.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/builder_parts.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

const List<DiagramKind> _builders = [
  DiagramKind.pie,
  DiagramKind.flowchart,
  DiagramKind.sequence,
];

void main() {
  testWidgets('on a phone it is a page of its own, with Insert on top and '
      'no text', (tester) async {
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
    expect(tester.getSize(_key('diagram-builder-body')), const Size(960, 640));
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

  for (final kind in _builders) {
    for (final size in [phoneSize, desktopSize]) {
      testWidgets('with text at 200% nothing overflows: $kind at $size', (
        tester,
      ) async {
        await openBuilder(tester, kind, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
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
