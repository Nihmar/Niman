/// Drawing an SVG as a picture of the size it is shown at.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:jovial_svg/jovial_svg.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/preview/svg/svg_slices.dart';
import 'package:niman/src/preview/svg/svg_source.dart';

/// The longest side an SVG is drawn at, in pixels: it has no pixels of its own
/// to stop at, and a zoom of the viewer asks for sixteen times the window.
const int maxSvgSide = 4096;

/// The most an SVG file may weigh to be drawn.
const int maxSvgBytes = 32 << 20;

/// The size in pixels a drawing of the size [own] is wanted at.
typedef SvgFit = ui.Size Function(ui.Size own);

/// The SVG file at [path] (absolute) drawn at the size [fit] gives it, its
/// proportions kept and no side over [maxSvgSide].
///
/// Throws for a file that is no SVG, or one that cannot be drawn. Nothing it
/// names outside itself is fetched or read.
Future<ui.Image> drawSvgFile(String path, SvgFit fit) async =>
    await _draw(await runApart(() => _read(path)), fit);

/// [drawSvgFile], for the file's [bytes].
Future<ui.Image> drawSvg(Uint8List bytes, SvgFit fit) async =>
    await _draw(await runApart(() => _compile(bytes)), fit);

/// What fits a drawing in [width] by [height], larger or smaller than it is;
/// [cover] has it cover them instead.
SvgFit svgFitting(num width, num height, {bool cover = false}) => (own) {
  final (across, down) = (width / own.width, height / own.height);
  return own * (cover ? math.max(across, down) : math.min(across, down));
};

Future<List<Uint8List>> _read(String path) async {
  final file = File(path);
  if (await file.length() > maxSvgBytes) {
    throw const FormatException('an SVG too large to draw');
  }
  return _compile(await file.readAsBytes());
}

/// The drawing in the library's own form, which is read back in no time: the
/// parsing is what takes long, and is done away from the UI. A large one comes
/// in slices, each to be drawn over the ones before.
List<Uint8List> _compile(Uint8List bytes) => [
  for (final slice in svgSlices(
    preparedSvgDocument(utf8.decode(bytes, allowMalformed: true)),
  ))
    ScalableImage.fromSvgString(
      slice,
      compact: true,
      // What it passes over is not drawn, and that is all there is to say.
      warnF: (_) {},
    ).toSIBytes(),
];

/// Draws the slices of a drawing, a turn of the UI isolate and of the raster
/// thread each: nothing else could stop a map of forty thousand paths once it
/// is begun, and recording is allowed nowhere but here.
Future<ui.Image> _draw(List<Uint8List> slices, SvgFit fit) async {
  ui.Image? image;
  try {
    for (final slice in slices) {
      final under = image;
      // What waits is let through: a tap, a frame.
      if (under != null) await Future<void>.delayed(Duration.zero);
      image = await _drawSlice(slice, fit, under);
      under?.dispose();
    }
    return image!;
  } on Object {
    image?.dispose();
    rethrow;
  }
}

/// [compiled] drawn over [under], what the slices before it came to.
Future<ui.Image> _drawSlice(
  Uint8List compiled,
  SvgFit fit,
  ui.Image? under,
) async {
  final drawing = ScalableImage.fromSIBytes(compiled, compact: true);
  final own = drawing.viewport;
  if (!own.isFinite || own.isEmpty) {
    throw const FormatException('an SVG with no size');
  }
  final wanted = fit(own.size);
  final scale =
      wanted.width / own.width * math.min(1, maxSvgSide / wanted.longestSide);
  await drawing.prepareImages();
  final recorder = ui.PictureRecorder();
  try {
    final canvas = ui.Canvas(recorder);
    if (under != null) canvas.drawImage(under, ui.Offset.zero, ui.Paint());
    canvas
      ..scale(scale)
      ..translate(-own.left, -own.top);
    drawing.paint(canvas);
  } finally {
    drawing.unprepareImages();
  }
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(
      math.max(1, (own.width * scale).round()),
      math.max(1, (own.height * scale).round()),
    );
  } finally {
    picture.dispose();
  }
}
