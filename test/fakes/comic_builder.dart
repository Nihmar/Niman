// Builds small comics in a test: pictures with real headers (and, for a PNG,
// real pixels), and the zip or the tar that holds them.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// A PNG of [width] by [height] pixels, gray, every pixel black.
Uint8List testPng(int width, int height) {
  final rows = BytesBuilder();
  final row = Uint8List(width + 1);
  for (var y = 0; y < height; y++) {
    rows.add(row);
  }
  final out = BytesBuilder()
    ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
    ..add(_chunk('IHDR', [..._be32(width), ..._be32(height), 8, 0, 0, 0, 0]))
    ..add(_chunk('IDAT', ZLibCodec().encode(rows.takeBytes())))
    ..add(_chunk('IEND', const []));
  return out.takeBytes();
}

/// A JPEG's headers for [width] by [height]: a frame (progressive when
/// [progressive]) behind an Exif segment that holds a thumbnail's frame of
/// 1 by 1, which a reader must step over.
Uint8List testJpeg(int width, int height, {bool progressive = false}) {
  final marker = progressive ? 0xC2 : 0xC0;
  Uint8List frame(int w, int h) => Uint8List.fromList([
    0xFF, marker, 0, 17, 8, ..._be16(h), ..._be16(w), 3, //
    1, 0x22, 0, 2, 0x11, 1, 3, 0x11, 1,
  ]);
  final thumbnail = [0xFF, 0xD8, ...frame(1, 1), 0xFF, 0xD9];
  final exif = [...'Exif'.codeUnits, 0, 0, ...thumbnail];
  return Uint8List.fromList([
    0xFF, 0xD8, // SOI
    0xFF, 0xE0, 0, 16, ...'JFIF'.codeUnits, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0,
    0xFF, 0xE1, ..._be16(exif.length + 2), ...exif,
    0xFF, 0xDB, 0, 67, 0, ...List.filled(64, 8), // DQT
    ...frame(width, height),
    0xFF, 0xDA, 0, 12, 3, 1, 0, 2, 0x11, 3, 0x11, 0, 63, 0, // SOS
    0xFF, 0xD9,
  ]);
}

/// A GIF's header and trailer for [width] by [height].
Uint8List testGif(int width, int height) => Uint8List.fromList([
  ...'GIF89a'.codeUnits,
  ..._le16(width),
  ..._le16(height),
  0,
  0,
  0,
  0x3B,
]);

/// A BMP of [width] by [height] with a BITMAPINFOHEADER, stored from the
/// top when [topDown], so that its height is written negative.
Uint8List testBmp(int width, int height, {bool topDown = false}) =>
    Uint8List.fromList([
      0x42, 0x4D, ..._le32(54), 0, 0, 0, 0, ..._le32(54), //
      ..._le32(40), ..._le32(width), ..._le32(topDown ? -height : height),
      1, 0, 24, 0, ..._le32(0), ..._le32(0), ..._le32(0), ..._le32(0),
      ..._le32(0), ..._le32(0),
    ]);

/// A lossy WebP's header (`VP8 `) for [width] by [height].
Uint8List testWebp(int width, int height) => _riff([
  ...'VP8 '.codeUnits,
  ..._le32(10),
  0x30,
  0x01,
  0x00,
  0x9D,
  0x01,
  0x2A,
  ..._le16(width),
  ..._le16(height),
]);

/// A lossless WebP's header (`VP8L`) for [width] by [height].
Uint8List testWebpLossless(int width, int height) {
  final bits = (width - 1) | ((height - 1) << 14);
  return _riff([
    ...'VP8L'.codeUnits,
    ..._le32(5),
    0x2F, ..._le32(bits), //
  ]);
}

/// An extended WebP's header (`VP8X`) for [width] by [height].
Uint8List testWebpExtended(int width, int height) => _riff([
  ...'VP8X'.codeUnits,
  ..._le32(10),
  0,
  0,
  0,
  0,
  (width - 1) & 0xFF,
  ((width - 1) >> 8) & 0xFF,
  ((width - 1) >> 16) & 0xFF,
  (height - 1) & 0xFF,
  ((height - 1) >> 8) & 0xFF,
  ((height - 1) >> 16) & 0xFF,
]);

/// The `ComicInfo.xml` of a comic: [body] is what is inside its root.
String testComicInfo(String body) =>
    '<?xml version="1.0" encoding="utf-8"?>'
    '<ComicInfo xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
    '$body</ComicInfo>';

/// A comic of [files], by their path in the archive, written to [path] as
/// a zip, or as a tar when [tar] is true; its entries are encrypted with
/// [password] when that is given.
///
/// An entry's bytes are a [List<int>], or a [String] for a text file.
File writeTestComic(
  String path,
  Map<String, Object> files, {
  bool tar = false,
  String? password,
  List<String> directories = const [],
}) {
  final archive = Archive();
  for (final name in directories) {
    archive.add(ArchiveFile.directory(name));
  }
  for (final MapEntry(key: name, value: content) in files.entries) {
    archive.add(
      content is String
          ? ArchiveFile.string(name, content)
          : ArchiveFile.bytes(name, content as List<int>),
    );
  }
  final bytes = tar
      ? TarEncoder().encodeBytes(archive)
      : ZipEncoder(password: password).encodeBytes(archive);
  return File(path)..writeAsBytesSync(bytes);
}

Uint8List _riff(List<int> chunk) => Uint8List.fromList([
  ...'RIFF'.codeUnits,
  ..._le32(chunk.length + 4),
  ...'WEBP'.codeUnits,
  ...chunk,
]);

List<int> _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  return [..._be32(data.length), ...body, ..._be32(getCrc32(body))];
}

List<int> _be16(int v) => [(v >> 8) & 0xFF, v & 0xFF];

List<int> _be32(int v) => [
  (v >> 24) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 8) & 0xFF,
  v & 0xFF,
];

List<int> _le16(int v) => [v & 0xFF, (v >> 8) & 0xFF];

List<int> _le32(int v) => [
  v & 0xFF,
  (v >> 8) & 0xFF,
  (v >> 16) & 0xFF,
  (v >> 24) & 0xFF,
];
