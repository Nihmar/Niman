// The Diagram command's picker (#1415): the common kinds as a grid of
// rows, every kind behind All kinds, a bottom sheet on a phone and a dialog
// on the desktop.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/diagram_kind_picker.dart';

Finder _row(DiagramKind kind) => find.byKey(Key('diagram-kind-${kind.name}'));

/// A page whose button opens the picker and keeps what it answered.
Future<List<DiagramKind?>> _open(
  WidgetTester tester, {
  bool Function(DiagramKind kind) builds = _none,
}) async {
  final answers = <DiagramKind?>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async =>
              answers.add(await showDiagramKindPicker(context, builds: builds)),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
  return answers;
}

bool _none(DiagramKind kind) => false;

void main() {
  testWidgets('embedded, it shows the common kinds and then all of them', (
    tester,
  ) async {
    final chosen = <DiagramKind>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: DiagramKindPicker(onChosen: chosen.add),
          ),
        ),
      ),
    );
    for (final kind in DiagramKind.commonKinds) {
      expect(_row(kind), findsOne, reason: '$kind');
    }
    expect(_row(DiagramKind.erDiagram), findsNothing);
    expect(find.text('All 22 kinds'), findsOne);

    await tester.tap(find.byKey(const Key('diagram-kinds-all')));
    await tester.pumpAndSettle();
    expect(find.text('Common kinds'), findsOne);
    // The grid scrolls: every kind is reachable.
    for (final kind in DiagramKind.values) {
      await tester.scrollUntilVisible(
        _row(kind),
        80,
        scrollable: find.descendant(
          of: find.byKey(const Key('diagram-kind-grid')),
          matching: find.byType(Scrollable),
        ),
      );
      expect(_row(kind), findsOne, reason: '$kind');
    }

    await tester.tap(_row(DiagramKind.radar));
    expect(chosen, [DiagramKind.radar]);
  });

  testWidgets('a kind with a builder is marked with a chevron, the rest '
      'with a plus', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: DiagramKindPicker(
              onChosen: (_) {},
              builds: (kind) => kind == DiagramKind.pie,
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('diagram-opens-builder')), findsOne);
    expect(
      find.descendant(
        of: _row(DiagramKind.pie),
        matching: find.byIcon(Icons.chevron_right),
      ),
      findsOne,
    );
    expect(
      find.descendant(
        of: _row(DiagramKind.flowchart),
        matching: find.byIcon(Icons.add),
      ),
      findsOne,
    );
    expect(find.bySemanticsLabel('Pie, opens the builder'), findsOne);
    expect(find.bySemanticsLabel('Flowchart, inserts a starter'), findsOne);
  });

  testWidgets('on a phone it opens as a bottom sheet and answers the kind', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final answers = await _open(tester);
    expect(find.byType(BottomSheet), findsOne);
    expect(find.byKey(const Key('diagram-kind-dialog')), findsNothing);
    await tester.tap(_row(DiagramKind.timeline));
    await tester.pumpAndSettle();
    expect(answers, [DiagramKind.timeline]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('on the desktop it opens as a dialog and answers the kind', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final answers = await _open(tester);
    expect(find.byKey(const Key('diagram-kind-dialog')), findsOne);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(_row(DiagramKind.gantt));
    await tester.pumpAndSettle();
    expect(answers, [DiagramKind.gantt]);
    expect(find.byKey(const Key('diagram-kind-dialog')), findsNothing);
  });

  testWidgets('dismissing it answers null', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final answers = await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(answers, [null]);
  });
}
