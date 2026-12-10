// A drawn diagram as a file of its own: SVG, PNG or JPG, each over the
// background it is shown on, with a margin round it.

import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/diagrams/diagram_result.dart';
import 'package:niman/src/diagrams/diagram_style.dart';

const DiagramStyle _style = DiagramStyle();

const Color _background = Color(0xFF102030);

DiagramDrawing _drawing() {
  final result = resolveDiagram(
    'flowchart LR\n  A["Start"] --> B["End"]',
    _style,
  );
  return (result as DiagramReady).drawing;
}

Future<Uint8List> _bytes(DiagramImageFormat format) => diagramImageBytes(
  _drawing(),
  _style,
  format: format,
  background: _background,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the SVG is the drawing over its background, a margin round it',
    () async {
      final drawing = _drawing();
      final svg = utf8.decode(await _bytes(DiagramImageFormat.svg));
      const m = diagramImageMargin;
      final w = drawing.size.width + 2 * m;
      expect(svg, startsWith('<svg '));
      expect(svg, contains('viewBox="-16 -16 '));
      expect(svg, contains('<rect x="-16" y="-16" '));
      expect(svg, contains('fill="#102030"'));
      expect(svg, contains('width="${_n(w)}"'));
      expect(svg, contains('Start'));
      // A file opened elsewhere falls back to the reader's own typeface.
      expect(svg, contains('font-family="system-ui, sans-serif"'));
    },
  );

  test('the PNG is the drawing at three pixels to a unit', () async {
    final drawing = _drawing();
    final png = img.decodePng(await _bytes(DiagramImageFormat.png))!;
    final width = ((drawing.size.width + 2 * diagramImageMargin) * 3).ceil();
    expect(png.width, width);
    // The margin's corner is the background, not transparent.
    final corner = png.getPixel(1, 1);
    expect([corner.r, corner.g, corner.b, corner.a], [0x10, 0x20, 0x30, 255]);
  });

  test('the JPG is the same picture, compressed', () async {
    final bytes = await _bytes(DiagramImageFormat.jpg);
    expect(bytes.sublist(0, 2), [0xFF, 0xD8]);
    final jpg = img.decodeJpg(bytes)!;
    final png = img.decodePng(await _bytes(DiagramImageFormat.png))!;
    expect([jpg.width, jpg.height], [png.width, png.height]);
    final corner = jpg.getPixel(1, 1);
    // Close to the background: a JPG keeps no colour exactly.
    expect(corner.r, closeTo(0x10, 4));
    expect(corner.g, closeTo(0x20, 4));
    expect(corner.b, closeTo(0x30, 4));
  });

  test("the JPG of RGBA pixels is the encoder's own, one buffer at a time", () {
    // Pixels with a gradient and a hard edge: what a lossy encoder shows.
    const width = 200;
    const height = 120;
    final rgba = Uint8List(width * height * 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final at = (y * width + x) * 4;
        rgba[at] = x < 100 ? x * 2 : 255 - x;
        rgba[at + 1] = y * 2;
        rgba[at + 2] = (x * y) & 0xFF;
        rgba[at + 3] = 255;
      }
    }
    final expected = img.encodeJpg(
      img.Image.fromBytes(
        width: width,
        height: height,
        bytes: rgba.buffer,
        numChannels: 4,
      ),
      quality: 92,
    );
    final data = TransferableTypedData.fromList([rgba]);
    expect(jpgOfRgba(data, width, height), expected);
    // The pixels were handed over: they can be taken once.
    expect(data.materialize, throwsA(isA<ArgumentError>()));
  });

  test(
    "a picture at the cap is the cap wide, its JPG the PNG's size",
    () async {
      // A chain of nodes far wider than 4096 / 3 units: drawn at the ratio the
      // cap leaves, and as large as a picture is allowed to be across.
      final source = StringBuffer('flowchart LR\n');
      for (var i = 0; i < 40; i++) {
        source.writeln('  N$i["A node of some width"] --> N${i + 1}');
      }
      final drawing =
          (resolveDiagram(source.toString(), _style) as DiagramReady).drawing;
      expect(
        drawing.size.width + 2 * diagramImageMargin,
        greaterThan(diagramImageMaxSide / diagramImagePixelRatio),
      );
      Future<Uint8List> bytes(DiagramImageFormat format) => diagramImageBytes(
        drawing,
        _style,
        format: format,
        background: _background,
      );
      final png = img.decodePng(await bytes(DiagramImageFormat.png))!;
      final jpg = img.decodeJpg(await bytes(DiagramImageFormat.jpg))!;
      expect(png.width, diagramImageMaxSide);
      expect([jpg.width, jpg.height], [png.width, png.height]);
    },
  );

  test('a picture is capped on its longest side, its SVG is not', () {
    expect(diagramImageRatio(1000), diagramImagePixelRatio);
    expect(diagramImageRatio(8192), 0.5);
    expect(
      8192 * diagramImageRatio(8192),
      lessThanOrEqualTo(diagramImageMaxSide),
    );
  });

  test('the formats name their files', () {
    expect(
      [for (final f in DiagramImageFormat.values) f.extension],
      ['svg', 'png', 'jpg'],
    );
    expect(DiagramImageFormat.svg.mimeType, 'image/svg+xml');
    expect(DiagramImageFormat.jpg.mimeType, 'image/jpeg');
  });

  test("the SVG names the note's typeface first", () {
    expect(svgFontFamily('Inter'), 'Inter, system-ui, sans-serif');
  });
}

String _n(double value) =>
    value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
