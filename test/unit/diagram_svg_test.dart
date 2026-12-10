// Diagrams as SVG, and the same drawing on a canvas (#530): one layout,
// two targets.
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/canvas_target.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_renderer.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/diagram_svg.dart';
import 'package:niman/src/diagrams/svg_target.dart';

const DiagramStyle _style = DiagramStyle();

void main() {
  test('a flowchart becomes a standalone SVG', () {
    final svg = diagramSvg(
      'flowchart TD\n'
      'A[Start] --> B{Ok?}\n'
      'B -->|Yes| C(End)',
      _style,
    );
    expect(svg, isNotNull);
    expect(svg, startsWith('<svg '));
    expect(svg, endsWith('</svg>'));
    expect(svg, contains('viewBox='));
    expect(svg, contains('<polygon'));
    expect(svg, contains('<path'));
    expect(svg, contains('<text'));
    expect(svg, contains('Start'));
    expect(svg, contains('Yes'));
  });

  test('a flag node has its outline, as every other shape', () {
    final svg = diagramSvg('flowchart TD\nM>Flag]', _style)!;
    expect(RegExp('<polygon[^>]* stroke=').hasMatch(svg), isTrue);
  });

  test('a double circle is two rings around its label', () {
    final single = diagramSvg('flowchart TD\nA((Once))', _style)!;
    final double = diagramSvg('flowchart TD\nA(((Twice)))', _style)!;
    int rings(String svg) => '<polygon'.allMatches(svg).length;
    expect(rings(double), rings(single) + 1);
    expect(double, contains('Twice'));
  });

  test('an invisible link places its nodes and draws nothing', () {
    final linked = diagramSvg('flowchart LR\nA ~~~ B', _style)!;
    final apart = diagramSvg('flowchart LR\nA\nB', _style)!;
    final drawn = diagramSvg('flowchart LR\nA --- B', _style)!;
    expect('<path'.allMatches(linked).length, 0);
    expect('<path'.allMatches(drawn).length, greaterThan(0));
    // Laid out as the drawn link is: side by side, not as two loose nodes.
    String box(String svg) => RegExp('viewBox="[^"]*"').firstMatch(svg)![0]!;
    expect(box(linked), box(drawn));
    expect(apart, isNotNull);
  });

  test('a mind map becomes a standalone SVG (#530)', () {
    final svg = diagramSvg('mindmap\nroot((Central))\n  A\n  B\n', _style);
    expect(svg, isNotNull);
    expect(svg, contains('Central'));
    expect(svg, contains('>A<'));
    expect(svg, contains('>B<'));
  });

  test('a source that does not parse comes back null, for the fence', () {
    expect(diagramSvg('flowchart TD\nA -- B', _style), isNull);
    expect(diagramSvg('zenuml\n  Alice->Bob: hi', _style), isNull);
  });

  test('label text is escaped for XML', () {
    final svg = diagramSvg('flowchart TD\nA["a < b"]', _style);
    expect(svg, contains('a &lt; b'));
    expect(svg, isNot(contains('a < b')));
  });

  test('the SVG target frames a document and closes it', () {
    final target = SvgDiagramTarget(width: 10, height: 20);
    final svg = target.finish();
    expect(svg, startsWith('<svg '));
    expect(svg, contains('viewBox="0 0 10 20"'));
    expect(svg, endsWith('</svg>'));
  });

  test('a translucent colour is #rrggbb and an opacity, never rgba()', () {
    // SVG 1.1 has no rgba(): a standalone file would show it opaque or black.
    const half = Color(0x80336699);
    const clear = Color(0x00336699);
    final target = SvgDiagramTarget(width: 10, height: 10, background: half)
      ..polygon(
        const [Offset.zero, Offset(5, 0), Offset(5, 5)],
        fill: half,
        stroke: clear,
      )
      ..line(Offset.zero, const Offset(4, 4), color: half)
      ..cubic(
        Offset.zero,
        const Offset(1, 1),
        const Offset(2, 2),
        const Offset(3, 3),
        color: clear,
      )
      ..curve(const [
        Offset.zero,
        Offset(1, 1),
        Offset(2, 2),
        Offset(3, 3),
      ], color: half)
      ..text(
        const ['a'],
        const Rect.fromLTWH(0, 0, 4, 4),
        color: half,
        fontSize: 8,
      );
    final svg = target.finish();
    expect(svg, isNot(contains('rgba')));
    expect(
      RegExp('<rect[^>]* fill="#336699" fill-opacity="0.5"').hasMatch(svg),
      isTrue,
      reason: 'the background',
    );
    expect(
      RegExp(
        '<polygon[^>]* fill="#336699" fill-opacity="0.5"'
        ' stroke="#336699" stroke-opacity="0"',
      ).hasMatch(svg),
      isTrue,
      reason: 'a fill, and a fully transparent stroke',
    );
    expect(svg, contains('<path d="M 0 0 L 4 4" fill="none" stroke="#336699"'));
    expect(svg, contains('stroke="#336699" stroke-opacity="0"'));
    expect(
      RegExp('<text[^>]* fill="#336699" fill-opacity="0.5"').hasMatch(svg),
      isTrue,
      reason: 'the text',
    );
    // Every colour attribute of the document is a six-digit hex.
    for (final m in RegExp('(?:fill|stroke)="([^"]*)"').allMatches(svg)) {
      expect(m[1], matches(RegExp(r'^(none|#[0-9a-f]{6})$')));
    }
  });

  test('an opaque colour carries no opacity attribute', () {
    final target = SvgDiagramTarget(width: 4, height: 4)
      ..line(Offset.zero, const Offset(1, 1), color: const Color(0xFF102030));
    final svg = target.finish();
    expect(svg, contains('stroke="#102030"'));
    expect(svg, isNot(contains('opacity')));
  });

  test('the same layout paints on a canvas without throwing', () {
    final result = resolveDiagram(
      'flowchart TD\nA[Start] --> B{Ok?}\nB -->|Yes| C(End)',
      _style,
    );
    final drawing = (result as DiagramReady).drawing as FlowDrawing;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    DiagramRenderer(
      layout: drawing.layout,
      style: _style,
    ).paint(CanvasDiagramTarget(canvas));
    recorder.endRecording().dispose();
  });

  test('a control character in a label is dropped, not written', () {
    // XML has no such characters, outside a few: one in an EPUB's XHTML
    // makes the whole chapter ill-formed.
    final svg = diagramSvg(
      'flowchart TD\nA["form \u000Cfeed \u0007bell"] --> B',
      const DiagramStyle(),
    )!;
    expect(svg, contains('form feed bell'));
    expect(svg.codeUnits.where((unit) => unit < 0x20), isEmpty);
  });
}
