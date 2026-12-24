/// Making the thumbnail of one picture (#1580).
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/shelf/covers/cover_abort.dart';
import 'package:niman/src/shelf/covers/cover_decode.dart';
import 'package:niman/src/shelf/covers/cover_encode.dart';
import 'package:niman/src/shelf/covers/cover_outcome.dart';
import 'package:niman/src/shelf/covers/cover_read.dart';

/// Makes the thumbnail of the picture at [path] (absolute); [abort] is raised
/// when the file must be let go of.
typedef ThumbnailMaker = Future<CoverOutcome> Function(
  String path,
  CoverAbort abort,
);

/// The longest side of a kept thumbnail, in pixels: a tile of the grid is some
/// 200 wide, three pixels each on a dense phone. The row of the list draws the
/// same one, smaller.
const int thumbnailSide = 640;

/// The shortest side a long, narrow picture (the screenshot of a page) keeps,
/// since a tile is filled by its width, as far as its longest side allows
/// ([thumbnailLongSide]).
const int thumbnailShortSide = 320;

/// The longest side of such a one.
const int thumbnailLongSide = 2048;

/// The most a picture may weigh to be read for its thumbnail. It is held whole
/// while it is decoded, two at a time: a photo of the 50 million pixels a
/// header may declare weighs less as a rule, and what weighs more is a raw
/// bitmap or a long animation, not worth a phone's memory for a tile.
const int thumbnailSourceMaxBytes = 32 << 20;

const AppLogger _log = AppLogger(name: 'attachment-thumbnails');

/// The size a [width] by [height] picture is kept at: scaled down to fit a
/// square of [thumbnailSide], or to keep [thumbnailShortSide] when it is
/// narrow, the aspect ratio kept, and never up.
PictureSize thumbnailSizeFor(int width, int height) {
  final (short, long) = (math.min(width, height), math.max(width, height));
  final narrow = math.min(thumbnailShortSide / short, thumbnailLongSide / long);
  final scale = math.min(1, math.max(thumbnailSide / long, narrow));
  return (
    width: math.max(1, (width * scale).round()),
    height: math.max(1, (height * scale).round()),
  );
}

/// Makes the thumbnail of the picture at [path]: read on an isolate, decoded
/// by the engine at the size it is kept at once its header was checked (the
/// first frame of an animation), and encoded as a JPEG on an isolate, a
/// transparent picture laid on white as the covers are.
///
/// Never throws: a file that cannot be read just now, or a stop, is a failure;
/// one that is too large or that does not decode has none.
Future<CoverOutcome> makeThumbnail(String path, CoverAbort abort) async {
  try {
    final read = await readCoverPicture(path, readThumbnailSource, abort);
    if (read == null || read.failed || abort.isRaised) {
      return const CoverOutcome.failed();
    }
    final bytes = read.bytes;
    if (bytes == null) return const CoverOutcome.none();
    final pixels = await decodePictureWithin(bytes, thumbnailSizeFor);
    if (pixels == null) return const CoverOutcome.none();
    return CoverOutcome.made(await encodeCoverJpeg(pixels));
  } on Object catch (error) {
    _log.warning('no thumbnail for a picture: ${error.runtimeType}');
    return const CoverOutcome.failed();
  }
}

/// The bytes of the file at [path] (absolute); null, and nothing read, for one
/// over [maxBytes].
Future<Uint8List?> readThumbnailSource(
  String path, {
  int maxBytes = thumbnailSourceMaxBytes,
}) async {
  final file = await File(path).open();
  try {
    final length = await file.length();
    return length > maxBytes ? null : await file.read(length);
  } finally {
    await file.close();
  }
}
