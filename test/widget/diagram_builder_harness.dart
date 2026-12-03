// Shared by the diagram builder's widget tests (#1415): a page whose button
// opens the builder, on a phone or the desktop, and keeps what it answered.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/diagram_builder.dart';

const Size phoneSize = Size(400, 800);
const Size desktopSize = Size(1200, 900);

/// Opens the builder for [kind] at [size] and text scale [textScale]; the
/// list collects what it answers (null for a close).
Future<List<String?>> openBuilder(
  WidgetTester tester,
  DiagramKind kind, {
  Size size = desktopSize,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final answers = <String?>[];
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async =>
              answers.add(await showDiagramBuilder(context, kind: kind)),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
  return answers;
}

/// The Mermaid text the builder shows on the desktop.
String mermaidText(WidgetTester tester) => tester
    .widget<SelectableText>(find.byKey(const Key('builder-mermaid-text')))
    .data!;

/// Lets the preview's debounce pass and the frame after it settle.
Future<void> settlePreview(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pumpAndSettle();
}

/// Where, on screen, the preview draws the step or participant [id]: the
/// drawing's own box, taken through the fit transform it is shown with.
Offset previewPoint(WidgetTester tester, String id) {
  final canvas = find.byKey(const Key('builder-preview-canvas'));
  final paint = tester.widget<CustomPaint>(
    find.descendant(of: canvas, matching: find.byType(CustomPaint)).first,
  );
  final drawing = (paint.painter! as DiagramPainter).drawing;
  final rect = draftTargetRect(draftTargets(drawing), id)!;
  return tester.renderObject<RenderBox>(canvas).localToGlobal(rect.center);
}
