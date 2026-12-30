/// A drawn diagram as an image file of its own: SVG, PNG or JPG.
///
/// The SVG is the export's own writer ([drawingSvg]); the PNG and the JPG
/// are the screen's painter run into a picture at a few times the drawing's
/// size. Each is the diagram as the note shows it — its palette, over the
/// note's background, with a margin round it — so a file saved from a dark
/// theme keeps the light lines that theme draws.
library;

import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:meta/meta.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_painter.dart';
import 'package:niman/src/diagrams/diagram_style.dart';
import 'package:niman/src/diagrams/diagram_svg.dart';

/// The formats a diagram is saved in.
enum DiagramImageFormat {
  /// Vector: sharp at any size, text kept as text.
  svg(extension: 'svg', mimeType: 'image/svg+xml', label: 'SVG'),

  /// A lossless picture.
  png(extension: 'png', mimeType: 'image/png', label: 'PNG'),

  /// A compressed picture, which every program opens.
  jpg(extension: 'jpg', mimeType: 'image/jpeg', label: 'JPG');

  new({required this.extension, required this.mimeType, required this.label});

  /// The file's extension, without the dot.
  final String extension;

  /// The file's media type.
  final String mimeType;

  /// The format's name, as a menu shows it.
  final String label;
}

/// The room left round the diagram, in the drawing's units.
const double diagramImageMargin = 16;

/// How many pixels a picture has to each of the drawing's units, at most.
const double diagramImagePixelRatio = 3;

/// The longest side a picture is given, in pixels: one a GPU of every
/// platform can hold as a texture. A diagram too large for the ratio above
/// is drawn smaller to fit; its SVG is the one that keeps it whole.
const int diagramImageMaxSide = 4096;

/// The JPG's quality, out of 100: lines and labels stay clean.
const int _jpgQuality = 92;

/// [drawing], drawn with [style] over [background], as a file of [format].
Future<Uint8List> diagramImageBytes(
  DiagramDrawing drawing,
  DiagramStyle style, {
  required DiagramImageFormat format,
  required Color background,
}) async {
  switch (format) {
    case DiagramImageFormat.svg:
      final svg = drawingSvg(
        drawing,
        style,
        margin: diagramImageMargin,
        background: background,
        fontFamily: svgFontFamily(style.fontFamily),
      );
      return utf8.encode(svg);
    case DiagramImageFormat.png:
      final image = await _raster(drawing, style, background);
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    case DiagramImageFormat.jpg:
      final raster = await _rasterBytes(
        await _raster(drawing, style, background),
      );
      // A large picture takes a while to compress: not on the UI isolate.
      return await runApart(
        () => jpgOfRgba(raster.rgba, raster.width, raster.height),
      );
  }
}

/// [image]'s pixels, ready to hand to another isolate, and [image] let go.
///
/// A 4096-pixel picture is 64 MB of RGBA: it is copied once, into the
/// transferable, which the isolate takes over as it is, and nothing in this
/// function outlives the call to hold the first copy.
Future<({TransferableTypedData rgba, int width, int height})> _rasterBytes(
  ui.Image image,
) async {
  try {
    final data = await image.toByteData();
    return (
      rgba: TransferableTypedData.fromList([data!.buffer.asUint8List()]),
      width: image.width,
      height: image.height,
    );
  } finally {
    image.dispose();
  }
}

/// The typeface an SVG file names: the note's, then the reader's own, as a
/// file opened elsewhere may not have the note's.
String svgFontFamily(String? family) =>
    family == null ? 'system-ui, sans-serif' : '$family, system-ui, sans-serif';

/// How many pixels each of the drawing's units gets for a picture of a
/// drawing whose longest side, margin included, is [longest].
double diagramImageRatio(double longest) =>
    math.min(diagramImagePixelRatio, diagramImageMaxSide / longest);

Future<ui.Image> _raster(
  DiagramDrawing drawing,
  DiagramStyle style,
  Color background,
) async {
  final size = drawing.size;
  final outer = Size(
    size.width + 2 * diagramImageMargin,
    size.height + 2 * diagramImageMargin,
  );
  final ratio = diagramImageRatio(outer.longestSide);
  final width = math.max(1, (outer.width * ratio).ceil());
  final height = math.max(1, (outer.height * ratio).ceil());
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = background,
    )
    ..scale(ratio)
    ..translate(diagramImageMargin, diagramImageMargin);
  DiagramPainter(drawing: drawing, style: style).paint(canvas, size);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(width, height);
  } finally {
    picture.dispose();
  }
}

/// The JPG of the [width] by [height] picture whose RGBA pixels [rgba] holds,
/// taken over (it can be read once): run in an isolate of its own.
///
/// One buffer at a time (#1436): the pixels are copied to the encoder's
/// three-channel image — the alpha is of no use to a JPG — and let go before
/// the encoder starts, where `Image.fromBytes` kept them and made a copy of
/// all four channels beside.
@visibleForTesting
Uint8List jpgOfRgba(TransferableTypedData rgba, int width, int height) =>
    img.encodeJpg(_rgbImage(rgba, width, height), quality: _jpgQuality);

img.Image _rgbImage(TransferableTypedData rgba, int width, int height) {
  final source = rgba.materialize().asUint8List();
  final image = img.Image(width: width, height: height);
  final target = image.toUint8List();
  for (var from = 0, to = 0; from < source.length; from += 4) {
    target[to++] = source[from];
    target[to++] = source[from + 1];
    target[to++] = source[from + 2];
  }
  return image;
}
