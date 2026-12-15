/// Making the cover of one book (#1522).
library;

import 'dart:io';

import 'package:niman/src/core/logging.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/covers/comic_cover.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_decode.dart';
import 'package:niman/src/shelf/covers/cover_encode.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/shelf/covers/cover_pixels.dart';
import 'package:niman/src/shelf/covers/cover_read.dart';
import 'package:niman/src/shelf/covers/epub_cover.dart';
import 'package:niman/src/shelf/covers/pdf_cover.dart';

/// One cover to make: the file at [path] (absolute), of [kind].
final class CoverTask {
  /// The cover of the [kind] file at [path]; [abort] is raised when the
  /// file must be let go of.
  const new({required this.path, required this.kind, required this.abort});

  /// The file's absolute path.
  final String path;

  /// What the file is.
  final BookKind kind;

  /// Raised to stop the work and have the file closed.
  final CoverAbort abort;
}

/// Makes the cover of [CoverTask.path].
typedef CoverMaker = Future<CoverOutcome> Function(CoverTask task);

const AppLogger _log = AppLogger(name: 'shelf-covers');

/// Makes the cover of a book: the picture read out of the file (an archive
/// is opened on an isolate that is let run to its end, and its file closed),
/// scaled by the engine's codecs, and encoded as a JPEG on an isolate.
///
/// Never throws: a file that cannot be read just now, a stop ([CoverTask.abort]
/// is checked between the steps, never by killing one), a pdfium that did not
/// start or any pdfium error that is not a verdict on the file is a failure;
/// a file with nothing to show is none.
Future<CoverOutcome> makeCover(CoverTask task) async {
  try {
    final (:pixels, :failed) = await _pixelsOf(task);
    if (failed || task.abort.isRaised) return const CoverOutcome.failed();
    if (pixels == null) return const CoverOutcome.none();
    final jpeg = await encodeCoverJpeg(pixels);
    return task.abort.isRaised
        ? const CoverOutcome.failed()
        : CoverOutcome.made(jpeg);
  } on FileSystemException {
    return const CoverOutcome.failed();
  } on Object catch (error) {
    _log.warning('no cover for a ${task.kind.name}: ${error.runtimeType}');
    return const CoverOutcome.failed();
  }
}

typedef _Pixels = ({CoverPixels? pixels, bool failed});

Future<_Pixels> _pixelsOf(CoverTask task) async {
  if (task.kind == BookKind.pdf) {
    return (pixels: await renderPdfCover(task.path, task.abort), failed: false);
  }
  final extract = task.kind == BookKind.epub
      ? epubCoverPicture
      : comicCoverPicture;
  final read = await readCoverPicture(task.path, extract, task.abort);
  if (read == null || read.failed) return (pixels: null, failed: true);
  final bytes = read.bytes;
  return (
    pixels: bytes == null ? null : await decodeCoverPicture(bytes),
    failed: false,
  );
}
