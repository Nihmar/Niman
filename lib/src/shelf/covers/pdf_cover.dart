/// The cover of a PDF: its first page (#1522).
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_geometry.dart';
import 'package:niman/src/shelf/covers/cover_pixels.dart';
import 'package:pdfrx/pdfrx.dart';

/// Opens the PDF at [path] and renders the document the way [renderPdfCover]
/// asks.
typedef PdfCoverOpener = Future<PdfDocument> Function(String path);

/// Page 1 of the PDF at [path] (absolute), rendered at [coverSizeFor] the
/// size it needs, on white; null for a PDF with no page, or one pdfium
/// cannot open (damaged, or asking for a password), a [PdfException].
///
/// The work is background work for pdfium, so the pages a reader has on
/// screen go first, and the document is closed on every path. [abort] stops
/// the render and has the document closed. Throws what a file that cannot
/// be read, or a pdfium that did not start, throws.
Future<CoverPixels?> renderPdfCover(
  String path,
  CoverAbort abort, {
  PdfCoverOpener open = openPdfCover,
}) async {
  // A file another program holds is a failure that passes, not a damaged
  // PDF: pdfium would not say which.
  await (await File(path).open()).close();
  try {
    return await Pdfrx.runAsBackgroundWork(() => _render(path, abort, open));
  } on PdfException {
    return null;
  }
}

/// Opens [path] with pdfium started.
Future<PdfDocument> openPdfCover(String path) async {
  await pdfrxFlutterInitialize();
  return await PdfDocument.openFile(path);
}

Future<CoverPixels?> _render(
  String path,
  CoverAbort abort,
  PdfCoverOpener open,
) async {
  final document = await open(path);
  try {
    if (abort.isRaised || document.pages.isEmpty) return null;
    final page = document.pages.first;
    if (page.width <= 0 || page.height <= 0) return null;
    final size = coverSizeFor(
      page.width.round(),
      page.height.round(),
      upscale: true,
    );
    final token = page.createCancellationToken();
    unawaited(abort.whenRaised.then((_) => token.cancel()));
    final image = await page.render(
      fullWidth: size.width.toDouble(),
      fullHeight: size.height.toDouble(),
      backgroundColor: 0xFFFFFFFF,
      cancellationToken: token,
    );
    if (image == null) return null;
    try {
      return CoverPixels(
        data: Uint8List.fromList(image.pixels),
        width: image.width,
        height: image.height,
        bgra: true,
      );
    } finally {
      image.dispose();
    }
  } finally {
    await document.dispose();
  }
}
