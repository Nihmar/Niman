// The pie builder (#1415): its form edits the draft, the text written
// follows, and Insert answers it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/diagram_kind.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

void main() {
  testWidgets('it starts from the starter and shows its rows', (tester) async {
    await openBuilder(tester, DiagramKind.pie);
    expect(find.text('New pie chart'), findsOne);
    expect(_key('slice-label-0'), findsOne);
    expect(_key('slice-label-2'), findsOne);
    expect(mermaidText(tester), startsWith('pie'));
    expect(find.text('12 in all'), findsOne);
  });

  testWidgets('a label, the title and the switch change the text', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.pie);
    await tester.enterText(_key('slice-label-0'), 'Birds');
    await tester.enterText(_key('pie-title'), 'Zoo');
    await tester.tap(_key('pie-show-values'));
    await tester.pumpAndSettle();
    final text = mermaidText(tester);
    expect(text, contains('Birds'));
    expect(text, isNot(contains('Dogs')));
    expect(text, contains('Zoo'));
    expect(text, contains('showData'));
  });

  testWidgets('a value is typed, stepped, and one that is not a number '
      'says so and turns Insert off', (tester) async {
    await openBuilder(tester, DiagramKind.pie);
    await tester.enterText(_key('slice-value-0'), '7,5');
    await tester.pump();
    expect(mermaidText(tester), contains('7.5'));
    await tester.tap(_key('slice-up-1'));
    await tester.pump();
    expect(find.text('5'), findsWidgets);
    await tester.tap(_key('slice-down-1'));
    await tester.pump();
    expect(find.text('4'), findsWidgets);

    await tester.enterText(_key('slice-value-2'), '0');
    await tester.pump();
    expect(_key('pie-value-invalid'), findsOne);
    expect(
      tester.widget<FilledButton>(_key('builder-insert')).onPressed,
      isNull,
    );
    await settlePreview(tester);
    expect(_key('builder-preview-placeholder'), findsOne);

    await tester.enterText(_key('slice-value-2'), '3');
    await settlePreview(tester);
    expect(_key('pie-value-invalid'), findsNothing);
    expect(_key('builder-preview-placeholder'), findsNothing);
  });

  testWidgets('a slice goes down from its menu', (tester) async {
    await openBuilder(tester, DiagramKind.pie);
    List<String> slices() => [
      for (final line in mermaidText(tester).split('\n'))
        if (line.contains(' : ')) line,
    ];
    final before = slices();
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move down'));
    await tester.pumpAndSettle();
    expect(slices(), [before[1], before[0], before[2]]);
  });

  testWidgets('a slice is added with its label ready, and deleted', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.pie);
    await tester.tap(_key('pie-add-slice'));
    await tester.pumpAndSettle();
    final newest = _key('slice-label-3');
    expect(newest, findsOne);
    expect(tester.widget<TextField>(newest).focusNode!.hasFocus, isTrue);
    await tester.enterText(newest, 'Newts');
    await tester.pump();
    expect(mermaidText(tester), contains('Newts'));

    await tester.tap(
      find.descendant(
        of: find.ancestor(of: newest, matching: find.byType(Row)).first,
        matching: find.byTooltip('More actions'),
      ),
    );
    await tester.pumpAndSettle();
    final delete = find.text('Delete').last;
    final scheme = Theme.of(tester.element(delete)).colorScheme;
    expect(tester.widget<Text>(delete).style?.color, scheme.error);
    final icon = find.descendant(
      of: find.ancestor(of: delete, matching: find.byType(Row)).first,
      matching: find.byIcon(Icons.delete_outline),
    );
    expect(IconTheme.of(tester.element(icon)).color, scheme.error);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(newest, findsNothing);
    expect(mermaidText(tester), isNot(contains('Newts')));
  });

  testWidgets('a slice is dragged by its handle to another place', (
    tester,
  ) async {
    await openBuilder(tester, DiagramKind.pie);
    final before = mermaidText(tester);
    expect(before.indexOf('Dogs'), lessThan(before.indexOf('Cats')));
    await tester.timedDrag(
      find.byType(ReorderableDragStartListener).first,
      const Offset(0, 150),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();
    final after = mermaidText(tester);
    expect(after.indexOf('Dogs'), greaterThan(after.indexOf('Cats')));
    // The text in the fields followed the rows.
    expect(
      tester.widget<TextField>(_key('slice-label-0')).controller!.text,
      'Cats',
    );
  });

  testWidgets('Insert answers the text written', (tester) async {
    final answers = await openBuilder(tester, DiagramKind.pie);
    await tester.enterText(_key('slice-label-0'), 'Birds');
    await tester.pump();
    final written = mermaidText(tester);
    await tester.tap(_key('builder-insert'));
    await tester.pumpAndSettle();
    expect(answers, [written]);
    expect(find.byKey(const Key('diagram-builder-dialog')), findsNothing);
  });
}
