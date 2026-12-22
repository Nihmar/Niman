/// Making any picture one a book can have as its cover.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:niman/src/comic/picture_size.dart';
import 'package:niman/src/epub/cover/epub_cover_picture.dart';
import 'package:niman/src/epub/epub_picture_type.dart';
import 'package:niman/src/shelf/covers/cover_decode.dart';
import 'package:niman/src/shelf/covers/cover_encode.dart';
import 'package:niman/src/shelf/covers/cover_geometry.dart';

/// The widest a cover is written.
const int epubCoverWidth = 1600;

/// The tallest: with [epubCoverWidth], the 1:1.6 the book stores ask for,
/// more than any reader's screen draws.
const int epubCoverHeight = 2560;

/// The most a picture may weigh and go in the book as it is.
const int epubCoverKeptBytes = 4 << 20;

/// The most a picture may weigh to be read at all.
const int epubCoverSourceBytes = 32 << 20;

/// The quality a picture is encoded at when it is written again.
const int epubCoverQuality = 90;

/// Why a picture cannot be a cover.
enum EpubCoverPictureProblem {
  /// It is no picture this device decodes, or a damaged one.
  notAPicture,

  /// It weighs or measures more than is read.
  tooLarge,
}

/// A picture that cannot be a cover, for [problem].
final class EpubCoverPictureRefused implements Exception {
  /// Refused for [problem].
  const new(this.problem);

  /// Why.
  final EpubCoverPictureProblem problem;

  @override
  String toString() => 'EpubCoverPictureRefused(${problem.name})';
}

/// The bytes of the picture at [path], for [prepareEpubCover].
///
/// Throws an [EpubCoverPictureRefused] for a file that is too large, and a
/// [FileSystemException] for one that cannot be read.
Future<Uint8List> readCoverFile(String path) async {
  final file = File(path);
  if (await file.length() > epubCoverSourceBytes) {
    throw const EpubCoverPictureRefused(EpubCoverPictureProblem.tooLarge);
  }
  return await file.readAsBytes();
}

/// [bytes] as a cover.
///
/// A JPEG, a PNG or a GIF of a size a book needs is taken byte for byte. Any
/// other picture the engine decodes is written again as a JPEG, turned as
/// its EXIF says and scaled to fit [epubCoverWidth] by [epubCoverHeight]: one
/// that is larger or heavier, a JPEG lying on its side, which many readers
/// would show so, and a WebP, a BMP or a HEIC, which EPUB 2 has not and few
/// readers draw.
///
/// The picture is decoded either way, so what is damaged is found here and
/// not by the reader. Throws an [EpubCoverPictureRefused].
Future<EpubCoverPicture> prepareEpubCover(Uint8List bytes) async {
  final declared = pictureSizeOf(bytes);
  if (bytes.length > epubCoverSourceBytes ||
      (declared != null && !coverDeclaredSizeOk(declared))) {
    throw const EpubCoverPictureRefused(EpubCoverPictureProblem.tooLarge);
  }
  final extension = epubPictureExtension('', bytes);
  final kept =
      declared != null &&
      _kept.contains(extension) &&
      bytes.length <= epubCoverKeptBytes &&
      declared.width <= epubCoverWidth &&
      declared.height <= epubCoverHeight &&
      !_isTurned(bytes, extension);
  final pixels = await decodePictureWithin(
    bytes,
    kept ? coverSizeFor : _sizeFor,
  );
  if (pixels == null) {
    throw const EpubCoverPictureRefused(EpubCoverPictureProblem.notAPicture);
  }
  if (kept) {
    return EpubCoverPicture(
      bytes: bytes,
      extension: extension,
      width: declared.width,
      height: declared.height,
    );
  }
  return EpubCoverPicture(
    bytes: await encodeCoverJpeg(pixels, quality: epubCoverQuality),
    extension: '.jpg',
    width: pixels.width,
    height: pixels.height,
  );
}

const Set<String> _kept = {'.jpg', '.png', '.gif'};

PictureSize _sizeFor(int width, int height) {
  final scale = math.min(
    1,
    math.min(epubCoverWidth / width, epubCoverHeight / height),
  );
  return (
    width: math.max(1, (width * scale).round()),
    height: math.max(1, (height * scale).round()),
  );
}

/// Whether the EXIF of the JPEG [bytes] says it is to be turned.
bool _isTurned(Uint8List bytes, String extension) {
  if (extension != '.jpg') return false;
  try {
    final ifd = img.decodeJpgExif(bytes)?.imageIfd;
    return ifd != null && ifd.hasOrientation && ifd.orientation != 1;
  } on Object {
    // EXIF that does not read turns nothing.
    return false;
  }
}
