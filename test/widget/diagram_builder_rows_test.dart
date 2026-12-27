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
      await tester.enterText(_key('row-text-1'), 'Boat');
      await tester.pump();
      await tester.tap(_key('builder-insert'));
      await tester.pumpAndSettle();
      expect(answers, ['mindmap\n  root(("Mind map"))\n    Boat']);
    });

    testWidgets('topics are added, and go a level in and out', (tester) async {
      await openBuilder(tester, DiagramKind.mindMap, body: body);
      await tester.tap(_key('row-text-1'));
      await tester.pump();
      await tester.tap(_key('mindmap-add-topic'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('row-text-2'), 'Ferry');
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
      await tester.tap(_key('row-text-1'));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('Ferry');
      await tester.pump();
      expect(mermaidText(tester), contains('    Going\n    Ferry\n'));
    });

    testWidgets('a topic with others under it is deleted once asked, and '
        'the root never', (tester) async {
      await openBuilder(tester, DiagramKind.mindMap, body: body);
      await chooseFromRow(tester, 'row-menu-2', 'Delete');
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

  group('Gantt chart', () {
    const body =
        'gantt\n  title Trip\n  section Planning\n'
        '  Boat : a1, 2026-05-01, 8d\n  Rooms : after a1, 3d\n'
        '  section Going\n  Ferry : 2026-06-01, 1d';

    /// Chooses [choice] in the menu [key] opens.
    Future<void> choose(WidgetTester tester, String key, String choice) async {
      await tester.ensureVisible(_key(key));
      await tester.pumpAndSettle();
      await tester.tap(_key(key));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice).last);
      await tester.pumpAndSettle();
    }

    testWidgets('it starts from the starter and is reopened as it was', (
      tester,
    ) async {
      final answers = await openBuilder(tester, DiagramKind.gantt);
      expect(find.text('New Gantt chart'), findsOne);
      await tester.enterText(_key('row-text-1'), 'Draw');
      await tester.pump();
      await tester.tap(_key('builder-insert'));
      await tester.pumpAndSettle();
      expect(answers.single, contains('  Draw : a1, 2026-01-05, 5d\n'));
    });

    testWidgets('a task says when it runs, and opens on its dates', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.gantt, body: body);
      expect(find.text('2026-05-01 – 2026-05-09'), findsOne);
      expect(find.text('2026-05-09 – 2026-05-12'), findsOne);
      await tester.tap(_key('row-text-1'));
      await tester.pumpAndSettle();
      expect(find.text('2026-05-01 – 2026-05-09'), findsNothing);
      await tester.enterText(_key('task-lasts'), '2');
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('Boat : a1, 2026-05-01, 2d\n'));
      // What follows it moved with it.
      expect(find.text('2026-05-03 – 2026-05-06'), findsOne);
      await choose(tester, 'task-unit', 'Weeks');
      expect(mermaidText(tester), contains('Boat : a1, 2026-05-01, 2w\n'));
      await tester.enterText(_key('task-start-date'), 'May');
      await tester.pumpAndSettle();
      expect(find.text('Write it as YYYY-MM-DD'), findsWidgets);
      expect(
        tester.widget<FilledButton>(_key('builder-insert')).onPressed,
        isNull,
      );
      await tester.enterText(_key('task-start-date'), '2026-05-02');
      await settlePreview(tester);
      expect(find.text('Write it as YYYY-MM-DD'), findsNothing);
      expect(mermaidText(tester), contains('Boat : a1, 2026-05-02, 2w\n'));
    });

    testWidgets('what it waits for, how it stands, and the calendar', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.gantt, body: body);
      await tester.tap(_key('row-text-4'));
      await tester.pumpAndSettle();
      await choose(tester, 'task-starts', 'After: Rooms');
      expect(mermaidText(tester), contains('Rooms : t1, after a1, 3d\n'));
      expect(mermaidText(tester), endsWith('Ferry : after t1, 1d'));
      await choose(tester, 'task-starts', 'On a date');
      expect(mermaidText(tester), endsWith('Ferry : 2026-05-12, 1d'));
      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), endsWith('Ferry : 2026-05-20, 1d'));
      await choose(tester, 'task-progress', 'Under way');
      await tester.tap(_key('task-critical'));
      await tester.pumpAndSettle();
      expect(
        mermaidText(tester),
        endsWith('Ferry : active, crit, 2026-05-20, 1d'),
      );
      await choose(tester, 'task-ends', 'On a date');
      expect(mermaidText(tester), endsWith('crit, 2026-05-20, 2026-05-21'));
    });

    testWidgets(
      'days off, the axis, a section and a task are set in the form',
      (tester) async {
        await openBuilder(tester, DiagramKind.gantt, body: body);
        for (final day in [6, 7]) {
          await tester.ensureVisible(_key('gantt-off-$day'));
          await tester.pumpAndSettle();
          await tester.tap(_key('gantt-off-$day'));
          await tester.pumpAndSettle();
        }
        expect(mermaidText(tester), contains('  excludes weekends\n'));
        await choose(tester, 'gantt-axis', '01/05');
        expect(mermaidText(tester), contains('  axisFormat %d/%m\n'));
        await tester.tap(_key('rows-add-section'));
        await tester.pumpAndSettle();
        tester.testTextInput.enterText('Home');
        await tester.pumpAndSettle();
        await tester.tap(_key('gantt-add-task'));
        await tester.pumpAndSettle();
        expect(mermaidText(tester), endsWith('  section Home\n  #32; : 1d'));
      },
    );

    testWidgets('on the drawing a task is named, marked, added to and tied', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.gantt, body: body);
      await tester.tapAt(previewPoint(tester, 'r1'));
      await tester.pumpAndSettle();
      await tester.tap(_key('selection-milestone'));
      await settlePreview(tester);
      expect(mermaidText(tester), contains('Boat : milestone, a1, '));
      await tester.tap(_key('selection-text'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('drawing-text'), 'Ship');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settlePreview(tester);
      expect(mermaidText(tester), contains('Ship : milestone, a1, '));

      final gesture = await tester.startGesture(
        tester.getCenter(_key('builder-add-after')),
      );
      final target = previewPoint(tester, 'r4');
      await gesture.moveTo(target + const Offset(0, 4));
      await gesture.moveTo(target);
      await tester.pump();
      await gesture.up();
      await settlePreview(tester);
      expect(mermaidText(tester), endsWith('Ferry : after a1, 1d'));

      // Its row is above what the list has scrolled to.
      await tester.dragUntilVisible(
        _key('row-text-0'),
        _key('builder-rows'),
        const Offset(0, 100),
      );
      await tester.tap(_key('row-text-0'));
      await tester.pumpAndSettle();
      await tester.tap(_key('selection-delete'));
      await settlePreview(tester);
      expect(mermaidText(tester), isNot(contains('Planning')));
      expect(mermaidText(tester), contains('Ship'));
    });

    testWidgets('on a phone with large text a task fits, open', (tester) async {
      await openBuilder(
        tester,
        DiagramKind.gantt,
        size: phoneSize,
        textScale: 2,
        body: '$body\n  todayMarker off',
      );
      await showList(tester);
      await tester.tap(_key('row-text-1'));
      await tester.pumpAndSettle();
      expect(_key('task-lasts'), findsOne);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('todayMarker off'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('timeline', () {
    const body =
        'timeline\n  title Trips\n  2002 : Rome\n  section North\n'
        '  2010 : Oslo : Bergen';

    testWidgets('it starts from the starter, and Insert answers it', (
      tester,
    ) async {
      final answers = await openBuilder(tester, DiagramKind.timeline);
      expect(find.text('New timeline'), findsOne);
      await tester.enterText(_key('rows-title'), 'Ours');
      await tester.pump();
      await tester.tap(_key('builder-insert'));
      await tester.pumpAndSettle();
      expect(answers, [
        'timeline\n  title Ours\n  2024 : Started\n  2025 : Grew',
      ]);
    });

    testWidgets('periods, events and sections are added in the form', (
      tester,
    ) async {
      await openBuilder(tester, DiagramKind.timeline, body: body);
      // An event needs a period to be in.
      expect(
        tester
            .widget<FilledButton>(
              find.descendant(
                of: _key('timeline-add-event'),
                matching: find.byType(FilledButton),
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(_key('row-text-0'));
      await tester.pumpAndSettle();
      await tester.tap(_key('timeline-add-event'));
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('Naples');
      await tester.pumpAndSettle();
      expect(
        mermaidText(tester),
        contains('  2002 : Rome\n    : Naples\n  section'),
      );
      await tester.tap(_key('timeline-add-period'));
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('2004');
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('Naples\n  2004\n  section'));
      await tester.tap(_key('rows-add-section'));
      await tester.pumpAndSettle();
      expect(mermaidText(tester), contains('2004\n  section #32;\n  section'));
    });

    testWidgets('a period is deleted with its events once asked, and an event '
        'at once', (tester) async {
      await openBuilder(tester, DiagramKind.timeline, body: body);
      await chooseFromRow(tester, 'row-menu-5', 'Delete');
      await settlePreview(tester);
      expect(mermaidText(tester), endsWith('2010 : Oslo'));
      await chooseFromRow(tester, 'row-menu-3', 'Delete');
      expect(find.textContaining('its events: 1'), findsOne);
      await tester.tap(find.text('Delete').last);
      await settlePreview(tester);
      expect(mermaidText(tester), endsWith('2002 : Rome\n  section North'));
    });

    testWidgets('on the drawing its texts are typed over', (tester) async {
      await openBuilder(tester, DiagramKind.timeline, body: body);
      for (final (key, text) in const [
        ('r1', 'Venice'),
        ('r2', 'South'),
        ('r3', '2011'),
      ]) {
        await tester.tapAt(previewPoint(tester, key));
        await tester.pumpAndSettle();
        await tester.tap(_key('selection-text'));
        await tester.pumpAndSettle();
        await tester.enterText(_key('drawing-text'), text);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settlePreview(tester);
      }
      expect(
        mermaidText(tester),
        'timeline\n  title Trips\n  2002 : Venice\n  section South\n'
        '  2011 : Oslo\n    : Bergen',
      );
    });
  });
}
