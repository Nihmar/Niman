// The builders whose form is one list (#1585): a mind map, a Gantt chart and
// a timeline.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/editor/diagram_kind.dart';

import 'diagram_builder_harness.dart';

Finder _key(String key) => find.byKey(Key(key));

void main() {
  group('mind map', () {
    const body = 'mindmap\n  Trip\n    Going\n    Staying\n      Hotel';

    testWidgets('it starts from the starter, and Insert answers it', (
      tester,
    ) async {
      final answers = await openBuilder(tester, DiagramKind.mindMap);
      expect(find.text('New mind map'), findsOne);
      await tester.enterText(_key('topic-text-1'), 'Boat');
      await tester.pump();
      await tester.tap(_key('builder-insert'));
      await tester.pumpAndSettle();
      expect(answers, ['mindmap\n  root(("Mind map"))\n    Boat']);
    });

    testWidgets('topics are added, and go a level in and out', (tester) async {
      await openBuilder(tester, DiagramKind.mindMap, body: body);
      await tester.tap(_key('topic-text-1'));
      await tester.pump();
      await tester.tap(_key('mindmap-add-topic'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('topic-text-2'), 'Ferry');
      await tester.pump();
      expect(mermaidText(tester), contains('    Going\n    Ferry\n'));
      await tester.tap(_key('mindmap-indent'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('    Going\n      Ferry\n'));
      await tester.tap(_key('mindmap-outdent'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('    Going\n    Ferry\n'));
    });

    testWidgets('Enter in a topic starts the next one', (tester) async {
      await openBuilder(tester, DiagramKind.mindMap, body: body);
      await tester.tap(_key('topic-text-1'));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('Ferry');
      await tester.pump();
      expect(mermaidText(tester), contains('    Going\n    Ferry\n'));
    });

    testWidgets('a topic with others under it is deleted once asked, and '
        'the root never', (tester) async {
      await openBuilder(tester, DiagramKind.mindMap, body: body);
      await chooseFromRow(tester, 'topic-menu-2', 'Delete');
      expect(find.textContaining('topics under it: 1'), findsOne);
      await tester.tap(find.text('Delete').last);
      await settlePreview(tester);
      expect(mermaidText(tester), 'mindmap\n  Trip\n    Going');
      await tester.tapAt(previewPoint(tester, 'n0'));
      await tester.pumpAndSettle();
      await tester.tap(_key('selection-delete'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('Trip'));
    });

    testWidgets('on the drawing a topic is typed over, shaped, added to and '
        'hung from another', (tester) async {
      await openBuilder(tester, DiagramKind.mindMap, body: body);
      await tester.tapAt(previewPoint(tester, 'n1'));
      await tester.pumpAndSettle();
      await tester.tap(_key('selection-text'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('drawing-text'), 'Leaving');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settlePreview(tester);
      expect(mermaidText(tester), contains('    Leaving\n'));

      await tester.tap(_key('selection-shape'));
      await tester.pumpAndSettle();
      expect(find.text('Cloud'), findsNothing);
      await tester.tap(find.text('Hexagon').last);
      await settlePreview(tester);
      expect(mermaidText(tester), contains('{{"Leaving"}}'));

      // Dragged from its handle to another, that one hangs from it.
      final gesture = await tester.startGesture(
        tester.getCenter(_key('builder-add-after')),
      );
      final target = previewPoint(tester, 'n3');
      await gesture.moveTo(target + const Offset(0, 4));
      await gesture.moveTo(target);
      await tester.pump();
      await gesture.up();
      await settlePreview(tester);
      expect(
        mermaidText(tester),
        'mindmap\n  Trip\n    {{"Leaving"}}\n      Hotel\n    Staying',
      );

      await tester.tap(_key('builder-add-beside'));
      await settlePreview(tester);
      expect(mermaidText(tester).split('\n'), hasLength(6));
      await tester.tap(_key('builder-undo'));
      await settlePreview(tester);
      expect(mermaidText(tester).split('\n'), hasLength(5));
    });

    testWidgets('on a phone the outline has the page, and a kept line says '
        'what it follows', (tester) async {
      await openBuilder(
        tester,
        DiagramKind.mindMap,
        size: phoneSize,
        textScale: 2,
        body: 'mindmap\n  Trip\n    Going\n      ::icon(fa fa-ship)',
      );
      expect(previewTargets(tester).map((t) => t.part), const [
        DraftBox('n0'),
        DraftBox('n1'),
      ]);
      await showList(tester);
      expect(find.text('::icon(fa fa-ship)'), findsOne);
      expect(find.text('After: Going'), findsOne);
      expect(tester.takeException(), isNull);
    });
  });
}
