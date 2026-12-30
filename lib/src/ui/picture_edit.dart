/// Rotating and cropping a picture (#1480): what is asked of it, and the
/// pixels that come of it.
///
/// The work is decoding, turning, cutting and encoding, so it runs on an
/// isolate ([editPicture]); the picture view only says what to do.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:meta/meta.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:path/path.dart' as p;

/// A picture turned and cut.
@immutable
final class PictureEdit {
  /// [quarterTurns] clockwise, then [crop] of what is left.
  const new({this.quarterTurns = 0, this.crop});

  /// How many quarter turns clockwise, any whole number.
  final int quarterTurns;

  /// The part kept, as fractions of the turned picture (0 to 1 each way);
  /// null keeps all of it.
  final Rect? crop;

  /// Whether this leaves the picture as it is.
  bool get isIdentity =>
      quarterTurns % 4 == 0 &&
      (crop == null || crop == const Rect.fromLTRB(0, 0, 1, 1));

  @override
  bool operator ==(Object other) =>
      other is PictureEdit &&
      other.quarterTurns == quarterTurns &&
      other.crop == crop;

  @override
  int get hashCode => Object.hash(quarterTurns, crop);
}

/// The formats a picture is written back in: the ones the app can encode.
const Set<String> encodableExtensions = {'.png', '.jpg', '.jpeg', '.bmp'};

/// Whether a picture of [extension] is written back in its own format. A GIF
/// or a WebP is not: an edited one is a PNG, and so cannot take the place of
/// the original under its name.
bool keepsFormat(String extension) =>
    encodableExtensions.contains(extension.toLowerCase());

/// The extension an edited picture of [extension] is written with.
String editedExtension(String extension) =>
    keepsFormat(extension) ? extension : '.png';

/// [bytes], a picture of [extension], turned and cut as [edit] says, written
/// in the format [editedExtension] names; here, on this isolate.
///
/// The picture's own orientation (EXIF) is applied first, so a photo taken
/// on its side is turned as it is seen. Throws a [FormatException] for bytes
/// that are no picture, or a crop that holds no pixel.
Uint8List applyPictureEdit(
  Uint8List bytes,
  PictureEdit edit, {
  required String extension,
}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('not a picture');
  // A GIF's first frame: an edit of an animation is a still.
  var image = img.bakeOrientation(decoded.frames.first);
  final turns = edit.quarterTurns % 4;
  if (turns != 0) image = img.copyRotate(image, angle: 90.0 * turns);
  final crop = edit.crop;
  if (crop != null) {
    final left = (crop.left.clamp(0.0, 1.0) * image.width).round();
    final top = (crop.top.clamp(0.0, 1.0) * image.height).round();
    final right = (crop.right.clamp(0.0, 1.0) * image.width).round();
    final bottom = (crop.bottom.clamp(0.0, 1.0) * image.height).round();
    if (right <= left || bottom <= top) {
      throw const FormatException('nothing left of the crop');
    }
    image = img.copyCrop(
      image,
      x: left,
      y: top,
      width: right - left,
      height: bottom - top,
    );
  }
  return switch (editedExtension(extension).toLowerCase()) {
    '.jpg' || '.jpeg' => Uint8List.fromList(img.encodeJpg(image, quality: 92)),
    '.bmp' => Uint8List.fromList(img.encodeBmp(image)),
    _ => Uint8List.fromList(img.encodePng(image)),
  };
}

/// The picture at [path] turned and cut as [edit] says, on an isolate.
Future<Uint8List> editPicture(String path, PictureEdit edit) => runApart(
  () => applyPictureEdit(
    File(path).readAsBytesSync(),
    edit,
    extension: p.extension(path),
  ),
);
