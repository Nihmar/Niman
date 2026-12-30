/// A whiteboard drawn once, whole, with no window (#1615): as a picture, and
/// as a PDF of one page.
///
/// It is the surface's own drawing ([WhiteboardDrawing]), so that the two show
/// the same thing. What a surface reads as its cards come on screen is read
/// here before the one frame there is.
library;

import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/export/export_sources.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/export/pdf_raster_support.dart';
import 'package:niman/src/export/pdf_writer.dart';
import 'package:niman/src/markdown/render/embed_view.dart';
import 'package:niman/src/markdown/render/markdown_export.dart';
import 'package:niman/src/preview/picture_file.dart';
import 'package:niman/src/preview/svg/svg_drawing.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_file.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_sources.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_drawing.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_held.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_labels.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_picture.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_preview.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_scene.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_viewport.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';

const AppLogger _log = AppLogger(name: 'whiteboard-image');

/// The room left around the cards, in whiteboard units.
const double _margin = 24;

/// A PDF page's margin, in points: 10 mm.
const double _pdfMargin = 10 * pointsPerMm;

/// How a whiteboard is drawn whole: the part of it there is, how near the
/// cards are laid out, and how many pixels each logical one gets.
typedef WhiteboardFrame = ({Rect world, double zoom, double pixelRatio});

/// The frame around everything [scene] draws; null when it is empty.
///
/// The cards are laid out at their own size, their text whole, as long as the
/// picture's longest side leaves it to be read; a whiteboard larger than that
/// is drawn as it is seen from afar.
WhiteboardFrame? whiteboardFrameOf(WhiteboardScene scene) {
  var world = scene.bounds;
  if (world == null) return null;
  for (final arrow in scene.arrows) {
    world = world!.expandToInclude(arrow.shape.extent);
  }
  world = world!.inflate(_margin);
  final scale = diagramImageRatio(world.longestSide);
  final zoom = scale >= WhiteboardViewport.far
      ? 1.0
      : math.max(WhiteboardViewport.least, scale);
  return (
    world: world,
    zoom: zoom,
    pixelRatio: diagramImageRatio(world.longestSide * zoom),
  );
}

/// [document] as an image, in the colours of [theme]; null when it is empty.
///
/// Its cards find their files through [services], from the whiteboard at the
/// library-relative [path]. The caller disposes of the image.
Future<ui.Image?> whiteboardImage(
  WhiteboardDocument document, {
  required ThemeData theme,
  required String path,
  NoteServices services = const NoteServices(),
}) async {
  final scene = WhiteboardScene(document);
  final frame = whiteboardFrameOf(scene);
  if (frame == null) return null;
  final viewport = WhiteboardViewport(
    place: frame.world.topLeft,
    zoom: frame.zoom,
  );
  final size = frame.world.size * viewport.zoom;
  viewport.layOut(size);
  final held = WhiteboardHeld();
  final sources = WhiteboardCardSources(
    whiteboard: path,
    services: services,
    held: held,
  );
  final still = WhiteboardPreview();
  final labels = WhiteboardLabels();
  OffscreenLayout? layout;
  try {
    // From afar the cards are patches: nothing of them is read.
    if (viewport.distance == WhiteboardDistance.near) {
      await _hold(scene, sources, held, frame.pixelRatio);
    }
    final offscreen = layout = OffscreenLayout(
      width: size.width,
      height: size.height,
      child: Theme(
        data: theme,
        child: SizedBox.fromSize(
          size: size,
          child: WhiteboardDrawing(
            scene: scene,
            viewport: viewport,
            preview: still,
            labels: labels,
            atOnce: true,
            look: (_) => null,
            builder: (node, detail) => WhiteboardCardView(
              node: node,
              detail: detail,
              onOpen: () {},
              root: services.libraryRoot,
              services: services,
              sources: sources,
            ),
          ),
        ),
      ),
    );
    return await MarkdownExport.capture(
      offscreen.layOut(),
      pixelRatio: frame.pixelRatio,
    );
  } finally {
    layout?.dispose();
    sources.dispose();
    held.dispose();
    labels.dispose();
    still.dispose();
    viewport.dispose();
  }
}

/// [document] as the bytes of a PNG; null when it is empty.
Future<Uint8List?> whiteboardPng(
  WhiteboardDocument document, {
  required ThemeData theme,
  required String path,
  NoteServices services = const NoteServices(),
}) async {
  final image = await whiteboardImage(
    document,
    theme: theme,
    path: path,
    services: services,
  );
  if (image == null) return null;
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// [document] on one sheet of [paper], on its side when it is wider than it is
/// tall; null when it is empty.
Future<Uint8List?> whiteboardPdf(
  WhiteboardDocument document, {
  required ThemeData theme,
  required String path,
  PaperSize paper = PaperSize.a4,
  NoteServices services = const NoteServices(),
}) async {
  final image = await whiteboardImage(
    document,
    theme: theme,
    path: path,
    services: services,
  );
  if (image == null) return null;
  final int width;
  final int height;
  final TransferableTypedData pixels;
  try {
    width = image.width;
    height = image.height;
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    pixels = TransferableTypedData.fromList([data!.buffer.asUint8List()]);
  } finally {
    image.dispose();
  }
  final short = paper.widthMm * pointsPerMm;
  final long = paper.heightMm * pointsPerMm;
  final wide = width > height;
  // Tens of megabytes to compress: not on the UI isolate.
  return await runApart(() {
    final writer = PdfWriter(
      pageWidth: wide ? long : short,
      pageHeight: wide ? short : long,
      margin: _pdfMargin,
    )..addPage(pageImageOf(pixels.materialize().asUint8List(), width, height));
    return writer.finish();
  });
}

/// Reads what the cards of [scene] show and decodes their pictures into
/// [held], [ratio] pixels to each whiteboard unit.
Future<void> _hold(
  WhiteboardScene scene,
  WhiteboardCardSources sources,
  WhiteboardHeld held,
  double ratio,
) async {
  final files = <(WhiteboardNode, ValueListenable<WhiteboardCardFile>)>[];
  for (final node in scene.document.nodes) {
    final background = node.background?.trim() ?? '';
    final file = node.isGroup
        ? background.isEmpty
              ? null
              : sources.fileOf(background)
        : node.isFile
        ? sources.fileOf(node.file ?? '', subpath: node.subpath, content: true)
        : null;
    if (file == null) continue;
    // Listened to, it is not forgotten among many.
    file.addListener(_nothing);
    files.add((node, file));
  }
  await sources.settled();

  // Decoded once for each file, at the largest it is shown.
  final boxes = <String, Size?>{};
  final covers = <String, WhiteboardCardFile>{};
  for (final (node, file) in files) {
    final found = file.value;
    final path = found.path;
    if (path == null) continue;
    if (found.book != null) covers[path] = found;
    final absolute = sources.absolute(path);
    if (absolute == null || !_isPicture(path)) continue;
    final own =
        node.isGroup &&
        WhiteboardPictureFit.of(node.backgroundStyle) ==
            WhiteboardPictureFit.repeat;
    final box = own ? null : Size(node.width, node.height) * ratio;
    final before = boxes[absolute];
    boxes[absolute] = boxes.containsKey(absolute) && (before == null || own)
        ? null
        : box == null || before == null
        ? box
        : Size(
            math.max(box.width, before.width),
            math.max(box.height, before.height),
          );
  }
  for (final MapEntry(key: path, value: box) in boxes.entries) {
    final image = await _decodeFile(path, box);
    if (image != null) held.pictures[path] = image;
  }
  final widths = <String, double>{};
  for (final node in scene.document.nodes) {
    if (!node.isText) continue;
    for (final target in ExportSources.pictureTargets(node.text ?? '')) {
      widths[target] = math.max(widths[target] ?? 0, node.width);
    }
  }
  for (final MapEntry(key: target, value: width) in widths.entries) {
    final path = await sources.embedOf(target);
    if (path == null || !_isPicture(path)) continue;
    final image = await _decodeFile(path, Size(width, 1) * ratio);
    if (image != null) held.embeds[target] = image;
  }
  final ask = sources.covers;
  if (ask == null) return;
  for (final MapEntry(key: path, value: file) in covers.entries) {
    final bytes = await ask(file.book!).bytes;
    if (bytes == null) continue;
    final image = await _decode(
      () => ui.ImmutableBuffer.fromUint8List(bytes),
      null,
    );
    if (image != null) held.covers[path] = image;
  }
}

void _nothing() {}

bool _isPicture(String path) => EmbedView.imageExtensions.hasMatch(path);

/// [_decode] of the file at [path], an SVG among them: one is drawn as large
/// as [box] needs.
Future<ui.Image?> _decodeFile(String path, Size? box) async {
  if (!isSvgFile(path)) {
    return await _decode(() => ui.ImmutableBuffer.fromFilePath(path), box);
  }
  try {
    return await drawSvgFile(
      path,
      box == null
          ? (own) => own
          : svgFitting(box.width, box.height, cover: true),
    );
  } on Object catch (error) {
    _log.warning('SVG not drawn: $error');
    return null;
  }
}

/// The picture [read] gives, no larger than it takes to cover [box], or at its
/// own size without one; null when it is no picture.
Future<ui.Image?> _decode(
  Future<ui.ImmutableBuffer> Function() read,
  Size? box,
) async {
  try {
    final codec = await ui.instantiateImageCodecWithSize(
      await read(),
      getTargetSize: (width, height) {
        final scale = box == null
            ? WhiteboardPicture.maxTile / math.max(width, height)
            : math.max(box.width / width, box.height / height);
        if (scale >= 1) return const ui.TargetImageSize();
        return ui.TargetImageSize(
          width: math.max(1, (width * scale).round()),
          height: math.max(1, (height * scale).round()),
        );
      },
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  } on Object catch (error) {
    // The card shows the file's name instead, as on the surface.
    _log.warning('picture not drawn: $error');
    return null;
  }
}
