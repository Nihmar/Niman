// Shared by the diagram builder's widget tests (#1415): a page whose button
// opens the builder, on a phone or the desktop, and keeps what it answered.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_targets.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/editor/diagram_kind.dart';
import 'package:niman/src/ui/diagram_builder/builder_preview.dart';
import 'package:niman/src/ui/diagram_builder/diagram_builder.dart';

const Size phoneSize = Size(400, 800);
const Size desktopSize = Size(1200, 900);

/// Opens the builder for [kind], or on the diagram [body] of that kind, at
/// [size] and text scale [textScale]; the
/// list collects what it answers (null for a close).
Future<List<String?>> openBuilder(
  WidgetTester tester,
  DiagramKind kind, {
  Size size = desktopSize,
  double textScale = 1,
  String? body,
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
          onPressed: () async => answers.add(
            await showDiagramBuilder(
              context,
              kind: kind,
              initial: body == null ? null : (readDraft(body) as DraftOk).draft,
            ),
          ),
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

/// Chooses [entry] from the menu of the row's button [menu], and, where it
/// opens another, [choice] from that.
Future<void> chooseFromRow(
  WidgetTester tester,
  String menu,
  String entry, [
  String? choice,
]) async {
  await tester.ensureVisible(find.byKey(Key(menu)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(menu)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(entry).last);
  await tester.pumpAndSettle();
  if (choice != null) await tester.tap(find.text(choice).last);
  await settlePreview(tester);
}

/// Shows a phone's forms, under **List**.
Future<void> showList(WidgetTester tester) async {
  await tester.tap(find.text('List'));
  await tester.pumpAndSettle();
}

/// Where, on screen, the preview draws the step or participant [id].
Offset previewPoint(WidgetTester tester, String id) =>
    previewPartPoint(tester, DraftBox(id));

/// Where, on screen, the preview draws [part]: the middle of its box or of
/// its line, taken through the view it is shown in.
Offset previewPartPoint(WidgetTester tester, DraftPart part) {
  final target = draftTargetOf(previewTargets(tester), part)!;
  return tester
      .renderObject<RenderBox>(_canvas)
      .localToGlobal(
        target.line.isEmpty ? target.rect.center : _middle(target.line),
      );
}

/// Halfway along [line], whose points are evenly apart.
Offset _middle(List<Offset> line) =>
    (line[(line.length - 1) ~/ 2] + line[line.length ~/ 2]) / 2;

/// The parts of what the preview draws.
List<DraftTarget> previewTargets(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(of: _canvas, matching: find.byType(CustomPaint)).first,
  );
  final drawing = (paint.painter! as DiagramPainter).drawing;
  final preview = tester.widget<DiagramBuilderPreview>(
    find.byType(DiagramBuilderPreview),
  );
  return draftTargets(preview.controller.draft, drawing);
}

final Finder _canvas = find.byKey(const Key('builder-preview-canvas'));
